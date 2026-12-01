import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Baris daftar standar Immuno (border 1 borderSoft, radius 16, min tinggi 56).
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.showChevron = true,
    this.isDanger = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final bool showChevron;
  final bool isDanger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget? effectiveTrailing =
        trailing ??
        (showChevron
            ? const Icon(
                LucideIcons.chevronRight,
                size: 20,
                color: AppColors.textMuted,
              )
            : null);

    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.itemAll,
        side: BorderSide(color: AppColors.borderSoft, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.itemAll,
        splashColor: AppColors.primarySoft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: AppSpacing.listTilePadding,
            child: Row(
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  leading!,
                  const SizedBox(width: AppSpacing.gapRow),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: AppTextStyles.titleItem.copyWith(
                          color: isDanger
                              ? AppColors.danger
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(subtitle!, style: AppTextStyles.meta),
                      ],
                    ],
                  ),
                ),
                if (effectiveTrailing != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.gapChip),
                  effectiveTrailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
