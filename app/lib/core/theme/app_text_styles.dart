import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Token tipografi aplikasi Immuno menggunakan Plus Jakarta Sans (Bagian 3 `DESIGN.md`).
abstract final class AppTextStyles {
  static TextStyle _base({
    required double size,
    required FontWeight weight,
    Color color = AppColors.textPrimary,
    double? height,
    List<FontFeature>? fontFeatures,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      fontFeatures: fontFeatures,
    );
  }

  static final TextStyle display = _base(
    size: 36,
    weight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static final TextStyle h1 = _base(
    size: 24,
    weight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static final TextStyle h2 = _base(
    size: 20,
    weight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static final TextStyle h2Tabular = _base(
    size: 20,
    weight: FontWeight.w700,
    color: AppColors.textPrimary,
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );

  static final TextStyle h3 = _base(
    size: 18,
    weight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static final TextStyle h3Tabular = _base(
    size: 18,
    weight: FontWeight.w700,
    color: AppColors.primary,
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );

  static final TextStyle titleItem = _base(
    size: 15,
    weight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static final TextStyle body = _base(
    size: 14,
    weight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static final TextStyle bodySemiBold = _base(
    size: 14,
    weight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static final TextStyle bodyBold = _base(
    size: 14,
    weight: FontWeight.w700,
    color: AppColors.primary,
    height: 1.5,
  );

  static final TextStyle bodyBubble = _base(
    size: 14,
    weight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.45,
  );

  static final TextStyle label = _base(
    size: 13,
    weight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static final TextStyle meta = _base(
    size: 13,
    weight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static final TextStyle metaTabular = _base(
    size: 13,
    weight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );

  static final TextStyle taglineSplash = _base(
    size: 15,
    weight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static final TextStyle tag = _base(
    size: 12,
    weight: FontWeight.w400,
    color: AppColors.primary,
  );

  static final TextStyle tagBold = _base(
    size: 12,
    weight: FontWeight.w700,
    color: AppColors.primary,
  );

  static final TextStyle micro = _base(
    size: 11,
    weight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  static final TextStyle microBold = _base(
    size: 11,
    weight: FontWeight.w700,
    color: AppColors.primary,
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );

  static final TextStyle button = _base(
    size: 16,
    weight: FontWeight.w700,
    color: AppColors.onPrimary,
  );
}
