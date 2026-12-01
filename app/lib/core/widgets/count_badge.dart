import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Lencana angka merah untuk notifikasi/pesan (Bagian 5 `DESIGN.md`).
class CountBadge extends StatelessWidget {
  const CountBadge({
    super.key,
    required this.count,
  });

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final String label = count > 99 ? '99+' : '$count';

    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.badgeH),
      decoration: const BoxDecoration(
        color: AppColors.badge,
        borderRadius: AppRadius.badgeAll,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTextStyles.microBold.copyWith(color: AppColors.onPrimary),
      ),
    );
  }
}
