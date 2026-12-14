import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_spacing.dart';
import '../widgets/widgets.dart';

/// Layar sementara untuk fitur yang hadir pada tahap pengembangan berikutnya.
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
              AppMainHeader(title: title)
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
                  const SizedBox(height: AppSpacing.xxl),
                  EmptyState(
                    icon: LucideIcons.clock,
                    title: title,
                    message:
                        'Fitur ini hadir pada tahap pengembangan berikutnya.',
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
