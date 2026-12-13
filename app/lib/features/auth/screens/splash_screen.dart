import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/session_provider.dart';

/// Layar pembuka Immuno (logo 104, tagline, 3 titik indikator, cek sesi).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  int _activeDot = 0;
  Timer? _dotTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _dotTimer = Timer.periodic(const Duration(milliseconds: 350), (Timer t) {
      if (!mounted) return;
      setState(() => _activeDot = (_activeDot + 1) % 3);
    });
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    User? user;
    String? errorMsg;
    try {
      user = await ref.read(sessionProvider.future);
    } catch (error) {
      errorMsg = error.toString();
    }
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted || _navigated) return;
    _navigated = true;
    if (errorMsg != null) {
      showAppSnackBar(context, errorMsg);
    }
    context.go(user != null ? '/beranda' : '/login');
  }

  @override
  void dispose() {
    _dotTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const ImmunoLogo(size: 104),
                const SizedBox(height: AppSpacing.cardPad),
                Text(AppConstants.appName, style: AppTextStyles.display),
                const SizedBox(height: AppSpacing.gapChip),
                Text(
                  AppConstants.taglineSplash,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.taglineSplash,
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List<Widget>.generate(3, (int index) {
                    final bool active = index == _activeDot;
                    return Padding(
                      padding: AppSpacing.chipRight,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: AppSpacing.gapChip,
                        height: AppSpacing.gapChip,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active
                              ? AppColors.primary
                              : AppColors.dotInactive,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
