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
import '../../../providers/posts_provider.dart';
import '../../../providers/room_detail_provider.dart';
import '../../home/widgets/feed_post_item.dart';

/// Layar Detail Ruang (/ruang/:id) menampilkan info Ruang dan feed postingannya.
class RoomDetailScreen extends ConsumerStatefulWidget {
  const RoomDetailScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends ConsumerState<RoomDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  int _selectedTab = 0; // 0 = Postingan, 1 = Event, 2 = Aturan
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _selectedTab != 0) return;
    final ScrollPosition pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 160) {
      ref.read(roomFeedProvider(widget.roomId).notifier).loadMore();
    }
  }

  Future<void> _joinRoom(Room room) async {
    setState(() => _isJoining = true);
    try {
      await ref
          .read(communityScopeRoomsProvider('explore').notifier)
          .joinRoom(room.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Berhasil bergabung ke ${room.name}');
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    } finally {
      if (mounted) {
        setState(() => _isJoining = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Room?> roomAsync = ref.watch(
      roomDetailProvider(widget.roomId),
    );
    final AsyncValue<FeedState> feedAsync = ref.watch(
      roomFeedProvider(widget.roomId),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppSubHeader(
              title: roomAsync.value?.name ?? 'Detail Ruang',
              compactTitle: true,
            ),
            Expanded(
              child: roomAsync.when(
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
                      .read(roomDetailProvider(widget.roomId).notifier)
                      .refresh(),
                ),
                data: (Room? room) {
                  if (room == null) {
                    return EmptyState(
                      icon: LucideIcons.users,
                      title: 'Ruang tidak ditemukan',
                      message: 'Ruang ini mungkin sudah tidak tersedia.',
                      actionLabel: 'Kembali',
                      onAction: () => context.pop(),
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      await Future.wait(<Future<void>>[
                        ref
                            .read(roomDetailProvider(widget.roomId).notifier)
                            .refresh(),
                        ref
                            .read(roomFeedProvider(widget.roomId).notifier)
                            .refresh(),
                      ]);
                    },
                    child: ListView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          room.name,
                                          style: AppTextStyles.h2,
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Wrap(
                                          spacing: AppSpacing.gapChip,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: <Widget>[
                                            AppTag(label: room.category.label),
                                            Text(
                                              '${room.memberCount} anggota',
                                              style: AppTextStyles.metaTabular,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.gapChip),
                                  if (room.isJoined)
                                    const AppTag(label: 'Tergabung')
                                  else
                                    PrimaryButton(
                                      label: _isJoining
                                          ? 'Memproses...'
                                          : 'Gabung',
                                      isLoading: _isJoining,
                                      onPressed: _isJoining
                                          ? null
                                          : () => _joinRoom(room),
                                    ),
                                ],
                              ),
                              if (room.description.isNotEmpty) ...<Widget>[
                                const SizedBox(height: AppSpacing.gapChip),
                                Text(
                                  room.description,
                                  style: AppTextStyles.body,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gapSection),
                        AppTabs(
                          tabs: const <String>['Postingan', 'Event', 'Aturan'],
                          selectedIndex: _selectedTab,
                          onChanged: (int index) =>
                              setState(() => _selectedTab = index),
                        ),
                        const SizedBox(height: AppSpacing.gapSection),
                        if (_selectedTab == 1)
                          const EmptyState(
                            icon: LucideIcons.calendar,
                            title: 'Segera hadir',
                            message:
                                'Daftar event komunitas di Ruang ini segera hadir.',
                          )
                        else if (_selectedTab == 2)
                          const EmptyState(
                            icon: LucideIcons.shieldCheck,
                            title: 'Segera hadir',
                            message:
                                'Daftar aturan lengkap Ruang ini segera hadir.',
                          )
                        else
                          feedAsync.when(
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
                                  .read(roomFeedProvider(widget.roomId).notifier)
                                  .refresh(),
                            ),
                            data: (FeedState feed) {
                              if (feed.items.isEmpty) {
                                return const EmptyState(
                                  icon: LucideIcons.heart,
                                  title: 'Belum ada postingan di Ruang ini',
                                  message:
                                      'Jadilah yang pertama berbagi cerita di Ruang ini.',
                                );
                              }
                              return Column(
                                children: <Widget>[
                                  ...feed.items.map((Post post) {
                                    return Padding(
                                      padding: AppSpacing.itemBottom,
                                      child: FeedPostItem(
                                        post: post,
                                        onHugTap: () => ref
                                            .read(
                                              roomFeedProvider(widget.roomId)
                                                  .notifier,
                                            )
                                            .toggleHug(post),
                                        onSpiritTap: () => ref
                                            .read(
                                              roomFeedProvider(widget.roomId)
                                                  .notifier,
                                            )
                                            .toggleSpirit(post),
                                      ),
                                    );
                                  }),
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
