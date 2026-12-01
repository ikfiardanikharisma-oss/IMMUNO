import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Avatar lingkaran Immuno (38 dp standar, 56 dp header ruang/profil).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 38,
    this.showWhiteBorder = false,
    this.isAnonymous = false,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final bool showWhiteBorder;
  final bool isAnonymous;

  String get _initial {
    if (isAnonymous) return 'A';
    final String cleaned = name.trim().replaceFirst('@', '');
    if (cleaned.isEmpty) return '?';
    return cleaned[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLarge = size >= 52;
    final TextStyle textStyle = isLarge
        ? AppTextStyles.h2.copyWith(color: AppColors.primary)
        : AppTextStyles.bodyBold.copyWith(color: AppColors.primary);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        shape: BoxShape.circle,
        border: showWhiteBorder
            ? Border.all(
                color: AppColors.surface,
                width: AppSpacing.xxs + 1,
              )
            : null,
      ),
      alignment: Alignment.center,
      child: imageUrl != null && imageUrl!.isNotEmpty && !isAnonymous
          ? ClipOval(
              child: Container(
                width: size,
                height: size,
                decoration: const BoxDecoration(
                  gradient: AppColors.mediaGradient,
                ),
                alignment: Alignment.center,
                child: Text(_initial, style: textStyle),
              ),
            )
          : Text(_initial, style: textStyle),
    );
  }
}
