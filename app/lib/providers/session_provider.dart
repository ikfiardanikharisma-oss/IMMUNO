import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/models.dart';
import 'community_provider.dart';
import 'friends_provider.dart';
import 'post_detail_provider.dart';
import 'posts_provider.dart';
import 'repository_providers.dart';
import 'room_detail_provider.dart';
import 'rooms_provider.dart';

class SessionNotifier extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    return ref.read(authRepositoryProvider).restoreSession();
  }

  void _resetUserScopedState() {
    ref.invalidate(feedFilterProvider);
    ref.invalidate(roomsProvider);
    ref.invalidate(communityQueryProvider);
    ref.invalidate(communityScopeRoomsProvider);
    ref.invalidate(roomDetailProvider);
    ref.invalidate(roomFeedProvider);
    ref.invalidate(postDetailProvider);
    ref.invalidate(postCommentsProvider);
    ref.invalidate(savedPostsProvider);
    ref.invalidate(badgeCountsProvider);
    ref.invalidate(friendIdsProvider);
    ref.invalidate(friendsProvider);
    ref.invalidate(userProfileProvider);
  }

  Future<void> login(String identifier, String password) async {
    state = const AsyncLoading<User?>();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).login(
            identifier: identifier,
            password: password,
          ),
    );
    if (state.value != null) {
      _resetUserScopedState();
    }
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    required List<String> conditions,
    required String city,
  }) async {
    state = const AsyncLoading<User?>();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).register(
            username: username,
            email: email,
            password: password,
            conditions: conditions,
            city: city,
          ),
    );
    if (state.value != null) {
      _resetUserScopedState();
    }
  }

  Future<void> updateUser(User updated) async {
    final User saved =
        await ref.read(authRepositoryProvider).updateProfile(updated);
    state = AsyncData<User?>(saved);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    _resetUserScopedState();
    state = const AsyncData<User?>(null);
  }

  /// Dipanggil interceptor saat menerima 401 pada endpoint terproteksi.
  void handleUnauthorized() {
    _resetUserScopedState();
    state = const AsyncData<User?>(null);
  }
}

final AsyncNotifierProvider<SessionNotifier, User?> sessionProvider =
    AsyncNotifierProvider<SessionNotifier, User?>(SessionNotifier.new);

class BadgeCounts {
  const BadgeCounts({
    this.unreadMessages = 0,
    this.unreadNotifications = 0,
  });

  final int unreadMessages;
  final int unreadNotifications;
}

final FutureProvider<BadgeCounts> badgeCountsProvider =
    FutureProvider<BadgeCounts>((Ref ref) async {
      final List<Conversation> convs =
          await ref.read(chatRepositoryProvider).getConversations();
      final List<NotificationItem> notifs =
          await ref.read(notificationRepositoryProvider).getNotifications();
      final int msgCount = convs.fold<int>(
        0,
        (int sum, Conversation c) => sum + c.unreadCount,
      );
      final int notifCount =
          notifs.where((NotificationItem n) => !n.isRead).length;
      return BadgeCounts(
        unreadMessages: msgCount,
        unreadNotifications: notifCount,
      );
    });
