/// Konstanta aplikasi Immuno sesuai Bagian 4 `00_MASTER_CONTEXT.md`.
abstract final class AppConstants {
  static const String appName = 'Immuno';
  static const String taglineSplash = 'Bersama, lebih kuat.';
  static const String taglineLogin = 'Ruang aman untuk penyintas autoimun';

  static const String timezone = 'Asia/Jakarta';
  static const int maxPhotosPerPost = 4;
  static const int maxVideosPerPost = 1;
  static const int passwordMinLength = 8;
  static const String usernamePattern = r'^[a-z0-9_]{3,20}$';
  static final RegExp usernameRegex = RegExp(usernamePattern);

  static const int videoMaxSeconds = 60;
  static const int bioMax = 160;
  static const int imageMaxMb = 5;
  static const int postMaxChars = 2000;
  static const int videoMaxMb = 30;
  static const int commentMaxChars = 500;
  static const int feedPageSize = 10;
  static const int messageMaxChars = 1000;
  static const int listPageSize = 20;
  static const int recentSearchMax = 10;
  static const int popularTopicsCount = 5;
  static const int popularRoomsWindowDays = 7;
  static const int newRoomsWindowDays = 30;

  static const List<String> conditions = <String>[
    'Lupus',
    'Hashimoto',
    'RA',
    'Psoriasis',
    'Lainnya',
  ];

  static const List<String> roomCategories = <String>[
    'Kondisi',
    'Gaya hidup',
    'Mental',
    'Kampus & kerja',
  ];

  static const List<String> reportReasons = <String>[
    'Saran obat atau dosis berbahaya',
    'Informasi menyesatkan',
    'Perundungan atau pelecehan',
    'Spam atau promosi',
    'Konten sensitif tanpa peringatan',
    'Lainnya',
  ];
}
