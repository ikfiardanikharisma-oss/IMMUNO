/// Model event komunitas sesuai Bagian 6 Master Context.
class Event {
  const Event({
    required this.id,
    required this.roomId,
    required this.roomName,
    required this.title,
    required this.description,
    required this.startAt,
    this.locationName,
    this.locationUrl,
    required this.isOnline,
    this.coverLabel,
    required this.organizerUsername,
    this.attendeeUsernames = const <String>[],
    this.totalAttendees = 0,
    this.isAttending = false,
  });

  final String id;
  final String roomId;
  final String roomName;
  final String title;
  final String description;
  final DateTime startAt;
  final String? locationName;
  final String? locationUrl;
  final bool isOnline;
  final String? coverLabel;
  final String organizerUsername;
  final List<String> attendeeUsernames;
  final int totalAttendees;
  final bool isAttending;

  bool get isPast => startAt.isBefore(DateTime.now());

  Event copyWith({
    String? id,
    String? roomId,
    String? roomName,
    String? title,
    String? description,
    DateTime? startAt,
    String? locationName,
    String? locationUrl,
    bool? isOnline,
    String? coverLabel,
    String? organizerUsername,
    List<String>? attendeeUsernames,
    int? totalAttendees,
    bool? isAttending,
  }) {
    return Event(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      roomName: roomName ?? this.roomName,
      title: title ?? this.title,
      description: description ?? this.description,
      startAt: startAt ?? this.startAt,
      locationName: locationName ?? this.locationName,
      locationUrl: locationUrl ?? this.locationUrl,
      isOnline: isOnline ?? this.isOnline,
      coverLabel: coverLabel ?? this.coverLabel,
      organizerUsername: organizerUsername ?? this.organizerUsername,
      attendeeUsernames: attendeeUsernames ?? this.attendeeUsernames,
      totalAttendees: totalAttendees ?? this.totalAttendees,
      isAttending: isAttending ?? this.isAttending,
    );
  }
}
