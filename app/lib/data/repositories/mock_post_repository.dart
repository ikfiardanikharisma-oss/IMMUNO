import '../../core/constants/app_constants.dart';
import '../../core/utils/app_exception.dart';
import '../mock/mock_data.dart';
import '../models/models.dart';
import 'post_repository.dart';

class MockPostRepository implements PostRepository {
  final List<Post> _posts = <Post>[
    ...MockPostsData.posts,
    ...MockPostsExtra.posts,
  ];
  final List<Comment> _comments = List<Comment>.from(MockPostsData.comments);

  bool _isAuthorPrivate(String authorId) {
    if (authorId == MockUsersData.demoUser.id) {
      return MockUsersData.demoUser.isPrivate;
    }
    for (final User u in MockUsersData.otherUsers) {
      if (u.id == authorId) return u.isPrivate;
    }
    return false;
  }

  bool _isVisibleToViewer(Post post, String viewerId, List<String> friendIds) {
    if (post.authorId == viewerId) return true;
    if (_isAuthorPrivate(post.authorId) && !friendIds.contains(post.authorId)) {
      return false;
    }
    return true;
  }

  /// D-01: model tampilan postingan anonim tidak memuat identitas penulis.
  Post _sanitizeForViewer(Post raw, String viewerId) {
    final bool isOwn = raw.authorId == viewerId;
    if (!raw.isAnonymous) {
      return raw.copyWith(isOwnPost: isOwn);
    }
    return Post(
      id: raw.id,
      authorId: '',
      authorUsername: 'Anonim',
      authorAvatarUrl: null,
      roomId: raw.roomId,
      roomName: raw.roomName,
      kind: raw.kind,
      content: raw.content,
      createdAt: raw.createdAt,
      isAnonymous: true,
      isOwnPost: isOwn,
      isPinned: raw.isPinned,
      media: raw.media,
      tags: raw.tags,
      hugCount: raw.hugCount,
      hasHugged: raw.hasHugged,
      spiritCount: raw.spiritCount,
      hasSpirited: raw.hasSpirited,
      commentCount: raw.commentCount,
      isBookmarked: raw.isBookmarked,
    );
  }

