import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/app_exception.dart';
import '../models/models.dart';
import 'post_repository.dart';

/// Implementasi PostRepository yang terhubung ke REST API Immuno (/posts).
class ApiPostRepository implements PostRepository {
  ApiPostRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<FeedPage> getFeedPage({
    required String viewerId,
    required String scope,
    String? roomId,
    required List<String> joinedRoomIds,
    required List<String> friendIds,
    int offset = 0,
    String? cursor,
    int limit = AppConstants.feedPageSize,
  }) async {
    final Map<String, dynamic> query = <String, dynamic>{
      'feed': scope == 'rooms' ? 'rooms' : 'for-you',
      if (roomId != null && roomId.isNotEmpty) 'roomId': roomId,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };

    final Map<String, dynamic> body = await _apiClient.get(
      '/posts',
      queryParameters: query,
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> rawPosts =
        data['posts'] as List<dynamic>? ?? const <dynamic>[];
    final String? nextCursor = data['nextCursor'] as String?;

    final List<Post> items = rawPosts
        .whereType<Map<String, dynamic>>()
        .map(_mapPost)
        .toList(growable: false);

    return FeedPage(
      items: items,
      hasMore: nextCursor != null && nextCursor.isNotEmpty,
      nextCursor: nextCursor,
    );
  }

  @override
  Future<List<Post>> getFeed({
    required String viewerId,
    required String scope,
    String? roomId,
    required List<String> joinedRoomIds,
    required List<String> friendIds,
  }) async {
    final FeedPage page = await getFeedPage(
      viewerId: viewerId,
      scope: scope,
      roomId: roomId,
      joinedRoomIds: joinedRoomIds,
      friendIds: friendIds,
    );
    return page.items;
  }

  @override
  Future<Post?> getPostById(
    String postId, {
    required String viewerId,
    required List<String> friendIds,
  }) async {
    try {
      final Map<String, dynamic> body = await _apiClient.get('/posts/$postId');
      final Map<String, dynamic> data = _asMap(body['data']);
      return _mapPost(_asMap(data['post']));
    } on ApiException catch (err) {
      if (err.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<Post> createPost({
    required User author,
    required Room room,
    required PostKind kind,
    required String content,
    required bool isAnonymous,
  }) async {
    final Map<String, dynamic> body = await _apiClient.post(
      '/posts',
      data: <String, dynamic>{
        'roomId': room.id,
        'kind': kind == PostKind.didengar ? 'DIDENGAR' : 'SARAN',
        'content': content.trim(),
        'isAnonymous': isAnonymous,
      },
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    return _mapPost(_asMap(data['post']));
  }

  @override
  Future<Post> toggleHug(
    String postId, {
    required String viewerId,
    bool? isCurrentlyActive,
    Post? basePost,
  }) {
    return _toggleReaction(
      postId,
      type: 'PELUK',
      isCurrentlyActive: isCurrentlyActive ?? basePost?.hasHugged ?? false,
      basePost: basePost,
    );
  }

  @override
  Future<Post> toggleSpirit(
    String postId, {
    required String viewerId,
    bool? isCurrentlyActive,
    Post? basePost,
  }) {
    return _toggleReaction(
      postId,
      type: 'SEMANGAT',
      isCurrentlyActive: isCurrentlyActive ?? basePost?.hasSpirited ?? false,
      basePost: basePost,
    );
  }

  Future<Post> _toggleReaction(
    String postId, {
    required String type,
    required bool isCurrentlyActive,
    Post? basePost,
  }) async {
    final Map<String, dynamic> body = isCurrentlyActive
        ? await _apiClient.delete(
            '/posts/$postId/reaction',
            data: <String, dynamic>{'type': type},
          )
        : await _apiClient.put(
            '/posts/$postId/reaction',
            data: <String, dynamic>{'type': type},
          );

    final Map<String, dynamic> data = _asMap(body['data']);
    final Map<String, dynamic> counts =
        data['reactionCounts'] as Map<String, dynamic>? ??
            const <String, dynamic>{};
    final List<dynamic> myReactions =
        data['myReactions'] as List<dynamic>? ?? const <dynamic>[];

    if (basePost != null) {
      return basePost.copyWith(
        hugCount: (counts['PELUK'] as num?)?.toInt() ?? basePost.hugCount,
        spiritCount:
            (counts['SEMANGAT'] as num?)?.toInt() ?? basePost.spiritCount,
        hasHugged: myReactions.contains('PELUK'),
        hasSpirited: myReactions.contains('SEMANGAT'),
      );
    }

    final Post? fresh = await getPostById(
      postId,
      viewerId: '',
      friendIds: const <String>[],
    );
    if (fresh == null) {
      throw const ApiException('Postingan tidak ditemukan.', statusCode: 404);
    }
    return fresh;
  }

  @override
  Future<List<Comment>> getComments(String postId) async {
    // Endpoint komentar akan disambungkan pada tahap berikutnya.
    return const <Comment>[];
  }

  @override
  Future<FeedPage> getSavedPostsPage({
    required String viewerId,
    required List<String> friendIds,
    String? cursor,
  }) async {
    final Map<String, dynamic> body = await _apiClient.get(
      '/bookmarks',
      queryParameters: <String, dynamic>{
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> rawPosts =
        data['posts'] as List<dynamic>? ?? const <dynamic>[];
    final String? nextCursor = data['nextCursor'] as String?;

    return FeedPage(
      items: rawPosts
          .whereType<Map<String, dynamic>>()
          .map(_mapPost)
          .toList(growable: false),
      hasMore: nextCursor != null && nextCursor.isNotEmpty,
      nextCursor: nextCursor,
    );
  }

  @override
  Future<List<Post>> getSavedPosts({
    required String viewerId,
    required List<String> friendIds,
  }) async {
    final FeedPage page = await getSavedPostsPage(
      viewerId: viewerId,
      friendIds: friendIds,
    );
    return page.items;
  }

  @override
  Future<void> deletePost({
    required String postId,
    required String viewerId,
  }) {
    throw const AppException('Hapus postingan API belum dihubungkan.');
  }

  @override
  Future<Post> toggleBookmark(
    String postId, {
    required String viewerId,
    bool? isCurrentlyActive,
    Post? basePost,
  }) async {
    final bool currentlyActive =
        isCurrentlyActive ?? basePost?.isBookmarked ?? false;
    final Map<String, dynamic> body = currentlyActive
        ? await _apiClient.delete('/posts/$postId/bookmark')
        : await _apiClient.put('/posts/$postId/bookmark');
    final Map<String, dynamic> data = _asMap(body['data']);
    final bool nextActive = data['isBookmarked'] as bool? ?? !currentlyActive;

    if (basePost != null) {
      return basePost.copyWith(isBookmarked: nextActive);
    }

    final Post? fresh = await getPostById(
      postId,
      viewerId: viewerId,
      friendIds: const <String>[],
    );
    if (fresh == null) {
      throw const ApiException('Postingan tidak ditemukan.', statusCode: 404);
    }
    return fresh;
  }

  @override
  Future<Comment> addComment({
    required String postId,
    required User author,
    required CommentKind kind,
    required String content,
  }) {
    throw const AppException('Komentar API belum dihubungkan.');
  }

  @override
  Future<void> deleteComment({
    required String commentId,
    required String viewerId,
  }) {
    throw const AppException('Hapus komentar API belum dihubungkan.');
  }

  @override
  Future<Comment> toggleCommentLike(String commentId) {
    throw const AppException('Suka komentar API belum dihubungkan.');
  }

  @override
  Future<FeedPage> getUserPostsPage(String userId, {String? cursor}) async {
    final Map<String, dynamic> body = await _apiClient.get(
      '/users/$userId/posts',
      queryParameters: <String, dynamic>{
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> rawPosts =
        data['posts'] as List<dynamic>? ?? const <dynamic>[];
    final String? nextCursor = data['nextCursor'] as String?;

    return FeedPage(
      items: rawPosts
          .whereType<Map<String, dynamic>>()
          .map(_mapPost)
          .toList(growable: false),
      hasMore: nextCursor != null && nextCursor.isNotEmpty,
      nextCursor: nextCursor,
    );
  }

  @override
  Future<FeedPage> searchPostsPage(
    String query, {
    required String viewerId,
    required List<String> friendIds,
    String? cursor,
  }) async {
    final String q = query.trim();
    if (q.length < 2) {
      return const FeedPage(items: <Post>[], hasMore: false);
    }
    final Map<String, dynamic> body = await _apiClient.get(
      '/search',
      queryParameters: <String, dynamic>{
        'q': q,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> rawPosts =
        data['posts'] as List<dynamic>? ?? const <dynamic>[];
    final String? nextCursor = data['nextCursor'] as String?;

    return FeedPage(
      items: rawPosts
          .whereType<Map<String, dynamic>>()
          .map(_mapPost)
          .toList(growable: false),
      hasMore: nextCursor != null && nextCursor.isNotEmpty,
      nextCursor: nextCursor,
    );
  }

  @override
  Future<List<Post>> searchPosts(
    String query, {
    required String viewerId,
    required List<String> friendIds,
  }) async {
    final FeedPage page = await searchPostsPage(
      query,
      viewerId: viewerId,
      friendIds: friendIds,
    );
    return page.items;
  }

  @override
  Future<List<String>> getPopularTopics() async => const <String>[];

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    throw const ApiException('Format data postingan tidak valid.');
  }

  Post _mapPost(Map<String, dynamic> json) {
    final Map<String, dynamic>? author =
        json['author'] as Map<String, dynamic>?;
    final Map<String, dynamic> room =
        json['room'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final Map<String, dynamic> counts =
        json['reactionCounts'] as Map<String, dynamic>? ??
            const <String, dynamic>{};
    final List<dynamic> myReactions =
        json['myReactions'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawMedia =
        json['media'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawTags =
        json['tags'] as List<dynamic>? ?? const <dynamic>[];

    final bool isAnonymous =
        json['isAnonymous'] as bool? ?? (author == null);

    return Post(
      id: (json['id'] ?? '').toString(),
      authorId: author == null ? '' : (author['id'] ?? '').toString(),
      authorUsername: author == null
          ? 'Anonim'
          : (author['username'] ?? 'pengguna').toString(),
      authorAvatarUrl: author == null ? null : author['avatarUrl'] as String?,
      roomId: (json['roomId'] ?? room['id'] ?? '').toString(),
      roomName: (room['name'] ?? '').toString(),
      kind: (json['kind'] ?? '').toString().toUpperCase() == 'SARAN'
          ? PostKind.saran
          : PostKind.didengar,
      content: (json['content'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      isAnonymous: isAnonymous,
      isOwnPost: json['isOwnPost'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
      media: rawMedia
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> m) => PostMedia(
              id: (m['id'] ?? '').toString(),
              type: (m['type'] ?? '').toString().toUpperCase() == 'VIDEO'
                  ? PostMediaType.video
                  : PostMediaType.image,
              label: (m['type'] ?? '').toString().toUpperCase() == 'VIDEO'
                  ? 'Video'
                  : 'Foto',
              url: m['url'] as String?,
              durationSec: (m['durationSec'] as num?)?.toInt(),
            ),
          )
          .toList(growable: false),
      tags: rawTags.map((dynamic e) => e.toString()).toList(growable: false),
      hugCount: (counts['PELUK'] as num?)?.toInt() ?? 0,
      hasHugged: myReactions.contains('PELUK'),
      spiritCount: (counts['SEMANGAT'] as num?)?.toInt() ?? 0,
      hasSpirited: myReactions.contains('SEMANGAT'),
      isBookmarked: json['isBookmarked'] as bool? ?? false,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
    );
  }
}
