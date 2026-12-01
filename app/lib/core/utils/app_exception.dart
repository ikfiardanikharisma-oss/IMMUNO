/// Exception ramah pengguna tanpa awalan "Exception: ".
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
