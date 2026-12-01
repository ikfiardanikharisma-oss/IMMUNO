import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/models.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

class RoomsNotifier extends AsyncNotifier<List<Room>> {
  @override
  Future<List<Room>> build() async {
    return ref.read(roomRepositoryProvider).getRooms();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<Room>>();
    state = await AsyncValue.guard(
      () => ref.read(roomRepositoryProvider).getRooms(),
    );
  }

  Future<void> joinMany(List<String> roomIds) async {
    await ref.read(roomRepositoryProvider).joinMany(roomIds);
    final User? current = ref.read(sessionProvider).value;
    if (current != null) {
      final Set<String> merged = <String>{
        ...current.joinedRoomIds,
        ...roomIds,
      };
      await ref.read(sessionProvider.notifier).updateUser(
            current.copyWith(joinedRoomIds: merged.toList()),
          );
    }
    state = await AsyncValue.guard(
      () => ref.read(roomRepositoryProvider).getRooms(),
    );
  }

  Future<void> toggleJoin(String roomId) async {
    final Room updated =
        await ref.read(roomRepositoryProvider).toggleJoin(roomId);
    final List<Room>? currentRooms = state.value;
    if (currentRooms != null) {
      state = AsyncData<List<Room>>(
        currentRooms
            .map((Room r) => r.id == roomId ? updated : r)
            .toList(growable: false),
      );
    }
    final User? user = ref.read(sessionProvider).value;
    if (user != null) {
      final List<String> joined = List<String>.from(user.joinedRoomIds);
      if (updated.isJoined && !joined.contains(roomId)) {
        joined.add(roomId);
      } else if (!updated.isJoined) {
        joined.remove(roomId);
      }
      await ref.read(sessionProvider.notifier).updateUser(
            user.copyWith(joinedRoomIds: joined),
          );
    }
  }
}

final AsyncNotifierProvider<RoomsNotifier, List<Room>> roomsProvider =
    AsyncNotifierProvider<RoomsNotifier, List<Room>>(RoomsNotifier.new);
