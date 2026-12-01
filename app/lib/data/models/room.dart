enum RoomCategory {
  kondisi('Kondisi'),
  gayaHidup('Gaya hidup'),
  mental('Mental'),
  kampusKerja('Kampus & kerja');

  const RoomCategory(this.label);
  final String label;
}

enum RoomRole {
  member('Anggota'),
  moderator('Mod'),
  admin('Admin');

  const RoomRole(this.label);
  final String label;
}

class RoomRule {
  const RoomRule({
    required this.order,
    required this.title,
    required this.body,
  });

  final int order;
  final String title;
  final String body;
}

class RoomMember {
  const RoomMember({
    required this.userId,
    required this.username,
    required this.role,
    this.condition,
  });

  final String userId;
  final String username;
  final RoomRole role;
  final String? condition;
}

/// Model Ruang komunitas sesuai Bagian 6 Master Context.
class Room {
  const Room({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.category,
    this.coverLabel,
    this.memberCount = 0,
    this.unreadPostCount = 0,
    this.isJoined = false,
    this.notifyEnabled = true,
    this.isPopular = false,
    this.isNew = false,
    this.isSuggested = false,
    this.rules = const <RoomRule>[],
    this.members = const <RoomMember>[],
  });

  final String id;
  final String name;
  final String slug;
  final String description;
  final RoomCategory category;
  final String? coverLabel;
  final int memberCount;
  final int unreadPostCount;
  final bool isJoined;
  final bool notifyEnabled;
  final bool isPopular;
  final bool isNew;
  final bool isSuggested;
  final List<RoomRule> rules;
  final List<RoomMember> members;

  Room copyWith({
    String? id,
    String? name,
    String? slug,
    String? description,
    RoomCategory? category,
    String? coverLabel,
    int? memberCount,
    int? unreadPostCount,
    bool? isJoined,
    bool? notifyEnabled,
    bool? isPopular,
    bool? isNew,
    bool? isSuggested,
    List<RoomRule>? rules,
    List<RoomMember>? members,
  }) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      category: category ?? this.category,
      coverLabel: coverLabel ?? this.coverLabel,
      memberCount: memberCount ?? this.memberCount,
      unreadPostCount: unreadPostCount ?? this.unreadPostCount,
      isJoined: isJoined ?? this.isJoined,
      notifyEnabled: notifyEnabled ?? this.notifyEnabled,
      isPopular: isPopular ?? this.isPopular,
      isNew: isNew ?? this.isNew,
      isSuggested: isSuggested ?? this.isSuggested,
      rules: rules ?? this.rules,
      members: members ?? this.members,
    );
  }
}
