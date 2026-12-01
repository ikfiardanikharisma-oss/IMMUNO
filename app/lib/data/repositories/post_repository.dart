import '../mock/mock_data.dart';
import '../models/models.dart';

abstract class PostRepository {
  Future<List<Post>> getFeed({
    required String scope,
    String? roomId,
    required List<String> joinedRoomIds,
    required List<String> friendIds,
  });
  Future<Post?> getPostById(String postId);
  Future<List<Post>> getSavedPosts();
  Future<Post> createPost({
    required User author,
    required Room room,
    required PostKind kind,
    required String content,
    required bool isAnonymous,
  });
  Future<Post> toggleHug(String postId);
  Future<Post> toggleSpirit(String postId);
  Future<Post> toggleBookmark(String postId);
  Future<List<Comment>> getComments(String postId);
  Future<Comment> addComment({
    required String postId,
    required User author,
    required CommentKind kind,
    required String content,
  });
  Future<Comment> toggleCommentLike(String commentId);
  Future<List<Post>> searchPosts(String query);
  Future<List<String>> getPopularTopics();
}

class MockPostRepository implements PostRepository {
  final List<Post> _posts = List<Post>.from(MockPostsData.posts);
  final List<Comment> _comments = List<Comment>.from(MockPostsData.comments);

  @override
  Future<List<Post>> getFeed({
    required String scope,
    String? roomId,
    required List<String> joinedRoomIds,
    required List<String> friendIds,
  }) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Post>[];

    Iterable<Post> filtered = _posts;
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
    return sorted;
  }

  @override
  Future<Post?> getPostById(String postId) async {
    await simulateMockNetwork();
    for (final Post p in _posts) {
      if (p.id == postId) return p;
    }
    return null;
  }

  @override
  Future<List<Post>> getSavedPosts() async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Post>[];
    return _posts.where((Post p) => p.isBookmarked).toList();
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
    return created;
  }

  @override
  Future<Post> toggleHug(String postId) async {
    final int idx = _posts.indexWhere((Post p) => p.id == postId);
    if (idx < 0) throw Exception('Postingan tidak ditemukan.');
    final Post current = _posts[idx];
    final bool next = !current.hasHugged;
    final Post updated = current.copyWith(
      hasHugged: next,
      hugCount: next ? current.hugCount + 1 : (current.hugCount - 1).clamp(0, 9999),
    );
    _posts[idx] = updated;
    return updated;
  }

  @override
  Future<Post> toggleSpirit(String postId) async {
    final int idx = _posts.indexWhere((Post p) => p.id == postId);
    if (idx < 0) throw Exception('Postingan tidak ditemukan.');
    final Post current = _posts[idx];
    final bool next = !current.hasSpirited;
    final Post updated = current.copyWith(
      hasSpirited: next,
      spiritCount: next
          ? current.spiritCount + 1
          : (current.spiritCount - 1).clamp(0, 9999),
    );
    _posts[idx] = updated;
    return updated;
  }

  @override
  Future<Post> toggleBookmark(String postId) async {
    final int idx = _posts.indexWhere((Post p) => p.id == postId);
    if (idx < 0) throw Exception('Postingan tidak ditemukan.');
    final Post current = _posts[idx];
    final Post updated = current.copyWith(isBookmarked: !current.isBookmarked);
    _posts[idx] = updated;
    return updated;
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

    final int postIdx = _posts.indexWhere((Post p) => p.id == postId);
    if (postIdx >= 0) {
      _posts[postIdx] = _posts[postIdx].copyWith(
        commentCount: _posts[postIdx].commentCount + 1,
      );
    }
    return created;
  }

  @override
  Future<Comment> toggleCommentLike(String commentId) async {
    final int idx = _comments.indexWhere((Comment c) => c.id == commentId);
    if (idx < 0) throw Exception('Komentar tidak ditemukan.');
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
  Future<List<Post>> searchPosts(String query) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Post>[];
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return const <Post>[];
    return _posts
        .where(
          (Post p) =>
              p.content.toLowerCase().contains(q) ||
              p.tags.any((String t) => t.toLowerCase().contains(q)),
        )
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
    return entries.take(5).map((MapEntry<String, int> e) => e.key).toList();
  }
}
