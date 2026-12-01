import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Tombol reaksi (Peluk / Semangat / Saran) sesuai Bagian 6 `DESIGN.md`.
class ReactionButton extends StatelessWidget {
  const ReactionButton({
    super.key,
    required this.label,
    required this.count,
    this.isActive = false,
    this.icon,
    this.onTap,
  });

  final String label;
  final int count;
  final bool isActive;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg = isActive ? AppColors.primarySoft : AppColors.surface;
    final Color border = isActive ? AppColors.primary : AppColors.border;
    final Color fg = isActive ? AppColors.primary : AppColors.textPrimary;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardAll,
          side: BorderSide(color: border, width: 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.cardAll,
          splashColor: AppColors.primarySoft,
          child: Padding(
            padding: AppSpacing.reactionPadding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 16, color: fg),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(
                  '$label $count',
                  style: AppTextStyles.metaTabular.copyWith(
                    color: fg,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
