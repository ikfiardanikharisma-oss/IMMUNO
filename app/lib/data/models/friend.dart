import 'user.dart';

enum FriendshipStatus {
  none,
  pendingOut,
  pendingIn,
  friends,
}

/// Model relasi pertemanan / rekomendasi / permintaan sesuai D-07.
class Friend {
  const Friend({
    required this.user,
    required this.status,
    this.mutualFriendCount = 0,
    this.sharedRoomCount = 0,
    this.sharedRoomNames = const <String>[],
    this.isBlocked = false,
  });

  final User user;
  final FriendshipStatus status;
  final int mutualFriendCount;
  final int sharedRoomCount;
  final List<String> sharedRoomNames;
  final bool isBlocked;

  Friend copyWith({
    User? user,
    FriendshipStatus? status,
    int? mutualFriendCount,
    int? sharedRoomCount,
    List<String>? sharedRoomNames,
    bool? isBlocked,
  }) {
    return Friend(
      user: user ?? this.user,
      status: status ?? this.status,
      mutualFriendCount: mutualFriendCount ?? this.mutualFriendCount,
      sharedRoomCount: sharedRoomCount ?? this.sharedRoomCount,
      sharedRoomNames: sharedRoomNames ?? this.sharedRoomNames,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}
