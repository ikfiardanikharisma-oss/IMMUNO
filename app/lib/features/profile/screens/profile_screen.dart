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
                    padding: EdgeInsets.zero,
                    children: <Widget>[
                      Padding(
                        padding: AppSpacing.screenPadding,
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
                                      if (activeUser.city.isNotEmpty ||
                                          activeUser
                                              .conditions.isNotEmpty) ...<Widget>[
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          <String>[
                                            if (activeUser.city.isNotEmpty)
                                              activeUser.city,
                                            ...activeUser.conditions,
                                          ].join(' · '),
                                          style: AppTextStyles.meta,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gapSection),
                            Row(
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
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.borderSoft),
                      InkWell(
                        onTap: () => context.push('/tersimpan'),
                        child: Padding(
                          padding: AppSpacing.screenPadding,
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                LucideIcons.bookmark,
                                size: 20,
                                color: AppColors.textPrimary,
                              ),
                              const SizedBox(width: AppSpacing.gapRow),
                              Expanded(
                                child: Text(
                                  'Tersimpan',
                                  style: AppTextStyles.body,
                                ),
                              ),
                              const Icon(
                                LucideIcons.chevronRight,
                                size: 20,
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.borderSoft),
                      Padding(
                        padding: AppSpacing.screenPadding,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _isLoggingOut ? null : _confirmLogout,
                            child: Text(
                              _isLoggingOut ? 'Keluar...' : 'Keluar',
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ),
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
