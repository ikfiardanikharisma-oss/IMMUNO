import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Pasangan angka h2 tabular di atas label meta, rata tengah (Bagian 6 DESIGN.md).
class StatPair extends StatelessWidget {
  const StatPair({
    super.key,
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(value, style: AppTextStyles.h2Tabular),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.meta,
        ),
      ],
    );
  }
}

/// Baris 3 kolom sama lebar untuk statistik profil.
class StatPairRow extends StatelessWidget {
  const StatPairRow({
    super.key,
    required this.items,
  });

  final List<StatPair> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items
          .map((StatPair item) => Expanded(child: item))
          .toList(growable: false),
    );
  }
}
