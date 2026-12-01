import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/auth_validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../providers/session_provider.dart';
import '../widgets/auth_status_banner.dart';

/// Layar Daftar akun baru dengan username samaran dan kondisi opsional.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  final Set<String> _selectedConditions = <String>{};
  bool _obscurePassword = true;
  bool _agreed = false;
  bool _isSubmitting = false;

  String? _usernameError;
  String? _emailError;
  String? _passwordError;
  String? _agreedError;
  String? _submitError;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String? uErr = AuthValidators.validateUsername(
      _usernameController.text,
    );
    final String? eErr = AuthValidators.validateEmail(_emailController.text);
    final String? pErr = AuthValidators.validatePassword(
      _passwordController.text,
    );
    final String? aErr = _agreed
        ? null
        : 'Centang persetujuan Aturan Komunitas & Kebijakan Privasi dulu ya.';

    setState(() {
      _usernameError = uErr;
      _emailError = eErr;
      _passwordError = pErr;
      _agreedError = aErr;
      _submitError = null;
    });

    if (uErr != null || eErr != null || pErr != null || aErr != null) {
      return;
    }

    setState(() => _isSubmitting = true);
    await ref.read(sessionProvider.notifier).register(
          username: _usernameController.text.replaceFirst('@', ''),
          email: _emailController.text,
          password: _passwordController.text,
          conditions: _selectedConditions.toList(),
          city: _cityController.text,
        );
    if (!mounted) return;

    final AsyncValue<Object?> session = ref.read(sessionProvider);
    setState(() => _isSubmitting = false);

    if (session.hasError) {
      setState(() => _submitError = session.error.toString());
      return;
    }

    if (session.value != null) {
      context.go('/onboarding/ruang');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const AppSubHeader(title: 'Buat akun', compactTitle: true),
            Expanded(
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: <Widget>[
                  AppTextField(
                    controller: _usernameController,
                    label: 'Username samaran',
                    hint: 'mis. kupu_ungu',
                    helperText: 'Nama aslimu tidak ditampilkan.',
                    textInputAction: TextInputAction.next,
                    errorText: _usernameError,
                    onChanged: (_) {
                      if (_usernameError != null) {
                        setState(() => _usernameError = null);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.gapSection),
                  AppTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'nama@email.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    errorText: _emailError,
                    onChanged: (_) {
                      if (_emailError != null) {
                        setState(() => _emailError = null);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.gapSection),
                  AppTextField(
                    controller: _passwordController,
                    label: 'Kata sandi',
                    hint: 'Minimal 8 karakter',
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    errorText: _passwordError,
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() => _passwordError = null);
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
                  const SizedBox(height: AppSpacing.cardPad),
                  Text('Kondisi (opsional)', style: AppTextStyles.label),
                  const SizedBox(height: AppSpacing.gapChip),
                  Wrap(
                    spacing: AppSpacing.gapChip,
                    runSpacing: AppSpacing.gapChip,
                    children: AppConstants.conditions.map((String condition) {
                      final bool selected = _selectedConditions.contains(
                        condition,
                      );
                      return AppChip(
                        label: condition,
                        isSelected: selected,
                        onTap: () {
                          setState(() {
                            if (selected) {
                              _selectedConditions.remove(condition);
                            } else {
                              _selectedConditions.add(condition);
                            }
                          });
                        },
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: AppSpacing.cardPad),
                  AppTextField(
                    controller: _cityController,
                    label: 'Kota (opsional)',
                    hint: 'mis. Surabaya',
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: AppSpacing.cardPad),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Checkbox(
                        value: _agreed,
                        activeColor: AppColors.primary,
                        onChanged: (bool? val) {
                          setState(() {
                            _agreed = val ?? false;
                            _agreedError = null;
                          });
                        },
                      ),
                      Expanded(
                        child: Padding(
                          padding: AppSpacing.dateBlockPadding,
                          child: Wrap(
                            children: <Widget>[
                              GestureDetector(
                                onTap: () => setState(() {
                                  _agreed = !_agreed;
                                  _agreedError = null;
                                }),
                                child: Text(
                                  'Saya menyetujui ',
                                  style: AppTextStyles.meta,
                                ),
                              ),
                              GestureDetector(
                                onTap: () =>
                                    context.push('/info/aturan-komunitas'),
                                child: Text(
                                  'Aturan Komunitas',
                                  style: AppTextStyles.label.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              Text(' dan ', style: AppTextStyles.meta),
                              GestureDetector(
                                onTap: () =>
                                    context.push('/info/kebijakan-privasi'),
                                child: Text(
                                  'Kebijakan Privasi',
                                  style: AppTextStyles.label.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              Text('.', style: AppTextStyles.meta),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_agreedError != null)
                    Text(
                      _agreedError!,
                      style: AppTextStyles.tag.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  if (_submitError != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.gapSection),
                    AuthStatusBanner(message: _submitError!),
                  ],
                  const SizedBox(height: AppSpacing.cardPad),
                  PrimaryButton(
                    label: 'Daftar',
                    isLoading: _isSubmitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: AppSpacing.cardPad),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text('Sudah punya akun? ', style: AppTextStyles.meta),
                      GestureDetector(
                        onTap: () => context.go('/login'),
                        child: Text('Masuk', style: AppTextStyles.bodyBold),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
