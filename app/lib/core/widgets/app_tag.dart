import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum AppTagTone {
  standard,
  didengar,
  saran,
  status,
}

/// Tag kategori/status dengan teks wajib (DESIGN.md Bagian 2 & 6).
class AppTag extends StatelessWidget {
  const AppTag({
    super.key,
    required this.label,
    this.tone = AppTagTone.standard,
  });

  const AppTag.didengar({super.key})
    : label = 'Butuh Didengar',
      tone = AppTagTone.didengar;

  const AppTag.saran({super.key})
    : label = 'Butuh Saran',
      tone = AppTagTone.saran;

  final String label;
  final AppTagTone tone;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, bool isBold) = switch (tone) {
      AppTagTone.didengar => (AppColors.warmBg, AppColors.warmText, false),
      AppTagTone.saran => (AppColors.successBg, AppColors.successText, false),
      AppTagTone.status => (AppColors.successBg, AppColors.successText, true),
      AppTagTone.standard => (AppColors.primarySoft, AppColors.primary, false),
    };

    return Container(
      padding: AppSpacing.tagPadding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.smallAll,
      ),
      child: Text(
        label,
        style: (isBold ? AppTextStyles.tagBold : AppTextStyles.tag).copyWith(
          color: fg,
        ),
      ),
    );
  }
}
