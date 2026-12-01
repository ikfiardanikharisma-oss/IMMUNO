import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Tab dalam layar sesuai Bagian 5 `DESIGN.md` (lebar sama, garis bawah 3 dp aktif).
class AppTabs extends StatelessWidget {
  const AppTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderSoft, width: 1),
        ),
      ),
      child: Row(
        children: List<Widget>.generate(tabs.length, (int index) {
          final bool active = index == selectedIndex;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(index),
              splashColor: AppColors.primarySoft,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.tabV),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: active ? AppColors.primary : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: active
                      ? AppTextStyles.bodyBold
                      : AppTextStyles.body.copyWith(color: AppColors.textMuted),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
