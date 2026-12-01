import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/auth_validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../providers/repository_providers.dart';
import '../widgets/auth_status_banner.dart';

/// Layar Lupa Kata Sandi dengan respons seragam dan aksi "Kirim ulang".
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();

  bool _isLoading = false;
  bool _sent = false;
  String? _emailError;
  String? _submitError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String? emailErr = AuthValidators.validateEmail(
      _emailController.text,
    );
    setState(() {
      _emailError = emailErr;
      _submitError = null;
    });
    if (emailErr != null) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(email: _emailController.text.trim());
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _sent = true;
      });
      showAppSnackBar(context, 'Tautan reset telah dikirim bila email terdaftar.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _submitError = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const AppSubHeader(title: 'Lupa Kata Sandi', compactTitle: true),
            Expanded(
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: <Widget>[
                  Text(
                    'Masukkan alamat email yang terhubung dengan akunmu. Jika terdaftar, kami akan mengirimkan tautan pengaturan ulang kata sandi.',
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: AppSpacing.cardPad),
                  AppTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'nama@email.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    errorText: _emailError,
                    onSubmitted: (_) => _submit(),
                    onChanged: (_) {
                      if (_emailError != null || _submitError != null) {
                        setState(() {
                          _emailError = null;
                          _submitError = null;
                        });
                      }
                    },
                  ),
                  if (_submitError != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.gapSection),
                    AuthStatusBanner(message: _submitError!),
                  ],
                  if (_sent) ...<Widget>[
                    const SizedBox(height: AppSpacing.gapSection),
                    const AuthStatusBanner(
                      tone: AuthBannerTone.success,
                      message:
                          'Jika email tersebut terdaftar, tautan reset sudah kami kirim dan berlaku selama 1 jam.',
                    ),
                  ],
                  const SizedBox(height: AppSpacing.cardPad),
                  PrimaryButton(
                    label: _sent ? 'Kirim ulang' : 'Kirim tautan reset',
                    isLoading: _isLoading,
                    onPressed: _submit,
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
