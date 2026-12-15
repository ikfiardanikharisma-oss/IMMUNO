import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/session_provider.dart';

/// Layar Edit Profil (/profil/edit) untuk mengubah kota dan kondisi pengguna.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static const List<String> _conditionOptions = <String>[
    'Lupus',
    'Hashimoto',
    'RA',
    'Psoriasis',
    'Lainnya',
  ];

  final TextEditingController _cityController = TextEditingController();
  final Set<String> _selectedConditions = <String>{};
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _initFromUser(User user) {
    if (_initialized) return;
    _initialized = true;
    _cityController.text = user.city;
    _selectedConditions.addAll(user.conditions);
  }

  Future<void> _save(User user) async {
    final String city = _cityController.text.trim();
    if (city.length > 100) {
      showAppSnackBar(context, 'Kota maksimal 100 karakter.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(sessionProvider.notifier).updateUser(
            user.copyWith(
              city: city,
              conditions: _selectedConditions.toList(growable: false),
            ),
          );
      if (!mounted) return;
      showAppSnackBar(context, 'Profil diperbarui');
      context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      showAppSnackBar(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = ref.watch(sessionProvider).value;
    if (user != null) {
      _initFromUser(user);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const AppSubHeader(title: 'Edit Profil', compactTitle: true),
            Expanded(
              child: user == null
                  ? const EmptyState(
                      title: 'Belum masuk',
                      message: 'Silakan masuk terlebih dahulu.',
                    )
                  : ListView(
                      padding: AppSpacing.screenPadding,
                      children: <Widget>[
                        Container(
                          padding: AppSpacing.cardPadding,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.cardAll,
                            border: Border.all(
                              color: AppColors.borderSoft,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '@${user.username}',
                                style: AppTextStyles.titleItem,
                              ),
                              if (user.email.isNotEmpty) ...<Widget>[
                                const SizedBox(height: AppSpacing.xxs),
                                Text(user.email, style: AppTextStyles.meta),
                              ],
                              const SizedBox(height: AppSpacing.gapSection),
                              AppTextField(
                                controller: _cityController,
                                label: 'Kota',
                                hint: 'Contoh: Surabaya',
                                maxLength: 100,
                                textInputAction: TextInputAction.done,
                              ),
                              const SizedBox(height: AppSpacing.gapSection),
                              Text('Kondisi', style: AppTextStyles.label),
                              const SizedBox(height: AppSpacing.gapChip),
                              Wrap(
                                spacing: AppSpacing.gapChip,
                                runSpacing: AppSpacing.gapChip,
                                children: _conditionOptions.map((String label) {
                                  final bool selected =
                                      _selectedConditions.contains(label);
                                  return AppChip(
                                    label: label,
                                    isSelected: selected,
                                    onTap: () {
                                      setState(() {
                                        if (selected) {
                                          _selectedConditions.remove(label);
                                        } else {
                                          _selectedConditions.add(label);
                                        }
                                      });
                                    },
                                  );
                                }).toList(growable: false),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gapSection),
                        PrimaryButton(
                          label: 'Simpan',
                          isLoading: _isSaving,
                          onPressed: _isSaving ? null : () => _save(user),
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
