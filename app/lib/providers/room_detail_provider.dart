import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../data/models/models.dart';
import '../data/repositories/post_repository.dart';
import 'posts_provider.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

class RoomDetailNotifier extends AsyncNotifier<Room?> {
  RoomDetailNotifier(this.roomId);

  final String roomId;

  @override
  Future<Room?> build() async {
    return ref.read(roomRepositoryProvider).getRoomById(roomId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading<Room?>();
    state = await AsyncValue.guard(() => build());
  }
}

final roomDetailProvider =
    AsyncNotifierProvider.family<RoomDetailNotifier, Room?, String>(
      RoomDetailNotifier.new,
    );

class RoomFeedNotifier extends AsyncNotifier<FeedState> {
  RoomFeedNotifier(this.roomId);

  final String roomId;

  String get _viewerId => ref.read(sessionProvider).value?.id ?? 'u_kupu';

  List<String> get _joinedRoomIds =>
      ref.read(sessionProvider).value?.joinedRoomIds ?? const <String>[];

  @override
  Future<FeedState> build() async {
    final User? user = ref.watch(sessionProvider).value;
    final List<String> friendIds = await ref.watch(friendIdsProvider.future);
    final FeedPage page = await ref.read(postRepositoryProvider).getFeedPage(
          viewerId: user?.id ?? 'u_kupu',
          scope: 'rooms',
          roomId: roomId,
          joinedRoomIds: user?.joinedRoomIds ?? const <String>[],
          friendIds: friendIds,
          offset: 0,
          limit: AppConstants.feedPageSize,
        );
    return FeedState(
      items: page.items,
      hasMore: page.hasMore,
      nextCursor: page.nextCursor,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading<FeedState>();
    state = await AsyncValue.guard(() => build());
  }

  Future<void> loadMore() async {
    final FeedState? current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    state = AsyncData<FeedState>(current.copyWith(isLoadingMore: true));
    try {
      final List<String> friendIds = await ref.read(friendIdsProvider.future);
      final FeedPage next = await ref.read(postRepositoryProvider).getFeedPage(
            viewerId: _viewerId,
            scope: 'rooms',
            roomId: roomId,
            joinedRoomIds: _joinedRoomIds,
            friendIds: friendIds,
            offset: current.items.length,
            cursor: current.nextCursor,
            limit: AppConstants.feedPageSize,
          );
      state = AsyncData<FeedState>(
        FeedState(
          items: <Post>[...current.items, ...next.items],
          hasMore: next.hasMore,
          nextCursor: next.nextCursor,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData<FeedState>(current.copyWith(isLoadingMore: false));
    }
  }

  void _replacePost(Post updated) {
    final FeedState? current = state.value;
    if (current == null) return;
    state = AsyncData<FeedState>(
      current.copyWith(
        items: current.items
            .map((Post p) => p.id == updated.id ? updated : p)
            .toList(growable: false),
      ),
    );
  }

  Future<void> toggleHug(Post post) async {
    final bool next = !post.hasHugged;
    final Post optimistic = post.copyWith(
      hasHugged: next,
      hugCount: next ? post.hugCount + 1 : (post.hugCount - 1).clamp(0, 9999),
    );
    _replacePost(optimistic);
    try {
      final Post updated = await ref.read(postRepositoryProvider).toggleHug(
            post.id,
            viewerId: _viewerId,
            isCurrentlyActive: post.hasHugged,
            basePost: post,
          );
      _replacePost(updated);
    } catch (_) {
      _replacePost(post);
      rethrow;
    }
  }

  Future<void> toggleSpirit(Post post) async {
    final bool next = !post.hasSpirited;
    final Post optimistic = post.copyWith(
      hasSpirited: next,
      spiritCount:
          next ? post.spiritCount + 1 : (post.spiritCount - 1).clamp(0, 9999),
    );
    _replacePost(optimistic);
    try {
      final Post updated = await ref.read(postRepositoryProvider).toggleSpirit(
            post.id,
            viewerId: _viewerId,
            isCurrentlyActive: post.hasSpirited,
            basePost: post,
          );
      _replacePost(updated);
    } catch (_) {
      _replacePost(post);
      rethrow;
    }
  }
}

final roomFeedProvider =
    AsyncNotifierProvider.family<RoomFeedNotifier, FeedState, String>(
      RoomFeedNotifier.new,
    );
