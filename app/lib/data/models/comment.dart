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
    );
  }
}
