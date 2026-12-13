import 'package:flutter/foundation.dart';

/// Konfigurasi koneksi API dan sakelar Mock/API (satu sumber kebenaran).
abstract final class ApiConfig {
  /// Ubah ke `true` (atau jalankan dengan `--dart-define=USE_MOCK_API=true`)
  /// bila ingin kembali ke data dummy tanpa backend.
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: false,
  );

  /// Override URL lewat `--dart-define=API_BASE_URL=http://192.168.x.x:3000/api/v1`
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Isi IP LAN laptop di sini (mis. `'192.168.1.10'`) jika menguji langsung
  /// dari HP fisik Android/iOS pada jaringan Wi-Fi yang sama.
  static const String? lanHostOverride = null;

  static const int port = 3000;
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (lanHostOverride != null && lanHostOverride!.isNotEmpty) {
      return 'http://$lanHostOverride:$port/api/v1';
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$port/api/v1';
    }
    return 'http://localhost:$port/api/v1';
  }
}
