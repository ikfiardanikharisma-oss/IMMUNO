import 'dart:async';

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
import '../../../providers/repository_providers.dart';

/// Layar Teman (/teman) dengan tab Teman saya, Permintaan, dan Cari pengguna.
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  int _selectedTab = 0; // 0 = Teman saya, 1 = Permintaan, 2 = Cari
  bool _isSearching = false;
  String? _searchError;
  List<User> _searchResults = const <User>[];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    final String q = value.trim();
    if (q.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchError = null;
        _searchResults = const <User>[];
      });
      return;
    }
    if (q.length < 2) {
      setState(() {
        _isSearching = false;
        _searchError = 'Kata kunci pencarian minimal 2 karakter.';
        _searchResults = const <User>[];
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () => _runSearch(q));
  }

  Future<void> _runSearch(String query) async {
    setState(() {
      _isSearching = true;
      _searchError = null;
    });
    try {
      final List<User> users =
          await ref.read(friendRepositoryProvider).searchUsers(query);
      if (!mounted || _searchController.text.trim() != query) return;
      setState(() {
        _isSearching = false;
        _searchResults = users;
      });
    } catch (error) {
      if (!mounted || _searchController.text.trim() != query) return;
      setState(() {
        _isSearching = false;
        _searchError = error.toString();
      });
    }
  }

  Future<void> _runAction(Future<void> Function() action, String okMsg) async {
    try {
      await action();
      if (!mounted) return;
      showAppSnackBar(context, okMsg);
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    }
  }

  Future<void> _openChatWith(String userId) async {
    try {
      final Conversation conv =
          await ref.read(conversationsProvider.notifier).openWithUser(userId);
      if (!mounted) return;
      context.push('/chat/${conv.id}', extra: conv);
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    }
  }

  Future<void> _confirmRemove(User user) async {
    final bool ok = await ConfirmDialog.show(
      context,
      title: 'Hapus teman?',
      message: 'Kamu dan @${user.username} tidak akan berteman lagi.',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
    if (!ok || !mounted) return;
    await _runAction(
      () => ref.read(friendsProvider.notifier).cancelOrRemove(user.id),
      'Pertemanan dihapus',
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Friend>> relationsAsync = ref.watch(friendsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const AppMainHeader(title: 'Teman Senasib'),
            AppTabs(
              tabs: const <String>['Teman saya', 'Permintaan', 'Cari'],
              selectedIndex: _selectedTab,
              onChanged: (int i) => setState(() => _selectedTab = i),
            ),
            Expanded(
              child: _selectedTab == 2
                  ? _buildSearchTab(relationsAsync.value ?? const <Friend>[])
                  : relationsAsync.when(
                      loading: () => ListView.builder(
                        padding: AppSpacing.screenPadding,
                        itemCount: 4,
                        itemBuilder: (BuildContext context, int index) =>
                            const Padding(
                          padding: AppSpacing.itemBottom,
                          child: ListTileSkeleton(),
                        ),
                      ),
                      error: (Object error, StackTrace stackTrace) =>
                          ErrorState(
                        message: error.toString(),
                        onRetry: () =>
                            ref.read(friendsProvider.notifier).refresh(),
                      ),
                      data: (List<Friend> relations) {
                        if (_selectedTab == 0) {
                          return _buildFriendsTab(relations);
                        }
                        return _buildRequestsTab(relations);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendsTab(List<Friend> relations) {
    final List<Friend> friends = relations
        .where((Friend f) => f.status == FriendshipStatus.friends)
        .toList(growable: false);

    if (friends.isEmpty) {
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(friendsProvider.notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppSpacing.screenPadding,
          children: <Widget>[
            const SizedBox(height: AppSpacing.xxl),
            EmptyState(
              icon: LucideIcons.users,
              title: 'Belum ada teman',
              message: 'Cari pengguna lain untuk mulai berteman.',
              actionLabel: 'Cari pengguna',
              onAction: () => setState(() => _selectedTab = 2),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(friendsProvider.notifier).refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.screenPadding,
        itemCount: friends.length,
        itemBuilder: (BuildContext context, int index) {
          final Friend f = friends[index];
          return Padding(
            padding: AppSpacing.itemBottom,
            child: _UserRelationCard(
              user: f.user,
              onTap: () => context.push('/pengguna/${f.user.id}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    tooltip: 'Kirim pesan',
                    onPressed: () => _openChatWith(f.user.id),
                    icon: const Icon(
                      LucideIcons.messageSquare,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      LucideIcons.ellipsisVertical,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    onSelected: (String value) {
                      if (value == 'remove') {
                        _confirmRemove(f.user);
                      }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'remove',
                        child: Text(
                          'Hapus teman',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRequestsTab(List<Friend> relations) {
    final List<Friend> incoming = relations
        .where((Friend f) => f.status == FriendshipStatus.pendingIn)
        .toList(growable: false);
    final List<Friend> outgoing = relations
        .where((Friend f) => f.status == FriendshipStatus.pendingOut)
        .toList(growable: false);

    if (incoming.isEmpty && outgoing.isEmpty) {
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(friendsProvider.notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppSpacing.screenPadding,
          children: const <Widget>[
            SizedBox(height: AppSpacing.xxl),
            EmptyState(
              icon: LucideIcons.userPlus,
              title: 'Belum ada permintaan teman',
              message: 'Permintaan masuk dan terkirim akan tampil di sini.',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(friendsProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.screenPadding,
        children: <Widget>[
          Text(
            'Permintaan masuk (${incoming.length})',
            style: AppTextStyles.h3,
          ),
          const SizedBox(height: AppSpacing.gapChip),
          if (incoming.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.gapSection),
              child: Text(
                'Belum ada permintaan masuk.',
                style: AppTextStyles.meta,
              ),
            )
          else
            ...incoming.map(
              (Friend f) => Padding(
                padding: AppSpacing.itemBottom,
                child: Container(
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.cardAll,
                    border: Border.all(color: AppColors.borderSoft, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      InkWell(
                        onTap: () => context.push('/pengguna/${f.user.id}'),
                        child: Row(
                          children: <Widget>[
                            AppAvatar(
                              name: f.user.username,
                              imageUrl: f.user.avatarUrl,
                              size: 44,
                            ),
                            const SizedBox(width: AppSpacing.gapChip),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    '@${f.user.username}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.titleItem,
                                  ),
                                  if (f.user.bio.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      f.user.bio,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.meta,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gapCard),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: SecondaryButton(
                              label: 'Tolak',
                              onPressed: () => _runAction(
                                () => ref
                                    .read(friendsProvider.notifier)
                                    .rejectRequest(f.user.id),
                                'Permintaan ditolak',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gapChip),
                          Expanded(
                            child: PrimaryButton(
                              label: 'Terima',
                              onPressed: () => _runAction(
                                () => ref
                                    .read(friendsProvider.notifier)
                                    .acceptRequest(f.user.id),
                                'Sekarang kalian berteman',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.gapSection),
          Text(
            'Permintaan terkirim (${outgoing.length})',
            style: AppTextStyles.h3,
          ),
          const SizedBox(height: AppSpacing.gapChip),
          if (outgoing.isEmpty)
            Text(
              'Belum ada permintaan terkirim.',
              style: AppTextStyles.meta,
            )
          else
            ...outgoing.map(
              (Friend f) => Padding(
                padding: AppSpacing.itemBottom,
                child: _UserRelationCard(
                  user: f.user,
                  onTap: () => context.push('/pengguna/${f.user.id}'),
                  trailing: SecondaryButton(
                    label: 'Batalkan',
                    onPressed: () => _runAction(
                      () => ref
                          .read(friendsProvider.notifier)
                          .cancelOrRemove(f.user.id),
                      'Permintaan dibatalkan',
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchTab(List<Friend> relations) {
    final String query = _searchController.text.trim();
    return Column(
      children: <Widget>[
        Padding(
          padding: AppSpacing.screenPadding,
          child: AppTextField(
            controller: _searchController,
            hint: 'Cari username pengguna...',
            prefixIcon: const Icon(
              LucideIcons.search,
              size: 18,
              color: AppColors.textMuted,
            ),
            onChanged: _onSearchChanged,
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      _onSearchChanged('');
                    },
                    icon: const Icon(
                      LucideIcons.x,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  )
                : null,
          ),
        ),
        Expanded(
          child: query.isEmpty
              ? const EmptyState(
                  icon: LucideIcons.search,
                  title: 'Cari teman baru',
                  message: 'Ketik minimal 2 huruf username untuk mencari.',
                )
              : _isSearching
                  ? ListView.builder(
                      padding: AppSpacing.screenHorizontal,
                      itemCount: 3,
                      itemBuilder: (BuildContext context, int index) =>
                          const Padding(
                        padding: AppSpacing.itemBottom,
                        child: ListTileSkeleton(),
                      ),
                    )
                  : _searchError != null
                      ? ErrorState(
                          message: _searchError!,
                          onRetry: () => _runSearch(query),
                        )
                      : _searchResults.isEmpty
                          ? const EmptyState(
                              icon: LucideIcons.users,
                              title: 'Pengguna tidak ditemukan',
                              message: 'Coba kata kunci username lain.',
                            )
                          : ListView.builder(
                              padding: AppSpacing.screenHorizontal,
                              itemCount: _searchResults.length,
                              itemBuilder: (BuildContext context, int index) {
                                final User user = _searchResults[index];
                                final Friend? rel = relations
                                    .cast<Friend?>()
                                    .firstWhere(
                                      (Friend? r) => r?.user.id == user.id,
                                      orElse: () => null,
                                    );
                                final FriendshipStatus status =
                                    rel?.status ?? FriendshipStatus.none;

                                return Padding(
                                  padding: AppSpacing.itemBottom,
                                  child: _UserRelationCard(
                                    user: user,
                                    onTap: () =>
                                        context.push('/pengguna/${user.id}'),
                                    trailing: _buildSearchAction(user, status),
                                  ),
                                );
                              },
                            ),
        ),
      ],
    );
  }

  Widget _buildSearchAction(User user, FriendshipStatus status) {
    return switch (status) {
      FriendshipStatus.friends => const AppTag(label: 'Teman'),
      FriendshipStatus.pendingOut => SecondaryButton(
          label: 'Batalkan',
          onPressed: () => _runAction(
            () => ref.read(friendsProvider.notifier).cancelOrRemove(user.id),
            'Permintaan dibatalkan',
          ),
        ),
      FriendshipStatus.pendingIn => SecondaryButton(
          label: 'Terima',
          onPressed: () => _runAction(
            () => ref.read(friendsProvider.notifier).acceptRequest(user.id),
            'Sekarang kalian berteman',
          ),
        ),
      FriendshipStatus.none => SecondaryButton(
          label: 'Tambah',
          onPressed: () => _runAction(
            () => ref.read(friendsProvider.notifier).sendRequest(user),
            'Permintaan pertemanan terkirim',
          ),
        ),
    };
  }
}

class _UserRelationCard extends StatelessWidget {
  const _UserRelationCard({
    required this.user,
    required this.onTap,
    required this.trailing,
  });

  final User user;
  final VoidCallback onTap;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.cardAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardAll,
        child: Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardAll,
            border: Border.all(color: AppColors.borderSoft, width: 1),
          ),
          child: Row(
            children: <Widget>[
              AppAvatar(
                name: user.username,
                imageUrl: user.avatarUrl,
                size: 44,
              ),
              const SizedBox(width: AppSpacing.gapChip),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '@${user.username}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleItem,
                    ),
                    if (user.conditions.isNotEmpty ||
                        user.city.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        <String>[
                          ...user.conditions,
                          if (user.city.isNotEmpty) user.city,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.meta,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gapChip),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: trailing,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
