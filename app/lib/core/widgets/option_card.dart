import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'radio_dot.dart';

/// Kartu pilihan (radius 16, border 2) untuk "Aku butuh" & Pilih Ruang.
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
    this.leading,
    this.showRadio = true,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final bool showRadio;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySurface : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.itemAll,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.borderSoft,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.itemAll,
        splashColor: AppColors.primarySoft,
        child: Padding(
          padding: AppSpacing.optionPadding,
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
                    Text(title, style: AppTextStyles.titleItem),
                    if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(subtitle!, style: AppTextStyles.meta),
                    ],
                  ],
                ),
              ),
              if (showRadio) ...<Widget>[
                const SizedBox(width: AppSpacing.gapRow),
                RadioDot(selected: selected),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
