import '../mock/mock_data.dart';
import '../models/models.dart';

abstract class FriendRepository {
  Future<List<Friend>> getAllRelations();
  Future<Friend?> getRelationByUserId(String userId);
  Future<Friend> sendRequest(String userId);
  Future<Friend> cancelRequest(String userId);
  Future<Friend> acceptRequest(String userId);
  Future<Friend> rejectRequest(String userId);
  Future<Friend> removeFriend(String userId);
  Future<Friend> toggleBlock(String userId);
  Future<List<User>> searchUsers(String query);
}

class MockFriendRepository implements FriendRepository {
  final List<Friend> _relations = MockSocialData.buildInitialFriends(
    MockUsersData.otherUsers,
  );

  @override
  Future<List<Friend>> getAllRelations() async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Friend>[];
    return List<Friend>.unmodifiable(_relations);
  }

  @override
  Future<Friend?> getRelationByUserId(String userId) async {
    await simulateMockNetwork();
    for (final Friend f in _relations) {
      if (f.user.id == userId) return f;
    }
    for (final User u in MockUsersData.otherUsers) {
      if (u.id == userId) {
        final Friend created = Friend(user: u, status: FriendshipStatus.none);
        _relations.add(created);
        return created;
      }
    }
    return null;
  }

  Future<Friend> _updateStatus(
    String userId,
    FriendshipStatus status, {
    bool? isBlocked,
  }) async {
    await simulateMockNetwork();
    final int idx = _relations.indexWhere((Friend f) => f.user.id == userId);
    if (idx >= 0) {
      final Friend updated = _relations[idx].copyWith(
        status: status,
        isBlocked: isBlocked ?? _relations[idx].isBlocked,
      );
      _relations[idx] = updated;
      return updated;
    }
    final User user = MockUsersData.otherUsers.firstWhere(
      (User u) => u.id == userId,
    );
    final Friend created = Friend(
      user: user,
      status: status,
      isBlocked: isBlocked ?? false,
    );
    _relations.add(created);
    return created;
  }

  @override
  Future<Friend> sendRequest(String userId) =>
      _updateStatus(userId, FriendshipStatus.pendingOut);

  @override
  Future<Friend> cancelRequest(String userId) =>
      _updateStatus(userId, FriendshipStatus.none);

  @override
  Future<Friend> acceptRequest(String userId) =>
      _updateStatus(userId, FriendshipStatus.friends);

  @override
  Future<Friend> rejectRequest(String userId) =>
      _updateStatus(userId, FriendshipStatus.none);

  @override
  Future<Friend> removeFriend(String userId) =>
      _updateStatus(userId, FriendshipStatus.none);

  @override
  Future<Friend> toggleBlock(String userId) async {
    final Friend? existing = await getRelationByUserId(userId);
    final bool nextBlocked = !(existing?.isBlocked ?? false);
    return _updateStatus(
      userId,
      nextBlocked ? FriendshipStatus.none : (existing?.status ?? FriendshipStatus.none),
      isBlocked: nextBlocked,
    );
  }

  @override
  Future<List<User>> searchUsers(String query) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <User>[];
    final String q = query.trim().toLowerCase().replaceFirst('@', '');
    if (q.isEmpty) return const <User>[];
    return MockUsersData.otherUsers
        .where((User u) => u.username.toLowerCase().contains(q))
        .toList();
  }
}
