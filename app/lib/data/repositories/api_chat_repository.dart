import '../../core/network/api_client.dart';
import '../models/models.dart';
import 'chat_repository.dart';

/// Implementasi ChatRepository yang terhubung ke REST API Immuno.
class ApiChatRepository implements ChatRepository {
  ApiChatRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<List<Conversation>> getConversations() async {
    final Map<String, dynamic> body = await _apiClient.get('/conversations');
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> raw =
        data['conversations'] as List<dynamic>? ?? const <dynamic>[];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(_mapConversation)
        .toList(growable: false);
  }

  @override
  Future<Conversation> createOrGetConversation(String userId) async {
    final Map<String, dynamic> body = await _apiClient.post(
      '/conversations',
      data: <String, dynamic>{'userId': userId},
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    return _mapConversation(_asMap(data['conversation']));
  }

  @override
  Future<MessagePage> getMessagesPage(
    String conversationId, {
    String? cursor,
  }) async {
    final Map<String, dynamic> body = await _apiClient.get(
      '/conversations/$conversationId/messages',
      queryParameters: <String, dynamic>{
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    final List<dynamic> raw =
        data['messages'] as List<dynamic>? ?? const <dynamic>[];
    final String? nextCursor = data['nextCursor'] as String?;

    // Backend mengembalikan terbaru dulu; balik urutan agar kronologis (lama -> baru).
    final List<Message> items = raw
        .whereType<Map<String, dynamic>>()
        .map(_mapMessage)
        .toList()
        .reversed
        .toList(growable: false);

    return MessagePage(
      items: items,
      hasMore: nextCursor != null && nextCursor.isNotEmpty,
      nextCursor: nextCursor,
    );
  }

  @override
  Future<List<Message>> getMessages(String conversationId) async {
    final MessagePage page = await getMessagesPage(conversationId);
    return page.items;
  }

  @override
  Future<Message> sendTextMessage({
    required String conversationId,
    required String senderId,
    required String content,
  }) async {
    final Map<String, dynamic> body = await _apiClient.post(
      '/conversations/$conversationId/messages',
      data: <String, dynamic>{'content': content.trim()},
    );
    final Map<String, dynamic> data = _asMap(body['data']);
    return _mapMessage(_asMap(data['message']));
  }

  @override
  Future<void> markConversationRead(String conversationId) async {
    // Penandaan terbaca dilakukan otomatis oleh server saat GET /messages.
  }

  @override
  Future<int> getUnreadCount() async {
    final Map<String, dynamic> body =
        await _apiClient.get('/conversations/unread-count');
    final Map<String, dynamic> data = _asMap(body['data']);
    return (data['unreadCount'] as num?)?.toInt() ?? 0;
  }

  Conversation _mapConversation(Map<String, dynamic> json) {
    final Map<String, dynamic> peer = _asMap(json['peer']);
    final Map<String, dynamic>? last =
        json['lastMessage'] as Map<String, dynamic>?;
    final DateTime fallbackAt =
        DateTime.tryParse((json['updatedAt'] ?? '').toString())?.toLocal() ??
            DateTime.now();

    return Conversation(
      id: (json['id'] ?? '').toString(),
      peerId: (peer['id'] ?? '').toString(),
      peerUsername: (peer['username'] ?? 'pengguna').toString(),
      peerAvatarUrl: peer['avatarUrl'] as String?,
      lastMessage: last == null ? '' : (last['content'] ?? '').toString(),
      lastMessageAt: last == null
          ? fallbackAt
          : (DateTime.tryParse((last['createdAt'] ?? '').toString())
                  ?.toLocal() ??
              fallbackAt),
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }

  Message _mapMessage(Map<String, dynamic> json) {
    return Message(
      id: (json['id'] ?? '').toString(),
      conversationId: (json['conversationId'] ?? '').toString(),
      senderId: (json['senderId'] ?? '').toString(),
      type: MessageType.text,
      content: (json['content'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString())?.toLocal() ??
              DateTime.now(),
      isRead: json['readAt'] != null,
      isOwnMessage: json['isOwnMessage'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    return const <String, dynamic>{};
  }
}
