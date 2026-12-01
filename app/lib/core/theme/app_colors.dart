import 'package:flutter/material.dart';

/// Token warna aplikasi Immuno sesuai Bagian 2 `DESIGN.md`.
abstract final class AppColors {
  static const Color primary = Color(0xFF853385);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryDeep = Color(0xFF660066);
  static const Color accent = Color(0xFFEFBBFF);
  static const Color primarySoft = Color(0xFFF4E9F7);
  static const Color primarySurface = Color(0xFFF7EEF9);
  static const Color inputFill = Color(0xFFF6F0F7);

  static const Color textPrimary = Color(0xFF3B1243);
  static const Color textSecondary = Color(0xFF6E5775);
  static const Color textMuted = Color(0xFF7A6580);
  static const Color chipText = Color(0xFF5A3F63);

  static const Color border = Color(0xFFE8D8EC);
  static const Color borderSoft = Color(0xFFF0E6F3);
  static const Color radioBorder = Color(0xFFCC9ACC);
  static const Color switchOff = Color(0xFFD9CFDC);
  static const Color dotInactive = Color(0xFFE3CBEA);

  static const Color surface = Color(0xFFFFFFFF);

  static const Color successBg = Color(0xFFDDF3EA);
  static const Color successText = Color(0xFF14694A);
  static const Color warmBg = Color(0xFFFFE9E1);
  static const Color warmText = Color(0xFFA83A18);
  static const Color peach = Color(0xFFFFD9C7);

  static const Color danger = Color(0xFFC2362B);
  static const Color badge = Color(0xFFE5484D);

  static const Color scrim = Color.fromRGBO(34, 32, 74, 0.75);
  static const Color fabShadow = Color.fromRGBO(133, 51, 133, 0.30);

  /// Gradien placeholder media/sampul (linear 135 deg, accent -> peach).
  static const LinearGradient mediaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[accent, peach],
  );
}
