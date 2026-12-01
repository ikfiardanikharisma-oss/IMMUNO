/// Model percakapan 1-lawan-1 antar teman sesuai Bagian 6 & D-08.
class Conversation {
  const Conversation({
    required this.id,
    required this.peerId,
    required this.peerUsername,
    this.peerAvatarUrl,
    this.isPeerOnline = false,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
  });

  final String id;
  final String peerId;
  final String peerUsername;
  final String? peerAvatarUrl;
  final bool isPeerOnline;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;

  Conversation copyWith({
    String? id,
    String? peerId,
    String? peerUsername,
    String? peerAvatarUrl,
    bool? isPeerOnline,
    String? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
  }) {
    return Conversation(
      id: id ?? this.id,
      peerId: peerId ?? this.peerId,
      peerUsername: peerUsername ?? this.peerUsername,
      peerAvatarUrl: peerAvatarUrl ?? this.peerAvatarUrl,
      isPeerOnline: isPeerOnline ?? this.isPeerOnline,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
