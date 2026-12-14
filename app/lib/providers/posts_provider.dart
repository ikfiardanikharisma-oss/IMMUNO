import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../data/models/models.dart';
import '../data/repositories/post_repository.dart';
import 'post_detail_provider.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

final FutureProvider<List<String>> friendIdsProvider =
    FutureProvider<List<String>>((Ref ref) async {
      final List<Friend> relations =
          await ref.read(friendRepositoryProvider).getAllRelations();
      return relations
          .where((Friend f) => f.status == FriendshipStatus.friends && !f.isBlocked)
          .map((Friend f) => f.user.id)
          .toList(growable: false);
    });

class FeedFilter {
  const FeedFilter({
    this.scope = 'for-you',
    this.roomId,
  });

  final String scope; // 'for-you' | 'rooms' | 'room'
  final String? roomId;
}

class FeedFilterNotifier extends Notifier<FeedFilter> {
  @override
  FeedFilter build() => const FeedFilter();

  void selectForYou() => state = const FeedFilter(scope: 'for-you');
  void selectMyRooms() => state = const FeedFilter(scope: 'rooms');
  void selectRoom(String roomId) =>
      state = FeedFilter(scope: 'room', roomId: roomId);
}

final NotifierProvider<FeedFilterNotifier, FeedFilter> feedFilterProvider =
    NotifierProvider<FeedFilterNotifier, FeedFilter>(FeedFilterNotifier.new);

class FeedState {
  const FeedState({
    required this.items,
    required this.hasMore,
    this.nextCursor,
    this.isLoadingMore = false,
  });

  final List<Post> items;
  final bool hasMore;
  final String? nextCursor;
  final bool isLoadingMore;

