import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/repositories.dart';

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>(
  (Ref ref) => MockAuthRepository(),
);

final Provider<PostRepository> postRepositoryProvider = Provider<PostRepository>(
  (Ref ref) => MockPostRepository(),
);

final Provider<RoomRepository> roomRepositoryProvider = Provider<RoomRepository>(
  (Ref ref) => MockRoomRepository(),
);

final Provider<FriendRepository> friendRepositoryProvider =
    Provider<FriendRepository>((Ref ref) => MockFriendRepository());

final Provider<ChatRepository> chatRepositoryProvider = Provider<ChatRepository>(
  (Ref ref) => MockChatRepository(),
);

final Provider<NotificationRepository> notificationRepositoryProvider =
    Provider<NotificationRepository>((Ref ref) => MockNotificationRepository());
