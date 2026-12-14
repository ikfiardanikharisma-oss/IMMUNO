import '../mock/mock_data.dart';
import '../models/models.dart';

abstract class RoomRepository {
  Future<List<Room>> getRooms();
  Future<List<Room>> getRoomsByScope({
    required String scope,
    String? category,
    String? query,
  });
  Future<Room?> getRoomById(String roomId);
  Future<Room> toggleJoin(String roomId);
  Future<void> joinMany(List<String> roomIds);
  Future<Room> toggleNotify(String roomId);
  Future<List<Event>> getEventsByRoom(String roomId);
  Future<Event?> getEventById(String eventId);
  Future<Event> toggleEventAttendance(String eventId);
  Future<List<Room>> searchRooms(String query);
}

class MockRoomRepository implements RoomRepository {
  final List<Room> _rooms = List<Room>.from(MockRoomsData.rooms);
  final List<Event> _events = List<Event>.from(MockSocialData.events);

  @override
  Future<List<Room>> getRooms() async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Room>[];
    return List<Room>.unmodifiable(_rooms);
  }

  @override
  Future<List<Room>> getRoomsByScope({
    required String scope,
    String? category,
    String? query,
  }) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Room>[];
    final String q = (query ?? '').trim().toLowerCase();
    return _rooms.where((Room r) {
      if (scope == 'mine' && !r.isJoined) return false;
      if (category != null &&
          category.isNotEmpty &&
          r.category.name != category) {
        return false;
      }
      if (q.isNotEmpty) {
        final bool matchName = r.name.toLowerCase().contains(q);
        final bool matchDesc = r.description.toLowerCase().contains(q);
        if (!matchName && !matchDesc) return false;
      }
      return true;
    }).toList(growable: false);
  }

  @override
  Future<Room?> getRoomById(String roomId) async {
    await simulateMockNetwork();
    for (final Room r in _rooms) {
      if (r.id == roomId) return r;
    }
    return null;
  }

  @override
  Future<Room> toggleJoin(String roomId) async {
    final int idx = _rooms.indexWhere((Room r) => r.id == roomId);
    if (idx < 0) throw Exception('Ruang tidak ditemukan.');
    final Room current = _rooms[idx];
    final bool next = !current.isJoined;
    final Room updated = current.copyWith(
      isJoined: next,
      memberCount: next
          ? current.memberCount + 1
          : (current.memberCount - 1).clamp(0, 99999),
    );
    _rooms[idx] = updated;
    return updated;
  }

  @override
  Future<void> joinMany(List<String> roomIds) async {
    await simulateMockNetwork();
    for (int i = 0; i < _rooms.length; i++) {
      final Room r = _rooms[i];
      if (roomIds.contains(r.id) && !r.isJoined) {
        _rooms[i] = r.copyWith(isJoined: true, memberCount: r.memberCount + 1);
      }
    }
  }

  @override
  Future<Room> toggleNotify(String roomId) async {
    final int idx = _rooms.indexWhere((Room r) => r.id == roomId);
    if (idx < 0) throw Exception('Ruang tidak ditemukan.');
    final Room updated = _rooms[idx].copyWith(
      notifyEnabled: !_rooms[idx].notifyEnabled,
    );
    _rooms[idx] = updated;
    return updated;
  }

  @override
  Future<List<Event>> getEventsByRoom(String roomId) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Event>[];
    return _events.where((Event e) => e.roomId == roomId).toList();
  }

  @override
  Future<Event?> getEventById(String eventId) async {
    await simulateMockNetwork();
    for (final Event e in _events) {
      if (e.id == eventId) return e;
    }
    return null;
  }

  @override
  Future<Event> toggleEventAttendance(String eventId) async {
    final int idx = _events.indexWhere((Event e) => e.id == eventId);
    if (idx < 0) throw Exception('Event tidak ditemukan.');
    final Event current = _events[idx];
    final bool next = !current.isAttending;
    final List<String> attendees = List<String>.from(current.attendeeUsernames);
    if (next && !attendees.contains('kupu_ungu')) {
      attendees.insert(0, 'kupu_ungu');
    } else if (!next) {
      attendees.remove('kupu_ungu');
    }
    final Event updated = current.copyWith(
      isAttending: next,
      attendeeUsernames: attendees,
      totalAttendees: next
          ? current.totalAttendees + 1
          : (current.totalAttendees - 1).clamp(0, 9999),
    );
    _events[idx] = updated;
    return updated;
  }

  @override
  Future<List<Room>> searchRooms(String query) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Room>[];
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return const <Room>[];
    return _rooms
        .where(
          (Room r) =>
              r.name.toLowerCase().contains(q) ||
              r.description.toLowerCase().contains(q),
        )
        .toList();
  }
}
