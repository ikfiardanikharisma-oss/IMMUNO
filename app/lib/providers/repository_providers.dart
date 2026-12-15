import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../core/network/api_config.dart';
import '../core/network/token_storage.dart';
import '../data/repositories/repositories.dart';
import 'session_provider.dart';

/// Sakelar global Mock vs API (diatur lewat ApiConfig.useMockApi atau override di tes).
final Provider<bool> useMockApiProvider = Provider<bool>(
  (Ref ref) => ApiConfig.useMockApi,
);

final Provider<TokenStorage> tokenStorageProvider = Provider<TokenStorage>(
  (Ref ref) => SecureTokenStorage(),
);

final Provider<ApiClient> apiClientProvider = Provider<ApiClient>((Ref ref) {
  return ApiClient(
    tokenStorage: ref.read(tokenStorageProvider),
    onUnauthorized: () {
      ref.read(sessionProvider.notifier).handleUnauthorized();
    },
  );
});

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>(
  (Ref ref) {
    if (ref.watch(useMockApiProvider)) {
      return MockAuthRepository();
    }
    return ApiAuthRepository(
      apiClient: ref.read(apiClientProvider),
      tokenStorage: ref.read(tokenStorageProvider),
    );
  },
);

final Provider<RoomRepository> roomRepositoryProvider = Provider<RoomRepository>(
  (Ref ref) {
    if (ref.watch(useMockApiProvider)) {
      return MockRoomRepository();
    }
    return ApiRoomRepository(
      apiClient: ref.read(apiClientProvider),
    );
  },
);

final Provider<PostRepository> postRepositoryProvider = Provider<PostRepository>(
  (Ref ref) {
    if (ref.watch(useMockApiProvider)) {
      return MockPostRepository();
    }
    return ApiPostRepository(
      apiClient: ref.read(apiClientProvider),
    );
  },
);

final Provider<CommentRepository> commentRepositoryProvider =
    Provider<CommentRepository>((Ref ref) {
  if (ref.watch(useMockApiProvider)) {
    return MockCommentRepository();
  }
  return ApiCommentRepository(
    apiClient: ref.read(apiClientProvider),
  );
});

final Provider<FriendRepository> friendRepositoryProvider =
    Provider<FriendRepository>((Ref ref) {
  if (ref.watch(useMockApiProvider)) {
    return MockFriendRepository();
  }
  return ApiFriendRepository(
    apiClient: ref.read(apiClientProvider),
  );
});

final Provider<ChatRepository> chatRepositoryProvider = Provider<ChatRepository>(
  (Ref ref) {
    if (ref.watch(useMockApiProvider)) {
      return MockChatRepository();
    }
    return ApiChatRepository(
      apiClient: ref.read(apiClientProvider),
    );
  },
);

final Provider<NotificationRepository> notificationRepositoryProvider =
    Provider<NotificationRepository>((Ref ref) => MockNotificationRepository());
