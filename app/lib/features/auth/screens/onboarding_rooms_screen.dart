import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/rooms_provider.dart';

/// Layar Onboarding Pilih Ruang setelah pendaftaran.
class OnboardingRoomsScreen extends ConsumerStatefulWidget {
  const OnboardingRoomsScreen({super.key});

  @override
  ConsumerState<OnboardingRoomsScreen> createState() =>
      _OnboardingRoomsScreenState();
}

class _OnboardingRoomsScreenState extends ConsumerState<OnboardingRoomsScreen> {
  final Set<String> _selectedRoomIds = <String>{};
  bool _isSaving = false;

  Future<void> _submit() async {
    setState(() => _isSaving = true);
    try {
      await ref
          .read(roomsProvider.notifier)
          .joinMany(_selectedRoomIds.toList());
      if (!mounted) return;
      context.go('/beranda');
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      showAppSnackBar(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Room>> roomsAsync = ref.watch(roomsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Pilih Ruang yang nyaman', style: AppTextStyles.h1),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Kamu bisa memilih lebih dari satu Ruang untuk mengisi Beranda.',
                    style: AppTextStyles.meta,
                  ),
                ],
              ),
            ),
            Expanded(
              child: roomsAsync.when(
                loading: () => ListView.builder(
                  padding: AppSpacing.screenPadding,
                  itemCount: 5,
                  itemBuilder: (BuildContext context, int index) {
                    return const Padding(
                      padding: AppSpacing.itemBottom,
                      child: ListTileSkeleton(),
                    );
                  },
                ),
                error: (Object error, StackTrace stackTrace) => ErrorState(
                  message: error.toString(),
                  onRetry: () => ref.read(roomsProvider.notifier).refresh(),
                ),
                data: (List<Room> rooms) {
                  if (rooms.isEmpty) {
                    return const EmptyState(
                      title: 'Ruang belum tersedia',
                      message: 'Kamu tetap bisa melanjutkan ke Beranda.',
                    );
                  }
                  return ListView.builder(
                    padding: AppSpacing.screenPadding,
                    itemCount: rooms.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Room room = rooms[index];
                      final bool selected = _selectedRoomIds.contains(room.id);
                      return Padding(
                        padding: AppSpacing.itemBottom,
                        child: OptionCard(
                          title: room.name,
                          subtitle: room.description,
                          leading: AppAvatar(name: room.name),
                          selected: selected,
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _selectedRoomIds.remove(room.id);
                              } else {
                                _selectedRoomIds.add(room.id);
                              }
                            });
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Container(
              padding: AppSpacing.screenPadding,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.borderSoft, width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  PrimaryButton(
                    label: 'Lanjut (${_selectedRoomIds.length} dipilih)',
                    isLoading: _isSaving,
                    onPressed: _selectedRoomIds.isEmpty ? null : _submit,
                  ),
                  const SizedBox(height: AppSpacing.gapChip),
                  TextButton(
                    onPressed: _isSaving ? null : () => context.go('/beranda'),
                    child: Text(
                      'Lewati dulu',
                      style: AppTextStyles.bodyBold,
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
