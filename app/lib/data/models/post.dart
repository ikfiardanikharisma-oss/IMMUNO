enum PostKind {
  didengar,
  saran,
}

enum PostMediaType {
  image,
  video,
}

class PostMedia {
  const PostMedia({
    required this.id,
    required this.type,
    required this.label,
    this.url,
    this.durationSec,
  });

  final String id;
  final PostMediaType type;
  final String label;
  final String? url;
  final int? durationSec;

  String? get formattedDuration {
    if (durationSec == null) return null;
    final int minutes = durationSec! ~/ 60;
    final int seconds = durationSec! % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

/// Model postingan komunitas sesuai Bagian 6 Master Context.
class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorUsername,
    this.authorAvatarUrl,
    required this.roomId,
    required this.roomName,
    required this.kind,
    required this.content,
    required this.createdAt,
    this.isAnonymous = false,
    this.isOwnPost = false,
    this.isPinned = false,
    this.media = const <PostMedia>[],
    this.tags = const <String>[],
    this.hugCount = 0,
    this.hasHugged = false,
    this.spiritCount = 0,
    this.hasSpirited = false,
    this.commentCount = 0,
    this.isBookmarked = false,
  });

  final String id;
  final String authorId;
  final String authorUsername;
  final String? authorAvatarUrl;
  final String roomId;
  final String roomName;
  final PostKind kind;
  final String content;
  final DateTime createdAt;
  final bool isAnonymous;
  final bool isOwnPost;
  final bool isPinned;
  final List<PostMedia> media;
  final List<String> tags;
  final int hugCount;
  final bool hasHugged;
  final int spiritCount;
  final bool hasSpirited;
  final int commentCount;
  final bool isBookmarked;

  Post copyWith({
    String? id,
    String? authorId,
    String? authorUsername,
    String? authorAvatarUrl,
    String? roomId,
    String? roomName,
    PostKind? kind,
    String? content,
    DateTime? createdAt,
    bool? isAnonymous,
    bool? isOwnPost,
    bool? isPinned,
    List<PostMedia>? media,
    List<String>? tags,
    int? hugCount,
    bool? hasHugged,
    int? spiritCount,
    bool? hasSpirited,
    int? commentCount,
    bool? isBookmarked,
  }) {
    return Post(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorUsername: authorUsername ?? this.authorUsername,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      roomId: roomId ?? this.roomId,
      roomName: roomName ?? this.roomName,
      kind: kind ?? this.kind,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      isOwnPost: isOwnPost ?? this.isOwnPost,
      isPinned: isPinned ?? this.isPinned,
      media: media ?? this.media,
      tags: tags ?? this.tags,
      hugCount: hugCount ?? this.hugCount,
      hasHugged: hasHugged ?? this.hasHugged,
      spiritCount: spiritCount ?? this.spiritCount,
      hasSpirited: hasSpirited ?? this.hasSpirited,
      commentCount: commentCount ?? this.commentCount,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
