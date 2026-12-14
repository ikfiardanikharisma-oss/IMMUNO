import '../models/models.dart';

class CommentPage {
  const CommentPage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<Comment> items;
  final bool hasMore;
  final String? nextCursor;
}

abstract class CommentRepository {
  Future<CommentPage> getCommentsPage(String postId, {String? cursor});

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
}
