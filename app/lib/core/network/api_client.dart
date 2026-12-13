import 'package:dio/dio.dart';

import 'api_config.dart';
import 'api_exception.dart';
import 'token_storage.dart';

typedef UnauthorizedCallback = void Function();

/// Klien HTTP Dio terpusat dengan interceptor Bearer token & penanganan 401.
class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    this.onUnauthorized,
    HttpClientAdapter? httpClientAdapter,
    String? baseUrl,
  }) : _tokenStorage = tokenStorage {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: const <String, String>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    if (httpClientAdapter != null) {
      _dio.httpClientAdapter = httpClientAdapter;
    }

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (
          RequestOptions options,
          RequestInterceptorHandler handler,
        ) async {
          final String? token = await _tokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (
          DioException error,
          ErrorInterceptorHandler handler,
        ) async {
          final int? statusCode = error.response?.statusCode;
          if (statusCode == 401 && !_isPublicAuthPath(error.requestOptions.path)) {
            await _tokenStorage.deleteToken();
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final TokenStorage _tokenStorage;
  final UnauthorizedCallback? onUnauthorized;
  late final Dio _dio;

  Dio get dio => _dio;

  bool _isPublicAuthPath(String path) {
    return path.endsWith('/auth/login') ||
        path.endsWith('/auth/register') ||
        path.endsWith('/auth/forgot-password') ||
        path.endsWith('/auth/reset-password');
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _extractBody(response);
    } on DioException catch (err) {
      throw _mapDioException(err);
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
  }) async {
    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        path,
        data: data,
      );
      return _extractBody(response);
    } on DioException catch (err) {
      throw _mapDioException(err);
    }
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? data,
  }) async {
    try {
      final Response<dynamic> response = await _dio.patch<dynamic>(
        path,
        data: data,
      );
      return _extractBody(response);
    } on DioException catch (err) {
      throw _mapDioException(err);
    }
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? data,
  }) async {
    try {
      final Response<dynamic> response = await _dio.put<dynamic>(
        path,
        data: data,
      );
      return _extractBody(response);
    } on DioException catch (err) {
      throw _mapDioException(err);
    }
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final Response<dynamic> response = await _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return _extractBody(response);
    } on DioException catch (err) {
      throw _mapDioException(err);
    }
  }

  Map<String, dynamic> _extractBody(Response<dynamic> response) {
    final dynamic raw = response.data;
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    throw const ApiException('Respons server tidak sesuai format.');
  }

  ApiException _mapDioException(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException('Koneksi habis waktu. Coba lagi ya.');
      case DioExceptionType.connectionError:
        return const ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi atau pastikan server berjalan.',
        );
      case DioExceptionType.badResponse:
        return _mapBadResponse(err.response);
      case DioExceptionType.cancel:
        return const ApiException('Permintaan dibatalkan.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const ApiException(
          'Koneksi bermasalah. Coba lagi sebentar ya.',
        );
    }
  }

  ApiException _mapBadResponse(Response<dynamic>? response) {
    final int? statusCode = response?.statusCode;
    final dynamic data = response?.data;

    String message = switch (statusCode) {
      400 => 'Data yang dikirim belum valid.',
      401 => 'Sesi berakhir. Silakan masuk kembali.',
      403 => 'Kamu tidak memiliki akses ke fitur ini.',
      404 => 'Data tidak ditemukan.',
      409 => 'Data sudah terdaftar.',
      429 => 'Terlalu banyak percobaan. Tunggu sebentar ya.',
      _ => 'Terjadi kendala di server. Coba lagi sebentar ya.',
    };

    final Map<String, String> fieldErrors = <String, String>{};
    if (data is Map<String, dynamic>) {
      final dynamic serverMsg = data['message'];
      if (serverMsg is String && serverMsg.trim().isNotEmpty) {
        message = serverMsg.trim();
      }
      final dynamic rawErrors = data['errors'];
      if (rawErrors is List) {
        for (final dynamic item in rawErrors) {
          if (item is Map<String, dynamic>) {
            final dynamic field = item['field'];
            final dynamic errMsg = item['message'];
            if (field is String && errMsg is String && errMsg.isNotEmpty) {
              fieldErrors[field] = errMsg;
            }
          }
        }
      }
    }

    return ApiException(
      message,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }
}
