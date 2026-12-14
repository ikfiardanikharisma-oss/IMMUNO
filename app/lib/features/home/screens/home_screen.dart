import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/posts_provider.dart';
import '../../../providers/rooms_provider.dart';
import '../../../providers/session_provider.dart';
import '../widgets/feed_post_item.dart';

/// Layar Beranda utama (/beranda) dengan filter chip, reaksi, dan pull-to-refresh.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final ScrollPosition pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 160) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final User? user = ref.watch(sessionProvider).value;
    final BadgeCounts badges =
        ref.watch(badgeCountsProvider).value ?? const BadgeCounts();
    final FeedFilter filter = ref.watch(feedFilterProvider);
    final AsyncValue<List<Room>> roomsAsync = ref.watch(roomsProvider);
    final AsyncValue<FeedState> feedAsync = ref.watch(feedProvider);

    final List<String> joinedIds = user?.joinedRoomIds ??
        const <String>['r_lupus', 'r_hashimoto', 'r_curhat'];
    final List<Room> joinedRooms = (roomsAsync.value ?? const <Room>[])
        .where((Room r) => joinedIds.contains(r.id) || r.isJoined)
        .toList(growable: false);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/tulis'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        tooltip: 'Tulis cerita',
        child: const Icon(LucideIcons.plus, size: 22),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppMainHeader(
              title: 'Immuno',
              showLogo: true,
              onSearchTap: () => context.push('/cari'),
              onMessagesTap: () => context.push('/pesan'),
              onNotificationsTap: () => context.push('/notifikasi'),
              unreadMessages: badges.unreadMessages,
              unreadNotifications: badges.unreadNotifications,
            ),
            SizedBox(
              height: 44,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: AppSpacing.screenHorizontal,
                child: Row(
                  children: <Widget>[
                    Padding(
                      padding: AppSpacing.chipRight,
                      child: AppChip(
                        label: 'Untukmu',
                        isSelected: filter.scope == 'for-you',
                        onTap: () => ref
                            .read(feedFilterProvider.notifier)
                            .selectForYou(),
                      ),
                    ),
                    Padding(
                      padding: AppSpacing.chipRight,
                      child: AppChip(
                        label: 'Ruang saya',
                        isSelected: filter.scope == 'rooms',
                        onTap: () => ref
                            .read(feedFilterProvider.notifier)
                            .selectMyRooms(),
                      ),
                    ),
                    ...joinedRooms.map(
                      (Room room) => Padding(
                        padding: AppSpacing.chipRight,
                        child: AppChip(
                          label: room.name,
                          isSelected:
                              filter.scope == 'room' && filter.roomId == room.id,
                          onTap: () => ref
                              .read(feedFilterProvider.notifier)
                              .selectRoom(room.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.gapChip),
            Expanded(
              child: feedAsync.when(
                loading: () => ListView.builder(
                  padding: AppSpacing.screenPadding,
                  itemCount: 3,
                  itemBuilder: (BuildContext context, int index) {
                    return const Padding(
                      padding: AppSpacing.itemBottom,
                      child: PostCardSkeleton(),
                    );
                  },
                ),
                error: (Object error, StackTrace stackTrace) => ErrorState(
                  message: error.toString(),
                  onRetry: () => ref.read(feedProvider.notifier).refresh(),
                ),
                data: (FeedState feed) {
                  if (feed.items.isEmpty) {
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () =>
                          ref.read(feedProvider.notifier).refresh(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: AppSpacing.screenPadding,
                        children: <Widget>[
                          const SizedBox(height: AppSpacing.xxl),
                          EmptyState(
                            icon: LucideIcons.heart,
                            title: 'Belum ada cerita di sini',
                            message:
                                'Yuk bagikan ceritamu atau jelajahi Ruang lain untuk melihat lebih banyak dukungan.',
                            actionLabel: 'Tulis Cerita',
                            onAction: () => context.push('/tulis'),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () => ref.read(feedProvider.notifier).refresh(),
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: AppSpacing.screenPadding,
                      itemCount: feed.items.length + 1,
                      itemBuilder: (BuildContext context, int index) {
                        if (index == feed.items.length) {
                          if (feed.isLoadingMore) {
                            return const Padding(
                              padding: AppSpacing.itemBottom,
                              child: PostCardSkeleton(),
                            );
                          }
                          if (feed.hasMore) {
                            return Padding(
                              padding: AppSpacing.itemBottom,
                              child: SecondaryButton(
                                label: 'Muat lebih banyak',
                                onPressed: () =>
                                    ref.read(feedProvider.notifier).loadMore(),
                              ),
                            );
                          }
                          return const SizedBox(height: AppSpacing.xxl);
                        }

                        return Padding(
                          padding: AppSpacing.itemBottom,
                          child: FeedPostItem(post: feed.items[index]),
                        );
                      },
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
}
