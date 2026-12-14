import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/models.dart';
import '../data/repositories/post_repository.dart';
import 'posts_provider.dart';
import 'repository_providers.dart';

class FriendsNotifier extends AsyncNotifier<List<Friend>> {
  @override
  Future<List<Friend>> build() async {
    return ref.read(friendRepositoryProvider).getAllRelations();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<Friend>>();
    state = await AsyncValue.guard(
      () => ref.read(friendRepositoryProvider).getAllRelations(),
    );
  }

  void _invalidateRelated(String userId) {
    ref.invalidate(friendIdsProvider);
    ref.invalidate(userProfileProvider(userId));
    ref.invalidate(feedProvider);
  }

  Future<void> sendRequest(User user) async {
    final List<Friend>? previous = state.value;
    if (previous != null) {
      final List<Friend> next = <Friend>[
        ...previous.where((Friend f) => f.user.id != user.id),
        Friend(user: user, status: FriendshipStatus.pendingOut),
      ];
      state = AsyncData<List<Friend>>(next);
    }
    try {
      await ref.read(friendRepositoryProvider).sendRequest(user.id);
      _invalidateRelated(user.id);
    } catch (_) {
      if (previous != null) state = AsyncData<List<Friend>>(previous);
      rethrow;
    }
  }

  Future<void> acceptRequest(String userId) async {
    final List<Friend>? previous = state.value;
    if (previous != null) {
      state = AsyncData<List<Friend>>(
        previous
            .map(
              (Friend f) => f.user.id == userId
                  ? f.copyWith(status: FriendshipStatus.friends)
                  : f,
            )
            .toList(growable: false),
      );
    }
    try {
      await ref.read(friendRepositoryProvider).acceptRequest(userId);
      _invalidateRelated(userId);
    } catch (_) {
      if (previous != null) state = AsyncData<List<Friend>>(previous);
      rethrow;
    }
  }

  Future<void> rejectRequest(String userId) async {
    final List<Friend>? previous = state.value;
    if (previous != null) {
      state = AsyncData<List<Friend>>(
        previous
            .where((Friend f) => f.user.id != userId)
            .toList(growable: false),
      );
    }
    try {
      await ref.read(friendRepositoryProvider).rejectRequest(userId);
      _invalidateRelated(userId);
    } catch (_) {
      if (previous != null) state = AsyncData<List<Friend>>(previous);
      rethrow;
    }
  }

  Future<void> cancelOrRemove(String userId) async {
    final List<Friend>? previous = state.value;
    if (previous != null) {
      state = AsyncData<List<Friend>>(
        previous
            .where((Friend f) => f.user.id != userId)
            .toList(growable: false),
      );
    }
    try {
      await ref.read(friendRepositoryProvider).removeFriend(userId);
      _invalidateRelated(userId);
    } catch (_) {
      if (previous != null) state = AsyncData<List<Friend>>(previous);
      rethrow;
    }
  }
}

final AsyncNotifierProvider<FriendsNotifier, List<Friend>> friendsProvider =
    AsyncNotifierProvider<FriendsNotifier, List<Friend>>(FriendsNotifier.new);

class UserProfileNotifier extends AsyncNotifier<Friend?> {
  UserProfileNotifier(this.userId);

  final String userId;

  @override
  Future<Friend?> build() async {
    return ref.read(friendRepositoryProvider).getRelationByUserId(userId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading<Friend?>();
    state = await AsyncValue.guard(() => build());
  }

  Future<void> sendRequest() async {
    final Friend? current = state.value;
    if (current != null) {
      state = AsyncData<Friend?>(
        current.copyWith(status: FriendshipStatus.pendingOut),
      );
    }
    try {
      await ref.read(friendRepositoryProvider).sendRequest(userId);
      ref.invalidate(friendsProvider);
      ref.invalidate(friendIdsProvider);
    } catch (_) {
      if (current != null) state = AsyncData<Friend?>(current);
      rethrow;
    }
  }

  Future<void> cancelOrRemove() async {
    final Friend? current = state.value;
    if (current != null) {
      state = AsyncData<Friend?>(
        current.copyWith(status: FriendshipStatus.none),
      );
    }
    try {
      await ref.read(friendRepositoryProvider).removeFriend(userId);
      ref.invalidate(friendsProvider);
      ref.invalidate(friendIdsProvider);
      ref.invalidate(feedProvider);
    } catch (_) {
      if (current != null) state = AsyncData<Friend?>(current);
      rethrow;
    }
  }

  Future<void> acceptRequest() async {
    final Friend? current = state.value;
    if (current != null) {
      state = AsyncData<Friend?>(
        current.copyWith(status: FriendshipStatus.friends),
      );
    }
    try {
      await ref.read(friendRepositoryProvider).acceptRequest(userId);
      ref.invalidate(friendsProvider);
      ref.invalidate(friendIdsProvider);
      ref.invalidate(feedProvider);
    } catch (_) {
      if (current != null) state = AsyncData<Friend?>(current);
      rethrow;
    }
  }

  Future<bool> toggleBlock() async {
    final Friend updated =
        await ref.read(friendRepositoryProvider).toggleBlock(userId);
    state = AsyncData<Friend?>(updated.isBlocked ? null : updated);
    ref.invalidate(friendsProvider);
    ref.invalidate(friendIdsProvider);
    ref.invalidate(feedProvider);
    return updated.isBlocked;
  }
}

final userProfileProvider =
    AsyncNotifierProvider.family<UserProfileNotifier, Friend?, String>(
      UserProfileNotifier.new,
    );

class UserPostsNotifier extends AsyncNotifier<FeedState> {
  UserPostsNotifier(this.userId);

  final String userId;

  @override
  Future<FeedState> build() async {
    final FeedPage page =
        await ref.read(postRepositoryProvider).getUserPostsPage(userId);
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
      final FeedPage next = await ref
          .read(postRepositoryProvider)
          .getUserPostsPage(userId, cursor: current.nextCursor);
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
}

final userPostsProvider =
    AsyncNotifierProvider.family<UserPostsNotifier, FeedState, String>(
      UserPostsNotifier.new,
    );
