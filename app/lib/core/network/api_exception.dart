import '../utils/app_exception.dart';

/// Exception API dengan status HTTP dan daftar galat per field dari server.
class ApiException extends AppException {
  const ApiException(
    super.message, {
    this.statusCode,
    this.fieldErrors = const <String, String>{},
  });

  final int? statusCode;
  final Map<String, String> fieldErrors;
}
