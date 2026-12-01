import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

enum AuthBannerTone {
  error,
  success,
}

/// Banner status hangat untuk umpan balik form autentikasi.
class AuthStatusBanner extends StatelessWidget {
  const AuthStatusBanner({
    super.key,
    required this.message,
    this.tone = AuthBannerTone.error,
  });

  final String message;
  final AuthBannerTone tone;

  @override
  Widget build(BuildContext context) {
    final bool isError = tone == AuthBannerTone.error;

    return Container(
      width: double.infinity,
      padding: AppSpacing.optionPadding,
      decoration: BoxDecoration(
        color: isError ? AppColors.warmBg : AppColors.successBg,
        borderRadius: AppRadius.controlAll,
      ),
      child: Text(
        message,
        style: AppTextStyles.meta.copyWith(
          color: isError ? AppColors.warmText : AppColors.successText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
