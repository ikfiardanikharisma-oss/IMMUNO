enum NotificationType {
  reaction,
  comment,
  friendRequest,
  friendAccepted,
  roomPost,
  eventReminder,
  roomJoined,
}

enum NotificationGroup {
  all('Semua'),
  support('Dukungan'),
  friends('Teman'),
  community('Komunitas');

  const NotificationGroup(this.label);
  final String label;
}

/// Model notifikasi sesuai Bagian 6 & D-09 Master Context.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.type,
    required this.actorId,
    required this.actorUsername,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.postId,
    this.roomId,
    this.eventId,
  });

  final String id;
  final NotificationType type;
  final String actorId;
  final String actorUsername;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? postId;
  final String? roomId;
  final String? eventId;

  NotificationGroup get group => switch (type) {
    NotificationType.reaction ||
    NotificationType.comment => NotificationGroup.support,
    NotificationType.friendRequest ||
    NotificationType.friendAccepted => NotificationGroup.friends,
    NotificationType.roomPost ||
    NotificationType.eventReminder ||
    NotificationType.roomJoined => NotificationGroup.community,
  };

  NotificationItem copyWith({
    String? id,
    NotificationType? type,
    String? actorId,
    String? actorUsername,
    String? message,
    DateTime? createdAt,
    bool? isRead,
    String? postId,
    String? roomId,
    String? eventId,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      type: type ?? this.type,
      actorId: actorId ?? this.actorId,
      actorUsername: actorUsername ?? this.actorUsername,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      postId: postId ?? this.postId,
      roomId: roomId ?? this.roomId,
      eventId: eventId ?? this.eventId,
    );
  }
}
