import '../constants/app_constants.dart';

/// Validator formulir autentikasi sesuai Bagian 4 & D-13 Master Context.
abstract final class AuthValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? validateIdentifier(String value) {
    if (value.trim().isEmpty) {
      return 'Masukkan username atau email kamu ya.';
    }
    return null;
  }

  static String? validateEmail(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Email wajib diisi ya.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Format email sepertinya belum sesuai.';
    }
    return null;
  }

  static String? validatePassword(String value) {
    if (value.length < AppConstants.passwordMinLength) {
      return 'Kata sandi minimal ${AppConstants.passwordMinLength} karakter ya.';
    }
    return null;
  }

  static String? validateUsername(String value) {
    final String normalized = value.trim().replaceFirst('@', '');
    if (normalized.isEmpty) {
      return 'Username samaran wajib diisi ya.';
    }
    if (!AppConstants.usernameRegex.hasMatch(normalized)) {
      return 'Gunakan 3–20 karakter huruf kecil, angka, atau garis bawah (_).';
    }
    return null;
  }
}