  List<Post> _filteredFeed({
    required String viewerId,
    required String scope,
    String? roomId,
    required List<String> joinedRoomIds,
    required List<String> friendIds,
  }) {
    Iterable<Post> filtered = _posts.where(
      (Post p) => _isVisibleToViewer(p, viewerId, friendIds),
    );
    if (roomId != null && roomId.isNotEmpty) {
      filtered = filtered.where((Post p) => p.roomId == roomId);
    } else if (scope == 'rooms') {
      filtered = filtered.where((Post p) => joinedRoomIds.contains(p.roomId));
    } else {
      filtered = filtered.where(
        (Post p) =>
            joinedRoomIds.contains(p.roomId) ||
            friendIds.contains(p.authorId),
      );
    }
    final List<Post> sorted = filtered.toList()
      ..sort((Post a, Post b) => b.createdAt.compareTo(a.createdAt));
    return sorted
        .map((Post p) => _sanitizeForViewer(p, viewerId))
        .toList(growable: false);
  }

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
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) {
      return const FeedPage(items: <Post>[], hasMore: false);
    }
    final List<Post> all = _filteredFeed(
      viewerId: viewerId,
      scope: scope,
      roomId: roomId,
      joinedRoomIds: joinedRoomIds,
      friendIds: friendIds,
    );
    if (offset >= all.length) {
      return const FeedPage(items: <Post>[], hasMore: false);
    }
    final int end = (offset + limit).clamp(0, all.length);
    return FeedPage(items: all.sublist(offset, end), hasMore: end < all.length);
  }

  @override
  Future<List<Post>> getFeed({
    required String viewerId,
    required String scope,
    String? roomId,
    required List<String> joinedRoomIds,
    required List<String> friendIds,
  }) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Post>[];
    return _filteredFeed(
      viewerId: viewerId,
      scope: scope,
      roomId: roomId,
      joinedRoomIds: joinedRoomIds,
      friendIds: friendIds,
    );
  }

  @override
  Future<Post?> getPostById(
    String postId, {
    required String viewerId,
    required List<String> friendIds,
  }) async {
    await simulateMockNetwork();
    for (final Post p in _posts) {
      if (p.id == postId) {
        if (!_isVisibleToViewer(p, viewerId, friendIds)) return null;
        return _sanitizeForViewer(p, viewerId);
      }
    }
    return null;
  }

  @override
  Future<FeedPage> getSavedPostsPage({
    required String viewerId,
    required List<String> friendIds,
    String? cursor,
  }) async {
    final List<Post> items = await getSavedPosts(
      viewerId: viewerId,
      friendIds: friendIds,
    );
    return FeedPage(items: items, hasMore: false);
  }

  @override
  Future<List<Post>> getSavedPosts({
    required String viewerId,
    required List<String> friendIds,
  }) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Post>[];
    return _posts
        .where(
          (Post p) =>
              p.isBookmarked && _isVisibleToViewer(p, viewerId, friendIds),
        )
        .map((Post p) => _sanitizeForViewer(p, viewerId))
        .toList();
  }

  @override
  Future<Post> createPost({
    required User author,
    required Room room,
    required PostKind kind,
    required String content,
    required bool isAnonymous,
  }) async {
    await simulateMockNetwork();
    final List<String> hashtags = RegExp(r'#[a-zA-Z0-9_]+')
        .allMatches(content)
        .map((Match m) => m.group(0)!.toLowerCase())
        .toSet()
        .toList();

    final Post created = Post(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      authorId: author.id,
      authorUsername: author.username,
      roomId: room.id,
      roomName: room.name,
      kind: kind,
      content: content.trim(),
      createdAt: DateTime.now(),
      isAnonymous: isAnonymous,
      tags: hashtags,
    );
    _posts.insert(0, created);
    return _sanitizeForViewer(created, author.id);
  }

  @override
  Future<void> deletePost({
    required String postId,
    required String viewerId,
  }) async {
    await simulateMockNetwork();
    final int idx = _posts.indexWhere((Post p) => p.id == postId);
    if (idx < 0) throw const AppException('Postingan tidak ditemukan.');
    if (_posts[idx].authorId != viewerId) {
      throw const AppException('Kamu hanya bisa menghapus postinganmu sendiri.');
    }
    _posts.removeAt(idx);
    _comments.removeWhere((Comment c) => c.postId == postId);
  }

  @override
  Future<Post> toggleHug(
    String postId, {
    required String viewerId,
    bool? isCurrentlyActive,
    Post? basePost,
  }) async {
    final int idx = _posts.indexWhere((Post p) => p.id == postId);
    if (idx < 0) throw const AppException('Postingan tidak ditemukan.');
    final Post current = _posts[idx];
    final bool next = !current.hasHugged;
    final Post updated = current.copyWith(
      hasHugged: next,
      hugCount: next ? current.hugCount + 1 : (current.hugCount - 1).clamp(0, 9999),
    );
    _posts[idx] = updated;
    return _sanitizeForViewer(updated, viewerId);
  }

  @override
  Future<Post> toggleSpirit(
    String postId, {
    required String viewerId,
    bool? isCurrentlyActive,
    Post? basePost,
  }) async {
    final int idx = _posts.indexWhere((Post p) => p.id == postId);
    if (idx < 0) throw const AppException('Postingan tidak ditemukan.');
    final Post current = _posts[idx];
    final bool next = !current.hasSpirited;
    final Post updated = current.copyWith(
      hasSpirited: next,
      spiritCount: next
          ? current.spiritCount + 1
          : (current.spiritCount - 1).clamp(0, 9999),
    );
    _posts[idx] = updated;
    return _sanitizeForViewer(updated, viewerId);
  }

  @override
  Future<Post> toggleBookmark(
    String postId, {
    required String viewerId,
    bool? isCurrentlyActive,
    Post? basePost,
  }) async {
    final int idx = _posts.indexWhere((Post p) => p.id == postId);
    if (idx < 0) throw const AppException('Postingan tidak ditemukan.');
    final Post current = _posts[idx];
    final Post updated = current.copyWith(isBookmarked: !current.isBookmarked);
    _posts[idx] = updated;
    return _sanitizeForViewer(updated, viewerId);
  }

  @override
  Future<List<Comment>> getComments(String postId) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Comment>[];
    return _comments.where((Comment c) => c.postId == postId).toList();
  }

  @override
  Future<Comment> addComment({
    required String postId,
    required User author,
    required CommentKind kind,
    required String content,
  }) async {
    await simulateMockNetwork();
    final int postIdx = _posts.indexWhere((Post p) => p.id == postId);
    if (postIdx < 0) throw const AppException('Postingan tidak ditemukan.');
    if (_posts[postIdx].kind == PostKind.didengar && kind == CommentKind.saran) {
      throw const AppException(
        'Komentar saran dinonaktifkan karena postingan ini meminta didengar.',
      );
    }
    final Comment created = Comment(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      postId: postId,
      authorId: author.id,
      authorUsername: author.username,
      kind: kind,
      content: content.trim(),
      createdAt: DateTime.now(),
    );
    _comments.add(created);
    _posts[postIdx] = _posts[postIdx].copyWith(
      commentCount: _posts[postIdx].commentCount + 1,
    );
    return created;
  }

  @override
  Future<void> deleteComment({
    required String commentId,
    required String viewerId,
  }) async {
    await simulateMockNetwork();
    final int idx = _comments.indexWhere((Comment c) => c.id == commentId);
    if (idx < 0) throw const AppException('Komentar tidak ditemukan.');
    final Comment target = _comments[idx];
    if (target.authorId != viewerId) {
      throw const AppException('Kamu hanya bisa menghapus komentarmu sendiri.');
    }
    _comments.removeAt(idx);
    final int postIdx = _posts.indexWhere((Post p) => p.id == target.postId);
    if (postIdx >= 0) {
      _posts[postIdx] = _posts[postIdx].copyWith(
        commentCount: (_posts[postIdx].commentCount - 1).clamp(0, 9999),
      );
    }
  }

  @override
  Future<Comment> toggleCommentLike(String commentId) async {
    final int idx = _comments.indexWhere((Comment c) => c.id == commentId);
    if (idx < 0) throw const AppException('Komentar tidak ditemukan.');
    final Comment current = _comments[idx];
    final bool next = !current.isLiked;
    final Comment updated = current.copyWith(
      isLiked: next,
      likeCount: next ? current.likeCount + 1 : (current.likeCount - 1).clamp(0, 9999),
    );
    _comments[idx] = updated;
    return updated;
  }

  @override
  Future<FeedPage> getUserPostsPage(String userId, {String? cursor}) async {
    await simulateMockNetwork();
    final List<Post> items = _posts
        .where((Post p) => p.authorId == userId && !p.isAnonymous)
        .toList(growable: false);
    return FeedPage(items: items, hasMore: false);
  }

  @override
  Future<FeedPage> searchPostsPage(
    String query, {
    required String viewerId,
    required List<String> friendIds,
    String? cursor,
  }) async {
    final List<Post> items = await searchPosts(
      query,
      viewerId: viewerId,
      friendIds: friendIds,
    );
    return FeedPage(items: items, hasMore: false);
  }

  @override
  Future<List<Post>> searchPosts(
    String query, {
    required String viewerId,
    required List<String> friendIds,
  }) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Post>[];
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return const <Post>[];
    return _posts
        .where(
          (Post p) =>
              _isVisibleToViewer(p, viewerId, friendIds) &&
              (p.content.toLowerCase().contains(q) ||
                  p.tags.any((String t) => t.toLowerCase().contains(q))),
        )
        .map((Post p) => _sanitizeForViewer(p, viewerId))
        .toList();
  }

  @override
  Future<List<String>> getPopularTopics() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final Map<String, int> counts = <String, int>{};
    for (final Post p in _posts) {
      for (final String tag in p.tags) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    final List<MapEntry<String, int>> entries = counts.entries.toList()
      ..sort((MapEntry<String, int> a, MapEntry<String, int> b) =>
          b.value.compareTo(a.value));
    return entries
        .take(AppConstants.popularTopicsCount)
        .map((MapEntry<String, int> e) => e.key)
        .toList();
  }
}
