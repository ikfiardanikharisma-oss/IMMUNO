import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/posts_provider.dart';
import '../../../providers/rooms_provider.dart';
import '../../../providers/session_provider.dart';

/// Layar Tulis Postingan (/tulis) dibuka dari FAB tengah.
class ComposePostScreen extends ConsumerStatefulWidget {
  const ComposePostScreen({super.key});

  @override
  ConsumerState<ComposePostScreen> createState() => _ComposePostScreenState();
}

class _ComposePostScreenState extends ConsumerState<ComposePostScreen> {
  final TextEditingController _contentController = TextEditingController();

  String? _selectedRoomId;
  PostKind _kind = PostKind.didengar;
  bool _isAnonymous = false;
  bool _isSubmitting = false;
  String? _roomError;
  String? _contentError;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit(List<Room> joinedRooms) async {
    final Room? selectedRoom = joinedRooms.cast<Room?>().firstWhere(
          (Room? r) => r?.id == _selectedRoomId,
          orElse: () => null,
        );
    final String text = _contentController.text.trim();

    String? rErr;
    String? cErr;
    if (selectedRoom == null) {
      rErr = 'Pilih salah satu Ruang yang kamu ikuti ya.';
    }
    if (text.isEmpty) {
      cErr = 'Tuliskan ceritamu terlebih dahulu ya.';
    } else if (text.length > AppConstants.postMaxChars) {
      cErr = 'Maksimal ${AppConstants.postMaxChars} karakter ya.';
    }

    setState(() {
      _roomError = rErr;
      _contentError = cErr;
    });

    if (rErr != null || cErr != null || selectedRoom == null) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(feedProvider.notifier).createPost(
            room: selectedRoom,
            kind: _kind,
            content: text,
            isAnonymous: _isAnonymous,
          );
      if (!mounted) return;
      showAppSnackBar(context, 'Postingan terkirim');
      context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      showAppSnackBar(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = ref.watch(sessionProvider).value;
    final AsyncValue<List<Room>> roomsAsync = ref.watch(roomsProvider);
    final List<String> joinedIds = user?.joinedRoomIds ??
        const <String>['r_lupus', 'r_hashimoto', 'r_curhat'];
    final List<Room> joinedRooms = (roomsAsync.value ?? const <Room>[])
        .where((Room r) => joinedIds.contains(r.id) || r.isJoined)
        .toList(growable: false);

    if (_selectedRoomId == null && joinedRooms.isNotEmpty) {
      _selectedRoomId = joinedRooms.first.id;
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: AppSpacing.headerPadding,
              child: Row(
                children: <Widget>[
                  TextButton(
                    onPressed: _isSubmitting ? null : () => context.pop(),
                    child: Text('Batal', style: AppTextStyles.meta),
                  ),
                  Expanded(
                    child: Text(
                      'Tulis Postingan',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h3,
                    ),
                  ),
                  TextButton(
                    onPressed:
                        _isSubmitting ? null : () => _submit(joinedRooms),
                    child: Text(
                      'Kirim',
                      style: AppTextStyles.bodyBold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: <Widget>[
                  Text('Pilih Ruang', style: AppTextStyles.label),
                  const SizedBox(height: AppSpacing.gapChip),
                  if (roomsAsync.isLoading)
                    const ListTileSkeleton()
                  else if (roomsAsync.hasError)
                    ErrorState(
                      message: roomsAsync.error.toString(),
                      onRetry: () => ref.read(roomsProvider.notifier).refresh(),
                    )
                  else if (joinedRooms.isEmpty)
                    EmptyState(
                      title: 'Belum bergabung ke Ruang',
                      message:
                          'Gabung ke minimal satu Ruang dulu untuk menulis cerita.',
                      actionLabel: 'Jelajahi Komunitas',
                      onAction: () => context.go('/komunitas'),
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.gapChip,
                      runSpacing: AppSpacing.gapChip,
                      children: joinedRooms.map((Room room) {
                        return AppChip(
                          label: room.name,
                          isSelected: _selectedRoomId == room.id,
                          onTap: () {
                            setState(() {
                              _selectedRoomId = room.id;
                              _roomError = null;
                            });
                          },
                        );
                      }).toList(growable: false),
                    ),
                  if (_roomError != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _roomError!,
                      style: AppTextStyles.tag.copyWith(color: AppColors.danger),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.cardPad),
                  AppTextField(
                    controller: _contentController,
                    label: 'Ceritamu',
                    hint:
                        'Ceritakan apa yang sedang kamu rasakan... Tambahkan #topik bila ingin.',
                    minLines: 5,
                    maxLines: 9,
                    maxLength: AppConstants.postMaxChars,
                    errorText: _contentError,
                    onChanged: (_) => setState(() {
                      if (_contentError != null) _contentError = null;
                    }),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_contentController.text.length}/${AppConstants.postMaxChars}',
                      style: AppTextStyles.micro,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gapSection),
                  Text('Media (opsional)', style: AppTextStyles.label),
                  const SizedBox(height: AppSpacing.gapChip),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SecondaryButton(
                          label: 'Tambah Foto',
                          icon: LucideIcons.image,
                          onPressed: () => showComingSoonSnackBar(
                            context,
                            'Tambah Foto (maks. ${AppConstants.maxPhotosPerPost})',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gapChip),
                      Expanded(
                        child: SecondaryButton(
                          label: 'Tambah Video',
                          icon: LucideIcons.play,
                          onPressed: () => showComingSoonSnackBar(
                            context,
                            'Tambah Video (maks. ${AppConstants.maxVideosPerPost})',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.cardPad),
                  Text('Aku butuh', style: AppTextStyles.label),
                  const SizedBox(height: AppSpacing.gapChip),
                  OptionCard(
                    title: 'Didengar',
                    subtitle: 'Hanya reaksi & komentar dukungan hangat',
                    selected: _kind == PostKind.didengar,
                    onTap: () => setState(() => _kind = PostKind.didengar),
                  ),
                  const SizedBox(height: AppSpacing.gapChip),
                  OptionCard(
                    title: 'Saran',
                    subtitle: 'Boleh menerima komentar saran & pengalaman',
                    selected: _kind == PostKind.saran,
                    onTap: () => setState(() => _kind = PostKind.saran),
                  ),
                  const SizedBox(height: AppSpacing.cardPad),
                  AppListTile(
                    title: 'Posting anonim',
                    subtitle: 'Username dan avatarmu disembunyikan dari publik',
                    showChevron: false,
                    trailing: SettingSwitch(
                      value: _isAnonymous,
                      onChanged: (bool val) =>
                          setState(() => _isAnonymous = val),
                    ),
                    onTap: () => setState(() => _isAnonymous = !_isAnonymous),
                  ),
                  const SizedBox(height: AppSpacing.gapSection),
                  Container(
                    padding: AppSpacing.optionPadding,
                    decoration: BoxDecoration(
                      color: AppColors.warmBg,
                      borderRadius: AppRadius.controlAll,
                    ),
                    child: Text(
                      'Saran obat dan dosis tidak diperbolehkan.',
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.warmText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardPad),
                  PrimaryButton(
                    label: 'Kirim',
                    isLoading: _isSubmitting,
                    onPressed: joinedRooms.isEmpty
                        ? null
                        : () => _submit(joinedRooms),
                  ),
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
