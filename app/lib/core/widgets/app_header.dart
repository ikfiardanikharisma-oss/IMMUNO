import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'count_badge.dart';
import 'immuno_logo.dart';

/// Tombol ikon bulat 44x44 dengan border lembut dan lencana opsional.
class AppCircleIconButton extends StatelessWidget {
  const AppCircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Material(
          color: AppColors.surface,
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.borderSoft, width: 1),
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            splashColor: AppColors.primarySoft,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 22, color: AppColors.textPrimary),
            ),
          ),
        ),
        if (badgeCount > 0)
          Positioned(
            top: -4,
            right: -4,
            child: IgnorePointer(child: CountBadge(count: badgeCount)),
          ),
      ],
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip, child: button);
    }
    return button;
  }
}

/// Header layar utama (Beranda, Komunitas, Teman, Profil).
class AppMainHeader extends StatelessWidget {
  const AppMainHeader({
    super.key,
    required this.title,
    this.showLogo = false,
    this.onSearchTap,
    this.onMessagesTap,
    this.onNotificationsTap,
    this.unreadMessages = 0,
    this.unreadNotifications = 0,
    this.extraAction,
  });

  final String title;
  final bool showLogo;
  final VoidCallback? onSearchTap;
  final VoidCallback? onMessagesTap;
  final VoidCallback? onNotificationsTap;
  final int unreadMessages;
  final int unreadNotifications;
  final Widget? extraAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.headerPadding,
      child: Row(
        children: <Widget>[
          if (showLogo) ...<Widget>[
            const ImmunoLogo(size: 30),
            const SizedBox(width: AppSpacing.gapChip),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.h1,
            ),
          ),
          if (onSearchTap != null) ...<Widget>[
            AppCircleIconButton(
              icon: LucideIcons.search,
              tooltip: 'Cari',
              onTap: onSearchTap!,
            ),
          ],
          if (onMessagesTap != null) ...<Widget>[
            const SizedBox(width: AppSpacing.gapIcon),
            AppCircleIconButton(
              icon: LucideIcons.messageSquare,
              tooltip: 'Pesan',
              badgeCount: unreadMessages,
              onTap: onMessagesTap!,
            ),
          ],
          if (onNotificationsTap != null) ...<Widget>[
            const SizedBox(width: AppSpacing.gapIcon),
            AppCircleIconButton(
              icon: LucideIcons.bell,
              tooltip: 'Notifikasi',
              badgeCount: unreadNotifications,
              onTap: onNotificationsTap!,
            ),
          ],
          if (extraAction != null) ...<Widget>[
            const SizedBox(width: AppSpacing.gapIcon),
            extraAction!,
          ],
        ],
      ),
    );
  }
}

/// Header sub-layar dengan tombol kembali bulat dan aksi opsional di kanan.
class AppSubHeader extends StatelessWidget {
  const AppSubHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.compactTitle = false,
    this.subtitle,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool compactTitle;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.headerPadding,
      child: Row(
        children: <Widget>[
          AppCircleIconButton(
            icon: LucideIcons.arrowLeft,
            tooltip: 'Kembali',
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: AppSpacing.gapRow),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: compactTitle ? AppTextStyles.h3 : AppTextStyles.h1,
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.meta,
                  ),
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: AppSpacing.gapChip),
            trailing!,
          ],
        ],
      ),
    );
  }
}
