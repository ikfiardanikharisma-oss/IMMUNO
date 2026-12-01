import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/auth_validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../providers/session_provider.dart';
import '../widgets/auth_status_banner.dart';

/// Layar masuk Immuno dengan validasi dan auth dummy (@kupu_ungu).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _identifierError;
  String? _passwordError;
  String? _submitError;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String? idErr = AuthValidators.validateIdentifier(
      _identifierController.text,
    );
    final String? passErr = AuthValidators.validatePassword(
      _passwordController.text,
    );

    setState(() {
      _identifierError = idErr;
      _passwordError = passErr;
      _submitError = null;
    });

    if (idErr != null || passErr != null) return;

    setState(() => _isSubmitting = true);
    await ref.read(sessionProvider.notifier).login(
          _identifierController.text,
          _passwordController.text,
        );
    if (!mounted) return;

    final AsyncValue<Object?> session = ref.read(sessionProvider);
    setState(() => _isSubmitting = false);

    if (session.hasError) {
      setState(() => _submitError = session.error.toString());
      return;
    }

    if (session.value != null) {
      context.go('/beranda');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: <Widget>[
            const SizedBox(height: AppSpacing.xl),
            const Align(
              alignment: Alignment.centerLeft,
              child: ImmunoLogo(size: 56),
            ),
            const SizedBox(height: AppSpacing.cardPad),
            Text('Masuk ke Immuno', style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Text(AppConstants.taglineLogin, style: AppTextStyles.meta),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              controller: _identifierController,
              label: 'Username atau email',
              hint: 'mis. kupu_ungu',
              textInputAction: TextInputAction.next,
              errorText: _identifierError,
              onChanged: (_) {
                if (_identifierError != null || _submitError != null) {
                  setState(() {
                    _identifierError = null;
                    _submitError = null;
                  });
                }
              },
            ),
            const SizedBox(height: AppSpacing.gapSection),
            AppTextField(
              controller: _passwordController,
              label: 'Kata sandi',
              hint: 'Minimal 8 karakter',
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              errorText: _passwordError,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_passwordError != null || _submitError != null) {
                  setState(() {
                    _passwordError = null;
                    _submitError = null;
                  });
                }
              },
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/lupa-sandi'),
                child: Text(
                  'Lupa kata sandi?',
                  style: AppTextStyles.label.copyWith(color: AppColors.primary),
                ),
              ),
            ),
            if (_submitError != null) ...<Widget>[
              const SizedBox(height: AppSpacing.gapChip),
              AuthStatusBanner(message: _submitError!),
            ],
            const SizedBox(height: AppSpacing.gapSection),
            PrimaryButton(
              label: 'Masuk',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.cardPad),
            Row(
              children: <Widget>[
                const Expanded(child: Divider()),
                Padding(
                  padding: AppSpacing.screenHorizontal,
                  child: Text('atau', style: AppTextStyles.meta),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: AppSpacing.cardPad),
            SecondaryButton(
              label: 'Lanjut dengan Google',
              onPressed: () =>
                  showComingSoonSnackBar(context, 'Lanjut dengan Google'),
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text('Belum punya akun? ', style: AppTextStyles.meta),
                GestureDetector(
                  onTap: () => context.push('/daftar'),
                  child: Text('Daftar', style: AppTextStyles.bodyBold),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
