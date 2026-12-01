import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_spacing.dart';
import '../widgets/widgets.dart';

/// Layar sementara untuk rute yang akan dibangun pada checkpoint berikutnya.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.description,
    this.isShellTab = false,
  });

  final String title;
  final String description;
  final bool isShellTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            if (isShellTab)
              AppMainHeader(
                title: title,
                showLogo: title == 'Immuno',
                onSearchTap: () => context.push('/cari'),
                onMessagesTap: () => context.push('/pesan'),
                onNotificationsTap: () => context.push('/notifikasi'),
                unreadMessages: 2,
                unreadNotifications: 3,
              )
            else
              AppSubHeader(
                title: title,
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/beranda');
                  }
                },
              ),
            Expanded(
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: <Widget>[
                  EmptyState(
                    icon: LucideIcons.sparkles,
                    title: title,
                    message: description,
                    actionLabel: title == 'Profil'
                        ? 'Buka Tersimpan'
                        : 'Buka Gallery Komponen',
                    onAction: () => context.push(
                      title == 'Profil' ? '/tersimpan' : '/gallery',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
