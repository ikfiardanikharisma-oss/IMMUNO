import '../mock/mock_data.dart';
import '../models/models.dart';

class MessagePage {
  const MessagePage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<Message> items;
  final bool hasMore;
  final String? nextCursor;
}

abstract class ChatRepository {
  Future<List<Conversation>> getConversations();
  Future<Conversation> createOrGetConversation(String userId);
  Future<MessagePage> getMessagesPage(String conversationId, {String? cursor});
  Future<List<Message>> getMessages(String conversationId);
  Future<Message> sendTextMessage({
    required String conversationId,
    required String senderId,
    required String content,
  });
  Future<void> markConversationRead(String conversationId);
  Future<int> getUnreadCount();
}

class MockChatRepository implements ChatRepository {
  final List<Conversation> _conversations =
      List<Conversation>.from(MockSocialData.conversations);
  final List<Message> _messages = List<Message>.from(MockSocialData.messages);

  @override
  Future<List<Conversation>> getConversations() async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Conversation>[];
    return List<Conversation>.unmodifiable(_conversations);
  }

  @override
  Future<Conversation> createOrGetConversation(String userId) async {
    await simulateMockNetwork();
    for (final Conversation c in _conversations) {
      if (c.peerId == userId) return c;
    }
    final Conversation created = Conversation(
      id: 'conv_${DateTime.now().millisecondsSinceEpoch}',
      peerId: userId,
      peerUsername: 'pengguna',
      lastMessage: '',
      lastMessageAt: DateTime.now(),
    );
    _conversations.insert(0, created);
    return created;
  }

  @override
  Future<MessagePage> getMessagesPage(
    String conversationId, {
    String? cursor,
  }) async {
    final List<Message> items = await getMessages(conversationId);
    return MessagePage(items: items, hasMore: false);
  }

  @override
  Future<List<Message>> getMessages(String conversationId) async {
    await simulateMockNetwork();
    if (MockSimulationConfig.forceEmpty) return const <Message>[];
    return _messages
        .where((Message m) => m.conversationId == conversationId)
        .toList();
  }

  @override
  Future<Message> sendTextMessage({
    required String conversationId,
    required String senderId,
    required String content,
  }) async {
    final Message created = Message(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: senderId,
      type: MessageType.text,
      content: content.trim(),
      createdAt: DateTime.now(),
      isRead: true,
      isOwnMessage: true,
    );
    _messages.add(created);

    final int idx = _conversations.indexWhere(
      (Conversation c) => c.id == conversationId,
    );
    if (idx >= 0) {
      _conversations[idx] = _conversations[idx].copyWith(
        lastMessage: created.content ?? '',
        lastMessageAt: created.createdAt,
      );
    }
    return created;
  }

  @override
  Future<void> markConversationRead(String conversationId) async {
    final int idx = _conversations.indexWhere(
      (Conversation c) => c.id == conversationId,
    );
    if (idx >= 0) {
      _conversations[idx] = _conversations[idx].copyWith(unreadCount: 0);
    }
    for (int i = 0; i < _messages.length; i++) {
      if (_messages[i].conversationId == conversationId && !_messages[i].isRead) {
        _messages[i] = _messages[i].copyWith(isRead: true);
      }
    }
  }

  @override
  Future<int> getUnreadCount() async {
    return _conversations.fold<int>(
      0,
      (int sum, Conversation c) => sum + c.unreadCount,
    );
  }
}
