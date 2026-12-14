import '../../core/constants/app_constants.dart';
import '../models/models.dart';

class FeedPage {
  const FeedPage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<Post> items;
  final bool hasMore;
  final String? nextCursor;
}

abstract class PostRepository {
  Future<FeedPage> getFeedPage({
    required String viewerId,
    required String scope,
    String? roomId,
    required List<String> joinedRoomIds,
    required List<String> friendIds,
    int offset = 0,
    String? cursor,
    int limit = AppConstants.feedPageSize,
  });

  Future<List<Post>> getFeed({
    required String viewerId,
    required String scope,
    String? roomId,
    required List<String> joinedRoomIds,
    required List<String> friendIds,
  });

  Future<Post?> getPostById(
    String postId, {
    required String viewerId,
    required List<String> friendIds,
  });

  Future<FeedPage> getSavedPostsPage({
    required String viewerId,
    required List<String> friendIds,
    String? cursor,
  });

  Future<List<Post>> getSavedPosts({
    required String viewerId,
    required List<String> friendIds,
  });

  Future<Post> createPost({
    required User author,
    required Room room,
    required PostKind kind,
    required String content,
    required bool isAnonymous,
  });

  Future<void> deletePost({
    required String postId,
    required String viewerId,
  });

  Future<Post> toggleHug(
    String postId, {
    required String viewerId,
    bool? isCurrentlyActive,
    Post? basePost,
  });
  Future<Post> toggleSpirit(
    String postId, {
    required String viewerId,
    bool? isCurrentlyActive,
    Post? basePost,
  });
  Future<Post> toggleBookmark(
    String postId, {
    required String viewerId,
    bool? isCurrentlyActive,
    Post? basePost,
  });
  Future<List<Comment>> getComments(String postId);
  Future<Comment> addComment({
    required String postId,
    required User author,
    required CommentKind kind,
    required String content,
  });
  Future<void> deleteComment({
    required String commentId,
    required String viewerId,
  });
  Future<Comment> toggleCommentLike(String commentId);
  Future<FeedPage> searchPostsPage(
    String query, {
    required String viewerId,
    required List<String> friendIds,
    String? cursor,
  });

  Future<FeedPage> getUserPostsPage(String userId, {String? cursor});

  Future<List<Post>> searchPosts(
    String query, {
    required String viewerId,
    required List<String> friendIds,
  });
  Future<List<String>> getPopularTopics();
}
