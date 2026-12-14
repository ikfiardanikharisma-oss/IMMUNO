import '../models/models.dart';
import 'comment_repository.dart';
import 'mock_post_repository.dart';

class MockCommentRepository implements CommentRepository {
  MockCommentRepository({MockPostRepository? postRepository})
      : _postRepository = postRepository ?? MockPostRepository();

  final MockPostRepository _postRepository;

  @override
  Future<CommentPage> getCommentsPage(String postId, {String? cursor}) async {
    final List<Comment> items = await _postRepository.getComments(postId);
    return CommentPage(items: items, hasMore: false);
  }

  @override
  Future<List<Comment>> getComments(String postId) =>
      _postRepository.getComments(postId);

  @override
  Future<Comment> addComment({
    required String postId,
    required User author,
    required CommentKind kind,
    required String content,
  }) =>
      _postRepository.addComment(
        postId: postId,
        author: author,
        kind: kind,
        content: content,
      );

  @override
  Future<void> deleteComment({
    required String commentId,
    required String viewerId,
  }) =>
      _postRepository.deleteComment(
        commentId: commentId,
        viewerId: viewerId,
      );

  @override
  Future<Comment> toggleCommentLike(String commentId) =>
      _postRepository.toggleCommentLike(commentId);
}
