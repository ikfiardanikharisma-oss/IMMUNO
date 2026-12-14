enum CommentKind {
  dukungan,
  saran,
}

/// Model komentar postingan sesuai Bagian 6 Master Context.
class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorUsername,
    required this.kind,
    required this.content,
    required this.createdAt,
    this.likeCount = 0,
    this.isLiked = false,
    this.isAnonymous = false,
    this.isOwnComment = false,
    this.authorAvatarUrl,
  });

  final String id;
  final String postId;
  final String authorId;
  final String authorUsername;
  final CommentKind kind;
  final String content;
  final DateTime createdAt;
  final int likeCount;
  final bool isLiked;
  final bool isAnonymous;
  final bool isOwnComment;
  final String? authorAvatarUrl;

  Comment copyWith({
    String? id,
    String? postId,
    String? authorId,
    String? authorUsername,
    CommentKind? kind,
    String? content,
    DateTime? createdAt,
    int? likeCount,
    bool? isLiked,
    bool? isAnonymous,
    bool? isOwnComment,
    String? authorAvatarUrl,
  }) {
    return Comment(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      authorId: authorId ?? this.authorId,
      authorUsername: authorUsername ?? this.authorUsername,
      kind: kind ?? this.kind,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      isOwnComment: isOwnComment ?? this.isOwnComment,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
    );
  }
}
