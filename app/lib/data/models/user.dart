enum WhoCanOption {
  everyone,
  friendsOnly,
  nobody,
}

/// Model pengguna + profil + pengaturan privasi sesuai Bagian 6 Master Context.
class User {
  const User({
    required this.id,
    required this.email,
    required this.username,
    this.bio = '',
    this.city = '',
    this.ageRange,
    this.avatarUrl,
    this.conditions = const <String>[],
    this.showCondition = false,
    this.showCity = false,
    this.isPrivate = false,
    this.notifSupport = true,
    this.notifFriend = true,
    this.notifEvent = true,
    this.whoCanFriendRequest = WhoCanOption.everyone,
    this.whoCanMessage = WhoCanOption.friendsOnly,
    this.postCount = 0,
    this.friendCount = 0,
    this.supportCount = 0,
    this.joinedRoomIds = const <String>[],
  });

  final String id;
  final String email;
  final String username;
  final String bio;
  final String city;
  final String? ageRange;
  final String? avatarUrl;
  final List<String> conditions;
  final bool showCondition;
  final bool showCity;
  final bool isPrivate;
  final bool notifSupport;
  final bool notifFriend;
  final bool notifEvent;
  final WhoCanOption whoCanFriendRequest;
  final WhoCanOption whoCanMessage;
  final int postCount;
  final int friendCount;
  final int supportCount;
  final List<String> joinedRoomIds;

  User copyWith({
    String? id,
    String? email,
    String? username,
    String? bio,
    String? city,
    String? ageRange,
    String? avatarUrl,
    List<String>? conditions,
    bool? showCondition,
    bool? showCity,
    bool? isPrivate,
    bool? notifSupport,
    bool? notifFriend,
    bool? notifEvent,
    WhoCanOption? whoCanFriendRequest,
    WhoCanOption? whoCanMessage,
    int? postCount,
    int? friendCount,
    int? supportCount,
    List<String>? joinedRoomIds,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      city: city ?? this.city,
      ageRange: ageRange ?? this.ageRange,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      conditions: conditions ?? this.conditions,
      showCondition: showCondition ?? this.showCondition,
      showCity: showCity ?? this.showCity,
      isPrivate: isPrivate ?? this.isPrivate,
      notifSupport: notifSupport ?? this.notifSupport,
      notifFriend: notifFriend ?? this.notifFriend,
      notifEvent: notifEvent ?? this.notifEvent,
      whoCanFriendRequest: whoCanFriendRequest ?? this.whoCanFriendRequest,
      whoCanMessage: whoCanMessage ?? this.whoCanMessage,
      postCount: postCount ?? this.postCount,
      friendCount: friendCount ?? this.friendCount,
      supportCount: supportCount ?? this.supportCount,
      joinedRoomIds: joinedRoomIds ?? this.joinedRoomIds,
    );
  }
}