  FeedState copyWith({
    List<Post>? items,
    bool? hasMore,
    String? nextCursor,
    bool? isLoadingMore,
  }) {
    return FeedState(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: nextCursor ?? this.nextCursor,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class FeedNotifier extends AsyncNotifier<FeedState> {
  String get _viewerId => ref.read(sessionProvider).value?.id ?? 'u_kupu';

  Future<List<String>> _friendIds() async {
    return ref.read(friendIdsProvider.future);
  }

  List<String> _joinedRoomIds() {
    return ref.read(sessionProvider).value?.joinedRoomIds ??
        const <String>['r_lupus', 'r_hashimoto', 'r_curhat'];
  }

  @override
  Future<FeedState> build() async {
    final User? user = ref.watch(sessionProvider).value;
    final FeedFilter filter = ref.watch(feedFilterProvider);
    final List<String> friendIds = await ref.watch(friendIdsProvider.future);
    final String viewerId = user?.id ?? 'u_kupu';
    final List<String> joinedRoomIds =
        user?.joinedRoomIds ?? const <String>['r_lupus', 'r_hashimoto', 'r_curhat'];

    final FeedPage page = await ref.read(postRepositoryProvider).getFeedPage(
          viewerId: viewerId,
          scope: filter.scope,
          roomId: filter.roomId,
          joinedRoomIds: joinedRoomIds,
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
      final FeedFilter filter = ref.read(feedFilterProvider);
      final List<String> friendIds = await _friendIds();
      final FeedPage next = await ref.read(postRepositoryProvider).getFeedPage(
            viewerId: _viewerId,
            scope: filter.scope,
            roomId: filter.roomId,
            joinedRoomIds: _joinedRoomIds(),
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

  Future<Post> createPost({
    required Room room,
    required PostKind kind,
    required String content,
    required bool isAnonymous,
  }) async {
    final User author = ref.read(sessionProvider).value ??
        const User(id: 'u_kupu', email: '', username: 'kupu_ungu');
    final Post created = await ref.read(postRepositoryProvider).createPost(
          author: author,
          room: room,
          kind: kind,
          content: content,
          isAnonymous: isAnonymous,
        );
    final FeedState? current = state.value;
    if (current != null) {
      state = AsyncData<FeedState>(
        current.copyWith(items: <Post>[created, ...current.items]),
      );
    }
    return created;
  }

  Future<void> deletePost(String postId) async {
    await ref
        .read(postRepositoryProvider)
        .deletePost(postId: postId, viewerId: _viewerId);
    final FeedState? current = state.value;
    if (current != null) {
      state = AsyncData<FeedState>(
        current.copyWith(
          items: current.items
              .where((Post p) => p.id != postId)
              .toList(growable: false),
        ),
      );
    }
    ref.invalidate(savedPostsProvider);
  }

  void _replacePostInFeed(Post updated) {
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

  void adjustCommentCount(String postId, int delta) {
    final FeedState? current = state.value;
    if (current == null) return;
    state = AsyncData<FeedState>(
      current.copyWith(
        items: current.items
            .map(
              (Post p) => p.id == postId
                  ? p.copyWith(
                      commentCount: (p.commentCount + delta).clamp(0, 99999),
                    )
                  : p,
            )
            .toList(growable: false),
      ),
    );
  }

  Future<void> toggleHug(String postId, {Post? currentPost}) async {
    final FeedState? current = state.value;
    final Post? optimisticSource = current?.items
            .cast<Post?>()
            .firstWhere((Post? p) => p?.id == postId, orElse: () => null) ??
        currentPost;

    if (optimisticSource != null) {
      final bool next = !optimisticSource.hasHugged;
      final Post optimistic = optimisticSource.copyWith(
        hasHugged: next,
        hugCount: next
            ? optimisticSource.hugCount + 1
            : (optimisticSource.hugCount - 1).clamp(0, 9999),
      );
      _replacePostInFeed(optimistic);
      ref.read(postDetailProvider(postId).notifier).setOptimistic(optimistic);
    }

    try {
      final Post synced = await ref.read(postRepositoryProvider).toggleHug(
            postId,
            viewerId: _viewerId,
            isCurrentlyActive: optimisticSource?.hasHugged,
            basePost: optimisticSource,
          );
      _replacePostInFeed(synced);
      ref.read(postDetailProvider(postId).notifier).setOptimistic(synced);
      ref.invalidate(savedPostsProvider);
    } catch (_) {
      if (optimisticSource != null) {
        _replacePostInFeed(optimisticSource);
        ref
            .read(postDetailProvider(postId).notifier)
            .setOptimistic(optimisticSource);
      }
      rethrow;
    }
  }

  Future<void> toggleSpirit(String postId, {Post? currentPost}) async {
    final FeedState? current = state.value;
    final Post? optimisticSource = current?.items
            .cast<Post?>()
            .firstWhere((Post? p) => p?.id == postId, orElse: () => null) ??
        currentPost;

    if (optimisticSource != null) {
      final bool next = !optimisticSource.hasSpirited;
      final Post optimistic = optimisticSource.copyWith(
        hasSpirited: next,
        spiritCount: next
            ? optimisticSource.spiritCount + 1
            : (optimisticSource.spiritCount - 1).clamp(0, 9999),
      );
      _replacePostInFeed(optimistic);
      ref.read(postDetailProvider(postId).notifier).setOptimistic(optimistic);
    }

    try {
      final Post synced = await ref.read(postRepositoryProvider).toggleSpirit(
            postId,
            viewerId: _viewerId,
            isCurrentlyActive: optimisticSource?.hasSpirited,
            basePost: optimisticSource,
          );
      _replacePostInFeed(synced);
      ref.read(postDetailProvider(postId).notifier).setOptimistic(synced);
      ref.invalidate(savedPostsProvider);
    } catch (_) {
      if (optimisticSource != null) {
        _replacePostInFeed(optimisticSource);
        ref
            .read(postDetailProvider(postId).notifier)
            .setOptimistic(optimisticSource);
      }
      rethrow;
    }
  }

  Future<void> toggleBookmark(String postId, {Post? currentPost}) async {
    final FeedState? current = state.value;
    final Post? optimisticSource = current?.items
            .cast<Post?>()
            .firstWhere((Post? p) => p?.id == postId, orElse: () => null) ??
        currentPost;

    if (optimisticSource != null) {
      final Post optimistic = optimisticSource.copyWith(
        isBookmarked: !optimisticSource.isBookmarked,
      );
      _replacePostInFeed(optimistic);
      ref.read(postDetailProvider(postId).notifier).setOptimistic(optimistic);
    }

    try {
      final Post synced = await ref.read(postRepositoryProvider).toggleBookmark(
            postId,
            viewerId: _viewerId,
            isCurrentlyActive: optimisticSource?.isBookmarked,
            basePost: optimisticSource,
          );
      _replacePostInFeed(synced);
      ref.read(postDetailProvider(postId).notifier).setOptimistic(synced);
      ref.invalidate(savedPostsProvider);
    } catch (_) {
      if (optimisticSource != null) {
        _replacePostInFeed(optimisticSource);
        ref
            .read(postDetailProvider(postId).notifier)
            .setOptimistic(optimisticSource);
      }
      rethrow;
    }
  }
}

final AsyncNotifierProvider<FeedNotifier, FeedState> feedProvider =
    AsyncNotifierProvider<FeedNotifier, FeedState>(FeedNotifier.new);

class SavedPostsNotifier extends AsyncNotifier<FeedState> {
  @override
  Future<FeedState> build() async {
    final String viewerId = ref.watch(sessionProvider).value?.id ?? 'u_kupu';
    final List<String> friendIds = await ref.watch(friendIdsProvider.future);
    final FeedPage page = await ref
        .read(postRepositoryProvider)
        .getSavedPostsPage(viewerId: viewerId, friendIds: friendIds);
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
      final String viewerId = ref.read(sessionProvider).value?.id ?? 'u_kupu';
      final List<String> friendIds = await ref.read(friendIdsProvider.future);
      final FeedPage next = await ref
          .read(postRepositoryProvider)
          .getSavedPostsPage(
            viewerId: viewerId,
            friendIds: friendIds,
            cursor: current.nextCursor,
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

  Future<void> removeSaved(Post post) async {
    await ref
        .read(feedProvider.notifier)
        .toggleBookmark(post.id, currentPost: post);
  }
}

final AsyncNotifierProvider<SavedPostsNotifier, FeedState> savedPostsProvider =
    AsyncNotifierProvider<SavedPostsNotifier, FeedState>(
      SavedPostsNotifier.new,
    );
