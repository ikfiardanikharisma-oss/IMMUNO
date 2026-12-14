import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/app_exception.dart';
import '../models/models.dart';
import 'room_repository.dart';

/// Implementasi RoomRepository yang terhubung ke REST API Immuno.
class ApiRoomRepository implements RoomRepository {
  ApiRoomRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<List<Room>> getRooms() {
    return getRoomsByScope(scope: 'explore');
  }

  @override
  Future<List<Room>> getRoomsByScope({
    required String scope,
    String? category,
    String? query,
  }) async {
    final String normalizedScope = scope == 'mine' ? 'mine' : 'explore';
    final String trimmedQuery = (query ?? '').trim();
    final Map<String, dynamic> body = await _apiClient.get(
      '/rooms',
      queryParameters: <String, dynamic>{
        'scope': normalizedScope,
        if (category != null && category.isNotEmpty) 'category': category,
        if (trimmedQuery.isNotEmpty) 'q': trimmedQuery,
      },
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> rawRooms =
        data['rooms'] as List<dynamic>? ?? const <dynamic>[];
    return rawRooms
        .whereType<Map<String, dynamic>>()
        .map(_mapRoom)
        .toList(growable: false);
  }

  @override
  Future<void> joinMany(List<String> roomIds) async {
    if (roomIds.isEmpty) return;
    await _apiClient.post(
      '/rooms/join',
      data: <String, dynamic>{'roomIds': roomIds},
    );
  }

  @override
  Future<List<Room>> searchRooms(String query) async {
    final String q = query.trim();
    if (q.isEmpty) return const <Room>[];
    final Map<String, dynamic> body = await _apiClient.get(
      '/rooms',
      queryParameters: <String, dynamic>{'q': q},
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> rawRooms =
        data['rooms'] as List<dynamic>? ?? const <dynamic>[];
    return rawRooms
        .whereType<Map<String, dynamic>>()
        .map(_mapRoom)
        .toList(growable: false);
  }

  @override
  Future<Room?> getRoomById(String roomId) async {
    final List<Room> rooms = await getRoomsByScope(scope: 'explore');
    for (final Room r in rooms) {
      if (r.id == roomId) return r;
    }
    return null;
  }

  @override
  Future<Room> toggleJoin(String roomId) async {
    final Room? current = await getRoomById(roomId);
    if (current == null) {
      throw const ApiException('Ruang tidak ditemukan.', statusCode: 404);
    }
    if (current.isJoined) {
      throw const AppException('Keluar dari Ruang segera hadir.');
    }
    await joinMany(<String>[roomId]);
    return current.copyWith(
      isJoined: true,
      memberCount: current.memberCount + 1,
    );
  }

  @override
  Future<Room> toggleNotify(String roomId) {
    throw const AppException('Notifikasi Ruang API belum dihubungkan.');
  }

  @override
  Future<List<Event>> getEventsByRoom(String roomId) {
    throw const AppException('Event Ruang API belum dihubungkan.');
  }

  @override
  Future<Event?> getEventById(String eventId) {
    throw const AppException('Detail Event API belum dihubungkan.');
  }

  @override
  Future<Event> toggleEventAttendance(String eventId) {
    throw const AppException('Kehadiran Event API belum dihubungkan.');
  }

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    throw const ApiException('Format data Ruang tidak valid.');
  }

  Room _mapRoom(Map<String, dynamic> json) {
    return Room(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: _mapCategory((json['category'] ?? '').toString()),
      coverLabel: (json['name'] ?? '').toString(),
      memberCount: (json['memberCount'] as num?)?.toInt() ?? 0,
      isJoined: json['isJoined'] as bool? ?? false,
      notifyEnabled: json['notifyEnabled'] as bool? ?? false,
    );
  }

  RoomCategory _mapCategory(String raw) {
    return switch (raw.trim().toUpperCase()) {
      'KONDISI' => RoomCategory.kondisi,
      'GAYA_HIDUP' => RoomCategory.gayaHidup,
      'MENTAL' => RoomCategory.mental,
      'KAMPUS_KERJA' => RoomCategory.kampusKerja,
      _ => RoomCategory.kondisi,
    };
  }
}
