import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Bottom navigation 4 tab + slot tengah untuk FAB Tulis (Bagian 5 DESIGN.md).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.borderSoft, width: 1),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.navSide,
        AppSpacing.navTop,
        AppSpacing.navSide,
        AppSpacing.navBottom + bottomInset,
      ),
      child: Row(
        children: <Widget>[
          _NavItem(
            icon: currentIndex == 0
                ? Icons.home_rounded
                : Icons.home_outlined,
            label: 'Beranda',
            active: currentIndex == 0,
            onTap: () => onTabSelected(0),
          ),
          _NavItem(
            icon: currentIndex == 1
                ? Icons.groups_rounded
                : Icons.groups_outlined,
            label: 'Komunitas',
            active: currentIndex == 1,
            onTap: () => onTabSelected(1),
          ),
          _NavItem(
            icon: currentIndex == 2
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            label: 'Teman',
            active: currentIndex == 2,
            onTap: () => onTabSelected(2),
          ),
          _NavItem(
            icon: currentIndex == 3
                ? Icons.person_rounded
                : Icons.person_outline_rounded,
            label: 'Profil',
            active: currentIndex == 3,
            onTap: () => onTabSelected(3),
          ),
        ],
      ),
    );
  }
}

/// Tombol FAB tengah (52 dp bulat, accent, ikon plus primaryDeep, fabShadow).
class AppCenterFab extends StatelessWidget {
  const AppCenterFab({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.fabShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          splashColor: AppColors.onPrimary.withValues(alpha: 0.18),
          child: const Center(
            child: Icon(
              LucideIcons.plus,
              size: 24,
              color: AppColors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = active ? AppColors.primary : AppColors.textMuted;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.primarySoft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 24, color: color),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (active ? AppTextStyles.microBold : AppTextStyles.micro)
                    .copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
