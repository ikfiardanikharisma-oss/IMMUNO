import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Chip filter dan pilihan kondisi sesuai Bagian 5 & 6 `DESIGN.md`.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primary : AppColors.inputFill,
      borderRadius: AppRadius.chipAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.chipAll,
        splashColor: isSelected
            ? AppColors.onPrimary.withValues(alpha: 0.16)
            : AppColors.primarySoft,
        child: Padding(
          padding: AppSpacing.chipPadding,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(
              color: isSelected ? AppColors.onPrimary : AppColors.chipText,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
