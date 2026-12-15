import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/token_storage.dart';
import '../models/models.dart';
import 'auth_repository.dart';

/// Implementasi AuthRepository yang terhubung ke REST API Immuno.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  }) : _apiClient = apiClient,
       _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  @override
  Future<User?> restoreSession() async {
    final String? token = await _tokenStorage.readToken();
    if (token == null || token.trim().isEmpty) {
      return null;
    }

    try {
      final Map<String, dynamic> body = await _apiClient.get('/auth/me');
      final Map<String, dynamic> data = _asMap(body['data']);
      final Map<String, dynamic> userJson = _asMap(data['user']);
      return _mapUser(userJson);
    } on ApiException catch (err) {
      if (err.statusCode == 401) {
        await _tokenStorage.deleteToken();
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<User> login({
    required String identifier,
    required String password,
  }) async {
    final String normalized = identifier.trim().replaceFirst(RegExp(r'^@'), '');
    final Map<String, dynamic> body = await _apiClient.post(
      '/auth/login',
      data: <String, dynamic>{
        'identifier': normalized,
        'password': password,
      },
    );

    final Map<String, dynamic> data = _asMap(body['data']);
    final String? token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const ApiException('Token autentikasi tidak diterima dari server.');
    }
    await _tokenStorage.saveToken(token);
    return _mapUser(_asMap(data['user']));
  }

  @override
  Future<User> register({
    required String username,
    required String email,
    required String password,
    required List<String> conditions,
    required String city,
  }) async {
    final Map<String, dynamic> body = await _apiClient.post(
      '/auth/register',
      data: <String, dynamic>{
        'username': username.trim().toLowerCase().replaceFirst(RegExp(r'^@'), ''),
        'email': email.trim().toLowerCase(),
        'password': password,
        'conditions': conditions.map(_toApiCondition).toList(growable: false),
        if (city.trim().isNotEmpty) 'city': city.trim(),
      },
    );

    final Map<String, dynamic> data = _asMap(body['data']);
    final String? token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const ApiException('Token autentikasi tidak diterima dari server.');
    }
    await _tokenStorage.saveToken(token);
    return _mapUser(_asMap(data['user']));
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await _apiClient.post(
      '/auth/forgot-password',
      data: <String, dynamic>{'email': email.trim().toLowerCase()},
    );
  }

  @override
  Future<User> updateProfile(User updated) async {
    final Map<String, dynamic> body = await _apiClient.patch(
      '/users/me',
      data: <String, dynamic>{
        'city': updated.city.trim(),
        'conditions': updated.conditions
            .map(_toApiCondition)
            .toList(growable: false),
      },
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    return _mapUser(_asMap(data['user'])).copyWith(
      joinedRoomIds: updated.joinedRoomIds,
      postCount: updated.postCount,
      friendCount: updated.friendCount,
    );
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.deleteToken();
  }

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    throw const ApiException('Format data pengguna tidak valid.');
  }

  User _mapUser(Map<String, dynamic> json) {
    final List<dynamic> rawConditions =
        json['conditions'] as List<dynamic>? ?? const <dynamic>[];
    return User(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      bio: (json['bio'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      ageRange: json['ageRange'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      conditions: rawConditions
          .map((dynamic e) => _fromApiCondition(e.toString()))
          .toList(growable: false),
      showCondition: json['showCondition'] as bool? ?? false,
      showCity: json['showCity'] as bool? ?? false,
      isPrivate: json['isPrivate'] as bool? ?? false,
    );
  }

  String _toApiCondition(String uiLabel) {
    return switch (uiLabel.trim().toLowerCase()) {
      'lupus' => 'LUPUS',
      'hashimoto' => 'HASHIMOTO',
      'ra' => 'RA',
      'psoriasis' => 'PSORIASIS',
      _ => 'LAINNYA',
    };
  }

  String _fromApiCondition(String apiEnum) {
    return switch (apiEnum.trim().toUpperCase()) {
      'LUPUS' => 'Lupus',
      'HASHIMOTO' => 'Hashimoto',
      'RA' => 'RA',
      'PSORIASIS' => 'Psoriasis',
      _ => 'Lainnya',
    };
  }
}
