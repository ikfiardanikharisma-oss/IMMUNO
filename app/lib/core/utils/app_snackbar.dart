import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';

/// Helper SnackBar konsisten sesuai DESIGN.md (latar textPrimary, teks putih).
void showAppSnackBar(BuildContext context, String message) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTextStyles.body.copyWith(color: AppColors.onPrimary),
        ),
        backgroundColor: AppColors.textPrimary,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
      ),
    );
}

/// SnackBar standar untuk fitur yang belum aktif pada prototipe UI.
void showComingSoonSnackBar(BuildContext context, [String? detail]) {
  final String text = detail == null ? 'Segera hadir' : '$detail — Segera hadir';
  showAppSnackBar(context, text);
}
