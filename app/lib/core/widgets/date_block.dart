import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Kotak tanggal event (lebar 52, primarySoft, radius 12) sesuai Bagian 6 DESIGN.md.
class DateBlock extends StatelessWidget {
  const DateBlock({
    super.key,
    required this.day,
    required this.monthUpper,
  });

  final String day;
  final String monthUpper;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      padding: AppSpacing.dateBlockPadding,
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: AppRadius.smallAll,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(day, style: AppTextStyles.h3Tabular),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            monthUpper.toUpperCase(),
            style: AppTextStyles.microBold,
          ),
        ],
      ),
    );
  }
}
