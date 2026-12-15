enum MessageType {
  text,
  image,
}

/// Model pesan dalam percakapan sesuai Bagian 6 Master Context.
class Message {
  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.type,
    this.content,
    this.imageLabel,
    required this.createdAt,
    this.isRead = false,
    this.isOwnMessage = false,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final MessageType type;
  final String? content;
  final String? imageLabel;
  final DateTime createdAt;
  final bool isRead;
  final bool isOwnMessage;

  Message copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    MessageType? type,
    String? content,
    String? imageLabel,
    DateTime? createdAt,
    bool? isRead,
    bool? isOwnMessage,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      type: type ?? this.type,
      content: content ?? this.content,
      imageLabel: imageLabel ?? this.imageLabel,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      isOwnMessage: isOwnMessage ?? this.isOwnMessage,
    );
  }
}
