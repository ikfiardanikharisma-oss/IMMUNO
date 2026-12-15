import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/session_provider.dart';

/// Layar Chat (/chat/:conversationId) dengan polling 5 detik dan paginasi pesan lama.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
    this.initialConversation,
  });

  final String conversationId;
  final Conversation? initialConversation;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _pollTimer;
  bool _isSending = false;
  int _lastKnownCount = 0;

  @override
  void initState() {
    super.initState();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      ref.read(chatMessagesProvider(widget.conversationId).notifier).pollLatest();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send() async {
    final String text = _messageController.text.trim();
    if (text.isEmpty) {
      showAppSnackBar(context, 'Tulis pesan dulu ya.');
      return;
    }
    if (text.length > AppConstants.messageMaxChars) {
      showAppSnackBar(
        context,
        'Pesan maksimal ${AppConstants.messageMaxChars} karakter.',
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      await ref
          .read(chatMessagesProvider(widget.conversationId).notifier)
          .sendMessage(text);
      if (!mounted) return;
      _messageController.clear();
      setState(() => _isSending = false);
      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSending = false);
      showAppSnackBar(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<MessagesState> messagesAsync = ref.watch(
      chatMessagesProvider(widget.conversationId),
    );
    final List<Conversation> convs =
        ref.watch(conversationsProvider).value ?? const <Conversation>[];
    final Conversation? conv = widget.initialConversation ??
        convs.cast<Conversation?>().firstWhere(
              (Conversation? c) => c?.id == widget.conversationId,
              orElse: () => null,
            );
    final String currentUserId =
        ref.watch(sessionProvider).value?.id ?? 'u_kupu';

    final String peerUsername = conv?.peerUsername ?? 'Chat';
    final String peerId = conv?.peerId ?? '';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppSubHeader(
              title: conv != null ? '@$peerUsername' : 'Chat',
              compactTitle: true,
              trailing: peerId.isNotEmpty
                  ? TextButton(
                      onPressed: () => context.push('/pengguna/$peerId'),
                      child: Text(
                        'Profil',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: messagesAsync.when(
                loading: () => ListView(
                  padding: AppSpacing.screenPadding,
                  children: const <Widget>[
                    ListTileSkeleton(),
                    SizedBox(height: AppSpacing.gapSection),
                    ListTileSkeleton(),
                  ],
                ),
                error: (Object error, StackTrace stackTrace) => ErrorState(
                  message: error.toString(),
                  onRetry: () => ref
                      .read(chatMessagesProvider(widget.conversationId).notifier)
                      .refresh(),
                ),
                data: (MessagesState state) {
                  if (state.items.length > _lastKnownCount) {
                    _lastKnownCount = state.items.length;
                    _scrollToBottom();
                  }

                  if (state.items.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: AppSpacing.screenPadding,
                        child: EmptyState(
                          icon: LucideIcons.messageSquare,
                          title: 'Belum ada pesan',
                          message: 'Sapa temanmu dengan pesan hangat.',
                        ),
                      ),
                    );
                  }

                  return ListView(
                    controller: _scrollController,
                    padding: AppSpacing.screenPadding,
                    children: <Widget>[
                      if (state.isLoadingOlder)
                        const Padding(
                          padding: AppSpacing.itemBottom,
                          child: ListTileSkeleton(),
                        )
                      else if (state.hasMore)
                        Padding(
                          padding: AppSpacing.itemBottom,
                          child: Center(
                            child: SizedBox(
                              width: 180,
                              child: SecondaryButton(
                                label: 'Muat pesan lama',
                                fullWidth: false,
                                onPressed: () => ref
                                    .read(
                                      chatMessagesProvider(
                                        widget.conversationId,
                                      ).notifier,
                                    )
                                    .loadOlder(),
                              ),
                            ),
                          ),
                        ),
                      ...state.items.map((Message msg) {
                        final bool isSelf =
                            msg.isOwnMessage || msg.senderId == currentUserId;
                        return Padding(
                          padding: AppSpacing.itemBottom,
                          child: ChatBubble(
                            text: msg.content,
                            photoLabel: msg.imageLabel,
                            isSelf: isSelf,
                            timeLabel: AppDateUtils.formatClock(msg.createdAt),
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
            Container(
              padding: AppSpacing.screenPadding,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.borderSoft, width: 1),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 3,
                      maxLength: AppConstants.messageMaxChars,
                      style: AppTextStyles.body,
                      cursorColor: AppColors.primary,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _isSending ? null : _send(),
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan...',
                        hintStyle: AppTextStyles.body.copyWith(
                          color: AppColors.textMuted,
                        ),
                        filled: true,
                        fillColor: AppColors.surfaceSubtle,
                        isDense: true,
                        contentPadding: AppSpacing.inputPadding,
                        counterText: '',
                        border: const OutlineInputBorder(
                          borderRadius: AppRadius.controlAll,
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gapChip),
                  SizedBox(
                    width: 84,
                    child: PrimaryButton(
                      label: 'Kirim',
                      fullWidth: false,
                      isLoading: _isSending,
                      onPressed: _isSending ? null : _send,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
