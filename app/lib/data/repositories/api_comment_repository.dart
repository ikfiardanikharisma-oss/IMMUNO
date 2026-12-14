import '../../core/network/api_client.dart';
import '../../core/utils/app_exception.dart';
import '../models/models.dart';
import 'comment_repository.dart';

/// Implementasi CommentRepository yang terhubung ke REST API Immuno.
class ApiCommentRepository implements CommentRepository {
  ApiCommentRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<CommentPage> getCommentsPage(String postId, {String? cursor}) async {
    final Map<String, dynamic> query = <String, dynamic>{
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };

    final Map<String, dynamic> body = await _apiClient.get(
      '/posts/$postId/comments',
      queryParameters: query.isEmpty ? null : query,
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> rawComments =
        data['comments'] as List<dynamic>? ?? const <dynamic>[];
    final String? nextCursor = data['nextCursor'] as String?;

    final List<Comment> items = rawComments
        .whereType<Map<String, dynamic>>()
        .map(_mapComment)
        .toList(growable: false);

    return CommentPage(
      items: items,
      hasMore: nextCursor != null && nextCursor.isNotEmpty,
      nextCursor: nextCursor,
    );
  }

  @override
  Future<List<Comment>> getComments(String postId) async {
    final CommentPage page = await getCommentsPage(postId);
    return page.items;
  }

  @override
  Future<Comment> addComment({
    required String postId,
    required User author,
    required CommentKind kind,
    required String content,
  }) async {
    final Map<String, dynamic> body = await _apiClient.post(
      '/posts/$postId/comments',
      data: <String, dynamic>{
        'kind': kind == CommentKind.saran ? 'SARAN' : 'DUKUNGAN',
        'content': content.trim(),
      },
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    return _mapComment(_asMap(data['comment']));
  }

  @override
  Future<void> deleteComment({
    required String commentId,
    required String viewerId,
  }) async {
    await _apiClient.delete('/comments/$commentId');
  }

  @override
  Future<Comment> toggleCommentLike(String commentId) {
    throw const AppException('Suka komentar segera hadir.');
  }

  Comment _mapComment(Map<String, dynamic> json) {
    final Map<String, dynamic>? authorJson =
        json['author'] as Map<String, dynamic>?;
    final bool isAnonymous =
        (json['isAnonymous'] as bool? ?? false) || authorJson == null;

    return Comment(
      id: json['id'] as String? ?? '',
      postId: json['postId'] as String? ?? '',
      authorId: isAnonymous ? '' : (authorJson['id'] as String? ?? ''),
      authorUsername: isAnonymous
          ? 'Anonim'
          : (authorJson['username'] as String? ?? 'pengguna'),
      authorAvatarUrl:
          isAnonymous ? null : (authorJson['avatarUrl'] as String?),
      kind: (json['kind'] as String?) == 'SARAN'
          ? CommentKind.saran
          : CommentKind.dukungan,
      content: json['content'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ??
              DateTime.now(),
      isAnonymous: isAnonymous,
      isOwnComment: json['isOwnComment'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    return const <String, dynamic>{};
  }
}
