import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Utilitas format waktu dan tanggal Bahasa Indonesia untuk Immuno.
abstract final class AppDateUtils {
  static bool _initialized = false;

  static void ensureInitialized() {
    if (_initialized) return;
    timeago.setLocaleMessages('id', timeago.IdMessages());
    _initialized = true;
  }

  /// Format relatif hangat: "Baru saja", "2 jam lalu", "Kemarin".
  static String formatRelative(DateTime dateTime, {DateTime? now}) {
    ensureInitialized();
    final DateTime reference = now ?? DateTime.now();
    final Duration diff = reference.difference(dateTime);

    if (diff.inSeconds < 60 && diff.inSeconds >= 0) {
      return 'Baru saja';
    }
    if (diff.inHours >= 24 && diff.inHours < 48) {
      return 'Kemarin';
    }
    return timeago.format(dateTime, locale: 'id', clock: reference);
  }

  /// Format tanggal event panjang: "Sabtu, 23 Nov".
  static String formatEventDate(DateTime dateTime) {
    return DateFormat('EEEE, d MMM', 'id_ID').format(dateTime);
  }

  /// Format jam WIB: "19.00 WIB".
  static String formatTimeWib(DateTime dateTime) {
    return '${DateFormat('HH.mm', 'id_ID').format(dateTime)} WIB';
  }

  /// Format jam singkat untuk pesan/chat: "14.32".
  static String formatClock(DateTime dateTime) {
    return DateFormat('HH.mm', 'id_ID').format(dateTime);
  }

  /// Singkatan bulan kapital 3 huruf untuk DateBlock: "NOV".
  static String formatShortMonthUpper(DateTime dateTime) {
    return DateFormat('MMM', 'id_ID').format(dateTime).toUpperCase();
  }
}
