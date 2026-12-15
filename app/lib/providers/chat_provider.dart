import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/models.dart';
import '../data/repositories/chat_repository.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

class ConversationsNotifier extends AsyncNotifier<List<Conversation>> {
  @override
  Future<List<Conversation>> build() async {
    return ref.read(chatRepositoryProvider).getConversations();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<Conversation>>();
    state = await AsyncValue.guard(
      () => ref.read(chatRepositoryProvider).getConversations(),
    );
  }

  Future<Conversation> openWithUser(String userId) async {
    final Conversation conv =
        await ref.read(chatRepositoryProvider).createOrGetConversation(userId);
    ref.invalidateSelf();
    return conv;
  }
}

final AsyncNotifierProvider<ConversationsNotifier, List<Conversation>>
    conversationsProvider =
    AsyncNotifierProvider<ConversationsNotifier, List<Conversation>>(
      ConversationsNotifier.new,
    );

class MessagesState {
  const MessagesState({
    required this.items,
    required this.hasMore,
    this.nextCursor,
    this.isLoadingOlder = false,
  });

  final List<Message> items;
  final bool hasMore;
  final String? nextCursor;
  final bool isLoadingOlder;

  MessagesState copyWith({
    List<Message>? items,
    bool? hasMore,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? isLoadingOlder,
  }) {
    return MessagesState(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
    );
  }
}

class ChatMessagesNotifier extends AsyncNotifier<MessagesState> {
  ChatMessagesNotifier(this.conversationId);

  final String conversationId;

  @override
  Future<MessagesState> build() async {
    final MessagePage page = await ref
        .read(chatRepositoryProvider)
        .getMessagesPage(conversationId);
    ref.invalidate(conversationsProvider);
    ref.invalidate(badgeCountsProvider);
    return MessagesState(
      items: page.items,
      hasMore: page.hasMore,
      nextCursor: page.nextCursor,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading<MessagesState>();
    state = await AsyncValue.guard(() => build());
  }

  /// Polling senyap tanpa loading spinner agar daftar pesan tidak berkedip.
  Future<void> pollLatest() async {
    try {
      final MessagePage page = await ref
          .read(chatRepositoryProvider)
          .getMessagesPage(conversationId);
      final MessagesState? current = state.value;
      if (current == null) {
        state = AsyncData<MessagesState>(
          MessagesState(
            items: page.items,
            hasMore: page.hasMore,
            nextCursor: page.nextCursor,
          ),
        );
        return;
      }

      final Map<String, Message> merged = <String, Message>{
        for (final Message m in current.items) m.id: m,
        for (final Message m in page.items) m.id: m,
      };
      final List<Message> sorted = merged.values.toList()
        ..sort((Message a, Message b) => a.createdAt.compareTo(b.createdAt));

      state = AsyncData<MessagesState>(
        current.copyWith(items: sorted),
      );
      ref.invalidate(conversationsProvider);
      ref.invalidate(badgeCountsProvider);
    } catch (_) {
      // Abaikan kegagalan polling sementara agar tidak mengganggu pengguna.
    }
  }

  Future<void> loadOlder() async {
    final MessagesState? current = state.value;
    if (current == null || !current.hasMore || current.isLoadingOlder) return;
    state = AsyncData<MessagesState>(current.copyWith(isLoadingOlder: true));
    try {
      final MessagePage older = await ref
          .read(chatRepositoryProvider)
          .getMessagesPage(conversationId, cursor: current.nextCursor);
      final Map<String, Message> merged = <String, Message>{
        for (final Message m in older.items) m.id: m,
        for (final Message m in current.items) m.id: m,
      };
      final List<Message> sorted = merged.values.toList()
        ..sort((Message a, Message b) => a.createdAt.compareTo(b.createdAt));

      state = AsyncData<MessagesState>(
        MessagesState(
          items: sorted,
          hasMore: older.hasMore,
          nextCursor: older.nextCursor,
          isLoadingOlder: false,
        ),
      );
    } catch (_) {
      state = AsyncData<MessagesState>(current.copyWith(isLoadingOlder: false));
    }
  }

  Future<void> sendMessage(String content) async {
    final String senderId = ref.read(sessionProvider).value?.id ?? 'u_kupu';
    final Message sent = await ref.read(chatRepositoryProvider).sendTextMessage(
          conversationId: conversationId,
          senderId: senderId,
          content: content,
        );
    final MessagesState? current = state.value;
    if (current != null) {
      state = AsyncData<MessagesState>(
        current.copyWith(items: <Message>[...current.items, sent]),
      );
    }
    ref.invalidate(conversationsProvider);
    ref.invalidate(badgeCountsProvider);
  }
}

final chatMessagesProvider =
    AsyncNotifierProvider.family<ChatMessagesNotifier, MessagesState, String>(
      ChatMessagesNotifier.new,
    );
