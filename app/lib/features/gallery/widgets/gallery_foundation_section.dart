import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

/// Bagian fondasi visual (logo, warna, tipografi, avatar, tag, tombol, input).
class GalleryFoundationSection extends StatefulWidget {
  const GalleryFoundationSection({super.key});

  @override
  State<GalleryFoundationSection> createState() =>
      _GalleryFoundationSectionState();
}

class _GalleryFoundationSectionState extends State<GalleryFoundationSection> {
  int _selectedChip = 0;
  final List<String> _chips = const <String>[
    'Untukmu',
    'Lupus',
    'Hashimoto',
    'Curhat',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle('1. Logo & Token Warna'),
        const SizedBox(height: AppSpacing.gapChip),
        Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.cardAll,
            border: Border.all(color: AppColors.borderSoft, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const ImmunoLogo(size: 30),
                  const SizedBox(width: AppSpacing.gapRow),
                  const ImmunoLogo(size: 104),
                  const SizedBox(width: AppSpacing.gapRow),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Immuno', style: AppTextStyles.h2),
                        Text(
                          'Bersama, lebih kuat.',
                          style: AppTextStyles.taglineSplash,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gapSection),
              const Wrap(
                spacing: AppSpacing.gapChip,
                runSpacing: AppSpacing.gapChip,
                children: <Widget>[
                  _ColorSwatch('primary', AppColors.primary),
                  _ColorSwatch('primaryDeep', AppColors.primaryDeep),
                  _ColorSwatch('accent', AppColors.accent),
                  _ColorSwatch('primarySoft', AppColors.primarySoft),
                  _ColorSwatch('primarySurface', AppColors.primarySurface),
                  _ColorSwatch('warmBg', AppColors.warmBg),
                  _ColorSwatch('successBg', AppColors.successBg),
                  _ColorSwatch('danger', AppColors.danger),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.cardPad),
        const _SectionTitle('2. Tipografi (Plus Jakarta Sans)'),
        const SizedBox(height: AppSpacing.gapChip),
        Container(
          width: double.infinity,
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.cardAll,
            border: Border.all(color: AppColors.borderSoft, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Display 36', style: AppTextStyles.display),
              Text('Heading 1 — 24 Bold', style: AppTextStyles.h1),
              Text('Heading 2 — 20 Bold', style: AppTextStyles.h2),
              Text('Heading 3 — 18 Bold', style: AppTextStyles.h3),
              Text('Title Item — 15 Bold', style: AppTextStyles.titleItem),
              Text(
                'Body 14 Regular — Ruang aman untuk bercerita dengan hangat.',
                style: AppTextStyles.body,
              ),
              Text('Label 13 Bold', style: AppTextStyles.label),
              Text('Meta 13 Regular · 2 jam lalu', style: AppTextStyles.meta),
              Text('Tag 12 · Micro 11', style: AppTextStyles.tag),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.cardPad),
        const _SectionTitle('3. Avatar, Tag, Chip & Lencana'),
        const SizedBox(height: AppSpacing.gapChip),
        const Wrap(
          spacing: AppSpacing.gapRow,
          runSpacing: AppSpacing.gapChip,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            AppAvatar(name: 'kupu_ungu'),
            AppAvatar(name: 'rembulan', size: 56, showWhiteBorder: true),
            AppAvatar(name: 'Anonim', isAnonymous: true),
            AppTag.didengar(),
            AppTag.saran(),
            AppTag(label: 'Disematkan'),
            AppTag(label: 'Tergabung', tone: AppTagTone.status),
            CountBadge(count: 3),
          ],
        ),
        const SizedBox(height: AppSpacing.gapSection),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List<Widget>.generate(_chips.length, (int i) {
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.gapChip),
                child: AppChip(
                  label: _chips[i],
                  isSelected: _selectedChip == i,
                  onTap: () => setState(() => _selectedChip = i),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: AppSpacing.cardPad),
        const _SectionTitle('4. Tombol & Input'),
        const SizedBox(height: AppSpacing.gapChip),
        PrimaryButton(
          label: 'Primary Button',
          icon: LucideIcons.check,
          onPressed: () {},
        ),
        const SizedBox(height: AppSpacing.gapChip),
        const PrimaryButton(label: 'Loading', isLoading: true),
        const SizedBox(height: AppSpacing.gapChip),
        const PrimaryButton(label: 'Nonaktif'),
        const SizedBox(height: AppSpacing.gapChip),
        SecondaryButton(label: 'Secondary Button', onPressed: () {}),
        const SizedBox(height: AppSpacing.gapChip),
        DangerButton(
          label: 'Keluar / Hapus Akun',
          icon: LucideIcons.logOut,
          onPressed: () {},
        ),
        const SizedBox(height: AppSpacing.gapSection),
        const AppTextField(
          label: 'Username samaran',
          hint: 'mis. kupu_ungu',
          helperText: 'Nama aslimu tidak ditampilkan.',
        ),
        const SizedBox(height: AppSpacing.gapSection),
        const AppTextField(
          label: 'Kata sandi',
          hint: 'Minimal 8 karakter',
          obscureText: true,
          errorText: 'Kata sandi minimal 8 karakter ya.',
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTextStyles.h3);
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch(this.name, this.color);

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadius.badgeAll,
            border: Border.all(color: AppColors.border, width: 1),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(name, style: AppTextStyles.tag),
      ],
    );
  }
}
