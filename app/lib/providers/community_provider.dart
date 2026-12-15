import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/models.dart';
import 'posts_provider.dart';
import 'repository_providers.dart';
import 'room_detail_provider.dart';
import 'rooms_provider.dart';
import 'session_provider.dart';

class CommunityQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;

  void clear() => state = '';
}

final NotifierProvider<CommunityQueryNotifier, String> communityQueryProvider =
    NotifierProvider<CommunityQueryNotifier, String>(
      CommunityQueryNotifier.new,
    );

class CommunityRoomsNotifier extends AsyncNotifier<List<Room>> {
  CommunityRoomsNotifier(this.scope);

  final String scope; // 'mine' | 'explore'

  @override
  Future<List<Room>> build() async {
    final String query = ref.watch(communityQueryProvider);
    return ref.read(roomRepositoryProvider).getRoomsByScope(
          scope: scope,
          query: query,
        );
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<Room>>();
    state = await AsyncValue.guard(() => build());
  }

  Future<void> joinRoom(String roomId) async {
    await ref.read(roomRepositoryProvider).joinMany(<String>[roomId]);
    final User? current = ref.read(sessionProvider).value;
    if (current != null && !current.joinedRoomIds.contains(roomId)) {
      await ref.read(sessionProvider.notifier).updateUser(
            current.copyWith(
              joinedRoomIds: <String>[...current.joinedRoomIds, roomId],
            ),
          );
    }
    ref.invalidate(roomsProvider);
    ref.invalidate(
      communityScopeRoomsProvider(scope == 'mine' ? 'explore' : 'mine'),
    );
    ref.invalidateSelf();    ref.invalidate(roomDetailProvider(roomId));
    ref.invalidate(feedProvider);
  }
}

final communityScopeRoomsProvider = AsyncNotifierProvider.family<
    CommunityRoomsNotifier, List<Room>, String>(
  CommunityRoomsNotifier.new,
);
