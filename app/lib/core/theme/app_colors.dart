import 'package:flutter/material.dart';

/// Token warna Immuno: palet bersih, modern, hangat, dan profesional.
abstract final class AppColors {
  // Brand & Aksen (deep plum yang tenang, tidak mencolok)
  static const Color primary = Color(0xFF7A2E7A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryDeep = Color(0xFF531B53);
  static const Color accent = Color(0xFFE7CCE9);
  static const Color primarySoft = Color(0xFFF5EEF6);
  static const Color primarySurface = Color(0xFFFAF6FB);

  // Permukaan & Latar netral (editorial off-white + crisp white cards)
  static const Color background = Color(0xFFFAFAFB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF4F4F6);
  static const Color inputFill = Color(0xFFFFFFFF);

  // Tipografi netral berketajaman tinggi
  static const Color textPrimary = Color(0xFF18181B);
  static const Color textSecondary = Color(0xFF52525B);
  static const Color textMuted = Color(0xFF8A8A94);
  static const Color chipText = Color(0xFF3F3F46);

  // Garis & kontrol
  static const Color border = Color(0xFFE4E4E7);
  static const Color borderSoft = Color(0xFFEFEFF2);
  static const Color radioBorder = Color(0xFFD4D4D8);
  static const Color switchOff = Color(0xFFD4D4D8);
  static const Color dotInactive = Color(0xFFE4E4E7);

  // Semantik tag & status
  static const Color successBg = Color(0xFFEBF7F2);
  static const Color successText = Color(0xFF16654A);
  static const Color warmBg = Color(0xFFFFF1EC);
  static const Color warmText = Color(0xFFA93F1C);
  static const Color peach = Color(0xFFF4EAE6);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEF2F2);
  static const Color badge = Color(0xFFEF4444);

  static const Color scrim = Color.fromRGBO(24, 24, 27, 0.72);
  static const Color fabShadow = Color.fromRGBO(122, 46, 122, 0.24);

  /// Gradien lembut placeholder media/sampul.
  static const LinearGradient mediaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[primarySoft, peach],
  );
}
