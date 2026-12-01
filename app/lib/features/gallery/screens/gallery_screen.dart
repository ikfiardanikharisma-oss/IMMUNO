import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/gallery_components_section.dart';
import '../widgets/gallery_foundation_section.dart';

/// Layar Gallery sementara untuk memverifikasi seluruh komponen DESIGN.md.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppMainHeader(
              title: 'Immuno Gallery',
              showLogo: true,
              onSearchTap: () => context.push('/cari'),
              onMessagesTap: () => context.push('/pesan'),
              onNotificationsTap: () => context.push('/notifikasi'),
              unreadMessages: 2,
              unreadNotifications: 3,
            ),
            Expanded(
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: <Widget>[
                  PrimaryButton(
                    label: 'Buka Shell Bottom Nav (/beranda)',
                    onPressed: () => context.go('/beranda'),
                  ),
                  const SizedBox(height: AppSpacing.gapChip),
                  SecondaryButton(
                    label: 'Buka Sub-Header Demo (/pengaturan)',
                    onPressed: () => context.push('/pengaturan'),
                  ),
                  const SizedBox(height: AppSpacing.cardPad),
                  const GalleryFoundationSection(),
                  const SizedBox(height: AppSpacing.cardPad),
                  const GalleryComponentsSection(),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
