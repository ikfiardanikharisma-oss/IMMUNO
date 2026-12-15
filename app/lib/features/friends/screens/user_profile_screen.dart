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
import '../../../providers/chat_provider.dart';
import '../../../providers/friends_provider.dart';
import '../../../providers/posts_provider.dart';
import '../../home/widgets/feed_post_item.dart';

/// Layar Profil Pengguna Lain (/pengguna/:id) dengan 4 kondisi tombol (D-07) & Blokir.
class UserProfileScreen extends ConsumerStatefulWidget {
  const UserProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  bool _isBusy = false;

  Future<void> _runAction(Future<void> Function() action, String okMsg) async {
    setState(() => _isBusy = true);
    try {
      await action();
      if (!mounted) return;
      showAppSnackBar(context, okMsg);
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _openChat() async {
    setState(() => _isBusy = true);
    try {
      final Conversation conv = await ref
          .read(conversationsProvider.notifier)
          .openWithUser(widget.userId);
      if (!mounted) return;
      context.push('/chat/${conv.id}', extra: conv);
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _confirmRemoveFriend(String username) async {
    final bool ok = await ConfirmDialog.show(
      context,
      title: 'Hapus teman?',
      message: 'Kamu dan @$username tidak akan berteman lagi.',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
    if (!ok || !mounted) return;
    await _runAction(
      () => ref.read(userProfileProvider(widget.userId).notifier).cancelOrRemove(),
      'Pertemanan dihapus',
    );
  }

  Future<void> _confirmToggleBlock(Friend? relation) async {
    final bool isBlocked = relation == null || relation.isBlocked;
    final bool ok = await ConfirmDialog.show(
      context,
      title: isBlocked ? 'Buka blokir pengguna?' : 'Blokir pengguna?',
      message: isBlocked
          ? 'Pengguna ini dapat berinteraksi kembali denganmu.'
          : 'Pengguna yang diblokir tidak akan melihat profil atau postinganmu, dan pertemanan akan diputus.',
      confirmLabel: isBlocked ? 'Buka blokir' : 'Blokir',
      isDestructive: !isBlocked,
    );
    if (!ok || !mounted) return;
    setState(() => _isBusy = true);
    try {
      final bool nowBlocked = await ref
          .read(userProfileProvider(widget.userId).notifier)
          .toggleBlock();
      if (!mounted) return;
      showAppSnackBar(
        context,
        nowBlocked ? 'Pengguna diblokir' : 'Blokir pengguna dibuka',
      );
      if (nowBlocked) context.pop();
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Friend?> profileAsync = ref.watch(
      userProfileProvider(widget.userId),
    );
    final Friend? relation = profileAsync.value;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppSubHeader(
              title: relation != null
                  ? '@${relation.user.username}'
                  : 'Profil Anggota',
              compactTitle: true,
              trailing: PopupMenuButton<String>(
                icon: const Icon(
                  LucideIcons.ellipsisVertical,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
                onSelected: (String value) {
                  if (value == 'block') {
                    _confirmToggleBlock(relation);
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'block',
                    child: Text(
                      relation == null || relation.isBlocked
                          ? 'Buka blokir'
                          : 'Blokir pengguna',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: profileAsync.when(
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
                  onRetry: () => ref
                      .read(userProfileProvider(widget.userId).notifier)
                      .refresh(),
                ),
                data: (Friend? friend) {
                  if (friend == null) {
                    return EmptyState(
                      icon: LucideIcons.userX,
                      title: 'Pengguna tidak ditemukan',
                      message: 'Profil ini tidak tersedia atau telah diblokir.',
                      actionLabel: 'Kembali',
                      onAction: () => context.pop(),
                    );
                  }

                  final User user = friend.user;
                  final bool isPrivateLocked =
                      user.isPrivate && friend.status != FriendshipStatus.friends;
                  final AsyncValue<FeedState> postsAsync = ref.watch(
                    userPostsProvider(widget.userId),
                  );

                  return NotificationListener<ScrollNotification>(
                    onNotification: (ScrollNotification notification) {
                      if (notification.metrics.extentAfter < 160) {
                        ref
                            .read(userPostsProvider(widget.userId).notifier)
                            .loadMore();
                      }
                      return false;
                    },
                    child: ListView(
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
                            children: <Widget>[
                              AppAvatar(
                                name: user.username,
                                imageUrl: user.avatarUrl,
                                size: 64,
                              ),
                              const SizedBox(height: AppSpacing.gapChip),
                              Text(
                                '@${user.username}',
                                style: AppTextStyles.h2,
                                textAlign: TextAlign.center,
                              ),
                              if (user.conditions.isNotEmpty) ...<Widget>[
                                const SizedBox(height: AppSpacing.gapChip),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: AppSpacing.gapChip,
                                  runSpacing: AppSpacing.gapChip,
                                  children: user.conditions
                                      .map((String c) => AppTag(label: c))
                                      .toList(growable: false),
                                ),
                              ],
                              if (user.city.isNotEmpty) ...<Widget>[
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  user.city,
                                  style: AppTextStyles.meta,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                              if (user.bio.isNotEmpty) ...<Widget>[
                                const SizedBox(height: AppSpacing.gapChip),
                                Text(
                                  user.bio,
                                  style: AppTextStyles.body,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                              if (!isPrivateLocked) ...<Widget>[
                                const SizedBox(height: AppSpacing.gapSection),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: StatPair(
                                        value: '${user.postCount}',
                                        label: 'Postingan',
                                      ),
                                    ),
                                    Expanded(
                                      child: StatPair(
                                        value: '${user.friendCount}',
                                        label: 'Teman',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (isPrivateLocked) ...<Widget>[
                                const SizedBox(height: AppSpacing.gapChip),
                                Text(
                                  'Akun ini privat. Berteman untuk melihat detail profilnya.',
                                  style: AppTextStyles.meta,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                              const SizedBox(height: AppSpacing.gapSection),
                              _buildActionButton(friend),
                            ],
                          ),
                        ),
                        if (!isPrivateLocked &&
                            user.joinedRoomIds.isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppSpacing.gapSection),
                          Text('Ruang diikuti', style: AppTextStyles.h3),
                          const SizedBox(height: AppSpacing.gapChip),
                          Wrap(
                            spacing: AppSpacing.gapChip,
                            runSpacing: AppSpacing.gapChip,
                            children: user.joinedRoomIds
                                .map((String r) => AppTag(label: r))
                                .toList(growable: false),
                          ),
                        ],
                        if (!isPrivateLocked) ...<Widget>[
                          const SizedBox(height: AppSpacing.gapSection),
                          Text('Postingan', style: AppTextStyles.h3),
                          const SizedBox(height: AppSpacing.gapChip),
                          postsAsync.when(
                            loading: () => const Column(
                              children: <Widget>[
                                PostCardSkeleton(),
                                SizedBox(height: AppSpacing.gapSection),
                                PostCardSkeleton(),
                              ],
                            ),
                            error: (Object err, StackTrace st) => ErrorState(
                              message: err.toString(),
                              onRetry: () => ref
                                  .read(userPostsProvider(widget.userId).notifier)
                                  .refresh(),
                            ),
                            data: (FeedState feed) {
                              if (feed.items.isEmpty) {
                                return const EmptyState(
                                  icon: LucideIcons.heart,
                                  title: 'Belum ada postingan',
                                  message:
                                      'Pengguna ini belum memiliki postingan publik.',
                                );
                              }
                              return Column(
                                children: <Widget>[
                                  ...feed.items.map(
                                    (Post p) => FeedPostItem(post: p),
                                  ),
                                  if (feed.isLoadingMore)
                                    const Padding(
                                      padding: AppSpacing.itemBottom,
                                      child: PostCardSkeleton(),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(Friend friend) {
    return switch (friend.status) {
      FriendshipStatus.none => PrimaryButton(
          label: 'Tambah teman',
          isLoading: _isBusy,
          onPressed: _isBusy
              ? null
              : () => _runAction(
                    () => ref
                        .read(userProfileProvider(widget.userId).notifier)
                        .sendRequest(),
                    'Permintaan pertemanan terkirim',
                  ),
        ),
      FriendshipStatus.pendingOut => SecondaryButton(
          label: 'Batalkan permintaan',
          onPressed: _isBusy
              ? null
              : () => _runAction(
                    () => ref
                        .read(userProfileProvider(widget.userId).notifier)
                        .cancelOrRemove(),
                    'Permintaan dibatalkan',
                  ),
        ),
      FriendshipStatus.pendingIn => PrimaryButton(
          label: 'Terima permintaan',
          isLoading: _isBusy,
          onPressed: _isBusy
              ? null
              : () => _runAction(
                    () => ref
                        .read(userProfileProvider(widget.userId).notifier)
                        .acceptRequest(),
                    'Sekarang kalian berteman',
                  ),
        ),
      FriendshipStatus.friends => Row(
          children: <Widget>[
            Expanded(
              child: PrimaryButton(
                label: 'Kirim pesan',
                isLoading: _isBusy,
                onPressed: _isBusy ? null : _openChat,
              ),
            ),
            const SizedBox(width: AppSpacing.gapChip),
            Expanded(
              child: SecondaryButton(
                label: 'Teman',
                onPressed: _isBusy
                    ? null
                    : () => _confirmRemoveFriend(friend.user.username),
              ),
            ),
          ],
        ),
    };
  }
}
