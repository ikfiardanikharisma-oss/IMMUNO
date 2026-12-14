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
import '../../../providers/community_provider.dart';
import '../../../providers/session_provider.dart';

/// Layar Komunitas (/komunitas) dengan tab Ruang saya dan Jelajahi.
class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  int _selectedTab = 0; // 0 = Ruang saya ('mine'), 1 = Jelajahi ('explore')
  String? _joiningRoomId;

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(communityQueryProvider);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  String get _scope => _selectedTab == 0 ? 'mine' : 'explore';

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      ref.read(communityQueryProvider.notifier).setQuery(value);
    });
  }

  Future<void> _joinRoom(Room room) async {
    setState(() => _joiningRoomId = room.id);
    try {
      await ref
          .read(communityScopeRoomsProvider(_scope).notifier)
          .joinRoom(room.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Berhasil bergabung ke ${room.name}');
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    } finally {
      if (mounted) {
        setState(() => _joiningRoomId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Room>> roomsAsync = ref.watch(
      communityScopeRoomsProvider(_scope),
    );
    final BadgeCounts badges =
        ref.watch(badgeCountsProvider).value ?? const BadgeCounts();
    final String query = ref.watch(communityQueryProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppMainHeader(
              title: 'Komunitas',
              onSearchTap: () => context.push('/cari'),
              onNotificationsTap: () => context.push('/notifikasi'),
              unreadNotifications: badges.unreadNotifications,
            ),
            AppTabs(
              tabs: const <String>['Ruang saya', 'Jelajahi'],
              selectedIndex: _selectedTab,
              onChanged: (int index) => setState(() => _selectedTab = index),
            ),
            const SizedBox(height: AppSpacing.gapChip),
            Padding(
              padding: AppSpacing.screenHorizontal,
              child: AppTextField(
                controller: _searchController,
                hint: 'Cari ruang atau topik',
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
                          ref.read(communityQueryProvider.notifier).clear();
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
            const SizedBox(height: AppSpacing.gapChip),
            Expanded(
              child: roomsAsync.when(
                loading: () => ListView.builder(
                  padding: AppSpacing.screenPadding,
                  itemCount: 4,
                  itemBuilder: (BuildContext context, int index) =>
                      const Padding(
                    padding: AppSpacing.itemBottom,
                    child: ListTileSkeleton(),
                  ),
                ),
                error: (Object error, StackTrace stackTrace) => ErrorState(
                  message: error.toString(),
                  onRetry: () => ref
                      .read(communityScopeRoomsProvider(_scope).notifier)
                      .refresh(),
                ),
                data: (List<Room> rooms) {
                  if (rooms.isEmpty) {
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => ref
                          .read(communityScopeRoomsProvider(_scope).notifier)
                          .refresh(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: AppSpacing.screenPadding,
                        children: <Widget>[
                          const SizedBox(height: AppSpacing.xxl),
                          EmptyState(
                            icon: LucideIcons.users,
                            title: _selectedTab == 0
                                ? 'Belum ada Ruang diikuti'
                                : 'Ruang tidak ditemukan',
                            message: _selectedTab == 0
                                ? 'Jelajahi Ruang untuk menemukan komunitas yang nyaman untukmu.'
                                : 'Coba kata kunci lain untuk mencari Ruang.',
                            actionLabel:
                                _selectedTab == 0 ? 'Jelajahi Ruang' : null,
                            onAction: _selectedTab == 0
                                ? () => setState(() => _selectedTab = 1)
                                : null,
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () => ref
                        .read(communityScopeRoomsProvider(_scope).notifier)
                        .refresh(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: AppSpacing.screenPadding,
                      itemCount: rooms.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Room room = rooms[index];
                        return Padding(
                          padding: AppSpacing.itemBottom,
                          child: _RoomCard(
                            room: room,
                            isJoining: _joiningRoomId == room.id,
                            onTap: () => context.push('/ruang/${room.id}'),
                            onJoinTap:
                                room.isJoined ? null : () => _joinRoom(room),
                          ),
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

class _RoomCard extends StatelessWidget {
  const _RoomCard({
    required this.room,
    required this.isJoining,
    required this.onTap,
    this.onJoinTap,
  });

  final Room room;
  final bool isJoining;
  final VoidCallback onTap;
  final VoidCallback? onJoinTap;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(room.name, style: AppTextStyles.h3),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.gapChip,
                          crossAxisAlignment: WrapCrossAlignment.center,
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
                    SizedBox(
                      width: 96,
                      child: SecondaryButton(
                        label: isJoining ? '...' : 'Gabung',
                        onPressed: isJoining ? null : onJoinTap,
                      ),
                    ),
                ],
              ),
              if (room.description.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.gapChip),
                Text(
                  room.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
