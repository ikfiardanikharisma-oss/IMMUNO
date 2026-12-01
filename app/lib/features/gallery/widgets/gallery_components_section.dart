import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';

/// Bagian komponen kompleks (tabs, list tile, switch, option, post, chat, state).
class GalleryComponentsSection extends StatefulWidget {
  const GalleryComponentsSection({super.key});

  @override
  State<GalleryComponentsSection> createState() =>
      _GalleryComponentsSectionState();
}

class _GalleryComponentsSectionState extends State<GalleryComponentsSection> {
  int _selectedTab = 0;
  bool _switchValue = true;
  int _selectedOption = 0;
  bool _hugged = true;
  int _hugCount = 24;
  bool _spirited = false;
  int _spiritCount = 15;
  bool _bookmarked = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('5. Tab, Daftar, Switch & Pilihan', style: AppTextStyles.h3),
        const SizedBox(height: AppSpacing.gapChip),
        AppTabs(
          tabs: const <String>['Postingan', 'Event', 'Anggota', 'Aturan'],
          selectedIndex: _selectedTab,
          onChanged: (int i) => setState(() => _selectedTab = i),
        ),
        const SizedBox(height: AppSpacing.gapSection),
        AppListTile(
          title: 'Privasi & Keamanan',
          subtitle: 'Atur siapa yang dapat melihat profilmu',
          leading: const Icon(LucideIcons.shield, color: AppColors.primary),
          onTap: () => showAppSnackBar(context, 'Contoh AppListTile ditekan'),
        ),
        const SizedBox(height: AppSpacing.gapChip),
        AppListTile(
          title: 'Notifikasi dukungan',
          subtitle: 'Beri tahu saat teman mengirim Peluk',
          showChevron: false,
          trailing: SettingSwitch(
            value: _switchValue,
            onChanged: (bool v) => setState(() => _switchValue = v),
          ),
          onTap: () => setState(() => _switchValue = !_switchValue),
        ),
        const SizedBox(height: AppSpacing.gapSection),
        OptionCard(
          title: 'Butuh Didengar',
          subtitle: 'Tutup komentar saran, fokus dukungan hangat',
          selected: _selectedOption == 0,
          onTap: () => setState(() => _selectedOption = 0),
        ),
        const SizedBox(height: AppSpacing.gapChip),
        OptionCard(
          title: 'Butuh Saran',
          subtitle: 'Terbuka menerima masukan pengalaman anggota lain',
          selected: _selectedOption == 1,
          onTap: () => setState(() => _selectedOption = 1),
        ),
        const SizedBox(height: AppSpacing.cardPad),
        Text('6. PostCard & ReactionButton', style: AppTextStyles.h3),
        const SizedBox(height: AppSpacing.gapChip),
        PostCard(
          authorUsername: 'rembulan',
          roomName: 'Lupus',
          timeLabel: '2 jam lalu',
          isDidengar: true,
          isPinned: true,
          content:
              'Pelan-pelan itu tetap maju. Hari ini aku memilih beristirahat lebih awal agar besok lebih segar.',
          mediaLabel: 'Foto jurnal sore',
          hugCount: _hugCount,
          hasHugged: _hugged,
          spiritCount: _spiritCount,
          hasSpirited: _spirited,
          commentCount: 2,
          isBookmarked: _bookmarked,
          onHugTap: () {
            setState(() {
              _hugged = !_hugged;
              _hugCount += _hugged ? 1 : -1;
            });
          },
          onSpiritTap: () {
            setState(() {
              _spirited = !_spirited;
              _spiritCount += _spirited ? 1 : -1;
            });
          },
          onBookmarkTap: () => setState(() => _bookmarked = !_bookmarked),
        ),
        const SizedBox(height: AppSpacing.gapSection),
        const PostCard(
          authorUsername: 'senja_tenang',
          roomName: 'Hashimoto',
          timeLabel: 'Kemarin',
          isDidengar: false,
          isAnonymous: true,
          content:
              'Bagaimana cara kalian mengatur jadwal belajar saat energi lagi turun?',
          mediaLabel: 'Video catatan belajar',
          isVideo: true,
          videoDuration: '00:42',
          hugCount: 16,
          spiritCount: 0,
          commentCount: 5,
        ),
        const SizedBox(height: AppSpacing.cardPad),
        Text('7. Media, Chat, Event & Statistik', style: AppTextStyles.h3),
        const SizedBox(height: AppSpacing.gapChip),
        Row(
          children: <Widget>[
            MediaThumb(
              label: 'Foto 1',
              onRemove: () => showAppSnackBar(context, 'Thumbnail dihapus'),
            ),
            const SizedBox(width: AppSpacing.gapChip),
            const MediaThumb(label: 'Video', isVideo: true),
            const SizedBox(width: AppSpacing.gapRow),
            const DateBlock(day: '23', monthUpper: 'NOV'),
          ],
        ),
        const SizedBox(height: AppSpacing.gapSection),
        const MediaGrid(
          labels: <String>['Jurnal', 'Teh sore', 'Catatan'],
        ),
        const SizedBox(height: AppSpacing.gapSection),
        const ChatBubble(
          text: 'Halo, apa kabar hari ini?',
          isSelf: false,
          timeLabel: '14.20',
        ),
        const SizedBox(height: AppSpacing.gapChip),
        const ChatBubble(
          text: 'Lumayan tenang hari ini, terima kasih sudah menyapa.',
          isSelf: true,
          timeLabel: '14.22',
        ),
        const SizedBox(height: AppSpacing.gapChip),
        const ChatBubble(
          photoLabel: 'Foto secangkir teh',
          isSelf: false,
          timeLabel: '14.25',
        ),
        const SizedBox(height: AppSpacing.gapSection),
        Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.cardAll,
            border: Border.all(color: AppColors.borderSoft, width: 1),
          ),
          child: const StatPairRow(
            items: <StatPair>[
              StatPair(value: '12', label: 'Postingan'),
              StatPair(value: '8', label: 'Teman'),
              StatPair(value: '46', label: 'Dukungan'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.cardPad),
        Text('8. State Memuat, Kosong, Galat & Dialog', style: AppTextStyles.h3),
        const SizedBox(height: AppSpacing.gapChip),
        const PostCardSkeleton(),
        const SizedBox(height: AppSpacing.gapSection),
        const EmptyState(
          icon: LucideIcons.heart,
          title: 'Belum ada cerita di sini',
          message: 'Cerita hangat dari teman-teman akan tampil di bagian ini.',
        ),
        ErrorState(
          onRetry: () => showAppSnackBar(context, 'Mencoba memuat ulang...'),
        ),
        const SizedBox(height: AppSpacing.gapChip),
        SecondaryButton(
          label: 'Tampilkan ConfirmDialog',
          onPressed: () async {
            final bool confirmed = await ConfirmDialog.show(
              context,
              title: 'Keluar dari akun?',
              message: 'Kamu bisa masuk kembali kapan saja dengan username demo.',
              confirmLabel: 'Keluar',
              isDestructive: true,
            );
            if (!context.mounted) return;
            showAppSnackBar(
              context,
              confirmed ? 'Dikonfirmasi' : 'Dibatalkan',
            );
          },
        ),
      ],
    );
  }
}
