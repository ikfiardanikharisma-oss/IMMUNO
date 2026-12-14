import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../models/models.dart';
import 'friend_repository.dart';

/// Implementasi FriendRepository yang terhubung ke REST API Immuno.
class ApiFriendRepository implements FriendRepository {
  ApiFriendRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;
  final Map<String, String> _friendshipIdsByUserId = <String, String>{};

  @override
  Future<List<Friend>> getAllRelations() async {
    final Map<String, dynamic> body = await _apiClient.get('/friends');
    final Map<String, dynamic> data = _asMap(body['data']);

    final List<Friend> results = <Friend>[
      ..._mapRelationList(
        data['friends'],
        FriendshipStatus.friends,
      ),
      ..._mapRelationList(
        data['incomingRequests'],
        FriendshipStatus.pendingIn,
      ),
      ..._mapRelationList(
        data['outgoingRequests'],
        FriendshipStatus.pendingOut,
      ),
    ];
    return results;
  }

  @override
  Future<Friend?> getRelationByUserId(String userId) async {
    try {
      final Map<String, dynamic> body = await _apiClient.get('/users/$userId');
      final Map<String, dynamic> data = _asMap(body['data']);
      final Map<String, dynamic> userJson = _asMap(data['user']);
      final String? friendshipId = userJson['friendshipId'] as String?;
      if (friendshipId != null && friendshipId.isNotEmpty) {
        _friendshipIdsByUserId[userId] = friendshipId;
      }
      return Friend(
        user: _mapUser(userJson),
        status: _mapStatus(userJson['friendshipStatus'] as String?),
      );
    } on ApiException catch (err) {
      if (err.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<Friend> sendRequest(String userId) async {
    final Map<String, dynamic> body = await _apiClient.post(
      '/friends/requests',
      data: <String, dynamic>{'userId': userId},
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final Map<String, dynamic> f = _asMap(data['friendship']);
    final String? friendshipId = f['id'] as String?;
    if (friendshipId != null && friendshipId.isNotEmpty) {
      _friendshipIdsByUserId[userId] = friendshipId;
    }
    return Friend(
      user: User(id: userId, email: '', username: ''),
      status: FriendshipStatus.pendingOut,
    );
  }

  @override
  Future<Friend> cancelRequest(String userId) async {
    await _apiClient.delete('/friends/$userId');
    _friendshipIdsByUserId.remove(userId);
    return Friend(
      user: User(id: userId, email: '', username: ''),
      status: FriendshipStatus.none,
    );
  }

  @override
  Future<Friend> acceptRequest(String userId) async {
    final String friendshipId = await _resolveFriendshipId(userId);
    await _apiClient.post('/friends/requests/$friendshipId/accept');
    return Friend(
      user: User(id: userId, email: '', username: ''),
      status: FriendshipStatus.friends,
    );
  }

  @override
  Future<Friend> rejectRequest(String userId) async {
    final String friendshipId = await _resolveFriendshipId(userId);
    await _apiClient.post('/friends/requests/$friendshipId/reject');
    _friendshipIdsByUserId.remove(userId);
    return Friend(
      user: User(id: userId, email: '', username: ''),
      status: FriendshipStatus.none,
    );
  }

  @override
  Future<Friend> removeFriend(String userId) async {
    await _apiClient.delete('/friends/$userId');
    _friendshipIdsByUserId.remove(userId);
    return Friend(
      user: User(id: userId, email: '', username: ''),
      status: FriendshipStatus.none,
    );
  }

  @override
  Future<Friend> toggleBlock(String userId) async {
    final Friend? existing = await getRelationByUserId(userId);
    if (existing == null || existing.isBlocked) {
      await _apiClient.delete('/users/$userId/block');
      return Friend(
        user: existing?.user ?? User(id: userId, email: '', username: ''),
        status: FriendshipStatus.none,
        isBlocked: false,
      );
    }
    await _apiClient.post('/users/$userId/block');
    _friendshipIdsByUserId.remove(userId);
    return Friend(
      user: existing.user,
      status: FriendshipStatus.none,
      isBlocked: true,
    );
  }

  @override
  Future<List<User>> searchUsers(String query) async {
    final String q = query.trim();
    if (q.length < 2) return const <User>[];
    final Map<String, dynamic> body = await _apiClient.get(
      '/users/search',
      queryParameters: <String, dynamic>{'q': q},
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> rawUsers =
        data['users'] as List<dynamic>? ?? const <dynamic>[];
    return rawUsers
        .whereType<Map<String, dynamic>>()
        .map(_mapUser)
        .toList(growable: false);
  }

  Future<String> _resolveFriendshipId(String userId) async {
    final String? cached = _friendshipIdsByUserId[userId];
    if (cached != null && cached.isNotEmpty) return cached;
    await getAllRelations();
    final String? afterList = _friendshipIdsByUserId[userId];
    if (afterList != null && afterList.isNotEmpty) return afterList;
    await getRelationByUserId(userId);
    final String? afterProfile = _friendshipIdsByUserId[userId];
    if (afterProfile != null && afterProfile.isNotEmpty) return afterProfile;
    throw const ApiException(
      'Permintaan pertemanan tidak ditemukan.',
      statusCode: 404,
    );
  }

  List<Friend> _mapRelationList(dynamic raw, FriendshipStatus status) {
    final List<dynamic> list = raw as List<dynamic>? ?? const <dynamic>[];
    return list.whereType<Map<String, dynamic>>().map((Map<String, dynamic> item) {
      final Map<String, dynamic> userJson = _asMap(item['user']);
      final User user = _mapUser(userJson);
      final String? friendshipId = item['friendshipId'] as String?;
      if (friendshipId != null && friendshipId.isNotEmpty) {
        _friendshipIdsByUserId[user.id] = friendshipId;
      }
      return Friend(user: user, status: status);
    }).toList(growable: false);
  }

  User _mapUser(Map<String, dynamic> json) {
    final List<dynamic> rawConditions =
        json['conditions'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawRooms =
        json['rooms'] as List<dynamic>? ?? const <dynamic>[];
    return User(
      id: (json['id'] ?? '').toString(),
      email: '',
      username: (json['username'] ?? 'pengguna').toString(),
      bio: (json['bio'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      avatarUrl: json['avatarUrl'] as String?,
      conditions: rawConditions.map((dynamic c) => c.toString()).toList(),
      showCondition: json['showCondition'] as bool? ?? false,
      showCity: json['showCity'] as bool? ?? false,
      isPrivate: json['isPrivate'] as bool? ?? false,
      postCount: (json['postCount'] as num?)?.toInt() ?? 0,
      friendCount: (json['friendCount'] as num?)?.toInt() ?? 0,
      joinedRoomIds: rawRooms.map((dynamic r) => r.toString()).toList(),
    );
  }

  FriendshipStatus _mapStatus(String? raw) {
    return switch ((raw ?? '').toUpperCase()) {
      'FRIENDS' => FriendshipStatus.friends,
      'PENDING_OUT' => FriendshipStatus.pendingOut,
      'PENDING_IN' => FriendshipStatus.pendingIn,
      _ => FriendshipStatus.none,
    };
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    return const <String, dynamic>{};
  }
}
