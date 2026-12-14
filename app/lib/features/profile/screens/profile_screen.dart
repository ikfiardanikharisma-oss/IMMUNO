import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/community_provider.dart';
import '../../../providers/friends_provider.dart';
import '../../../providers/session_provider.dart';

/// Layar Profil Saya (/profil) dengan informasi akun dan tombol Keluar.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isLoggingOut = false;

  Future<void> _confirmLogout() async {
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: 'Keluar dari Immuno?',
      message: 'Kamu perlu masuk kembali untuk mengakses akun ini.',
      confirmLabel: 'Keluar',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isLoggingOut = true);
    try {
      await ref.read(sessionProvider.notifier).logout();
      if (!mounted) return;
      context.go('/login');
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      showAppSnackBar(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<User?> sessionAsync = ref.watch(sessionProvider);
    final AsyncValue<List<Room>> myRoomsAsync = ref.watch(
      communityScopeRoomsProvider('mine'),
    );
    final AsyncValue<List<Friend>> friendsAsync = ref.watch(friendsProvider);
    final int friendCount = (friendsAsync.value ?? const <Friend>[])
        .where((Friend f) => f.status == FriendshipStatus.friends)
        .length;
    final User? user = sessionAsync.value;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const AppMainHeader(title: 'Profil'),
            Expanded(
              child: sessionAsync.when(
                loading: () => ListView(
                  padding: AppSpacing.screenPadding,
                  children: const <Widget>[
                    ListTileSkeleton(),
                    SizedBox(height: AppSpacing.gapSection),
                    PostCardSkeleton(),
                  ],
                ),
                error: (Object error, StackTrace stackTrace) => ErrorState(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(sessionProvider),
                ),
                data: (User? data) {
                  final User? activeUser = data ?? user;
                  if (activeUser == null) {
                    return EmptyState(
                      icon: LucideIcons.user,
                      title: 'Belum masuk',
                      message: 'Silakan masuk untuk melihat profilmu.',
                      actionLabel: 'Masuk',
                      onAction: () => context.go('/login'),
                    );
                  }

                  return ListView(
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
                            Row(
                              children: <Widget>[
                                AppAvatar(
                                  name: activeUser.username,
                                  imageUrl: activeUser.avatarUrl,
                                  size: 56,
                                ),
                                const SizedBox(width: AppSpacing.gapSection),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        '@${activeUser.username}',
                                        style: AppTextStyles.h2,
                                      ),
                                      if (activeUser.email.isNotEmpty) ...<Widget>[
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          activeUser.email,
                                          style: AppTextStyles.meta,
                                        ),
                                      ],
                                      if (activeUser.city.isNotEmpty) ...<Widget>[
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          activeUser.city,
                                          style: AppTextStyles.meta,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (activeUser.conditions.isNotEmpty) ...<Widget>[
                              const SizedBox(height: AppSpacing.gapSection),
                              Wrap(
                                spacing: AppSpacing.gapChip,
                                runSpacing: AppSpacing.gapChip,
                                children: activeUser.conditions
                                    .map((String c) => AppTag(label: c))
                                    .toList(growable: false),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gapSection),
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
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: StatPair(
                                value:
                                    '${myRoomsAsync.value?.length ?? activeUser.joinedRoomIds.length}',
                                label: 'Ruang diikuti',
                              ),
                            ),
                            Expanded(
                              child: StatPair(
                                value: '$friendCount',
                                label: 'Teman',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gapSection),
                      AppListTile(
                        title: 'Tersimpan',
                        leading: const Icon(
                          LucideIcons.bookmark,
                          size: 20,
                          color: AppColors.textPrimary,
                        ),
                        onTap: () => context.push('/tersimpan'),
                      ),
                      const SizedBox(height: AppSpacing.gapSection),
                      DangerButton(
                        label: 'Keluar',
                        icon: LucideIcons.logOut,
                        isLoading: _isLoggingOut,
                        onPressed: _isLoggingOut ? null : _confirmLogout,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
