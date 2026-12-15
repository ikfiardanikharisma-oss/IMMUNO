import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/chat_provider.dart';

/// Layar Daftar Pesan (/pesan) menampilkan percakapan 1-lawan-1 antar teman.
class MessagesListScreen extends ConsumerStatefulWidget {
  const MessagesListScreen({super.key});

  @override
  ConsumerState<MessagesListScreen> createState() => _MessagesListScreenState();
}

class _MessagesListScreenState extends ConsumerState<MessagesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Conversation>> convsAsync = ref.watch(
      conversationsProvider,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const AppSubHeader(title: 'Pesan', compactTitle: true),
            Padding(
              padding: AppSpacing.screenHorizontal,
              child: AppTextField(
                controller: _searchController,
                hint: 'Cari percakapan',
                prefixIcon: const Icon(
                  LucideIcons.search,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                onChanged: (String value) => setState(() => _query = value),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(
                          LucideIcons.x,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.gapChip),
            Expanded(
              child: convsAsync.when(
                loading: () => ListView.builder(
                  padding: AppSpacing.screenPadding,
                  itemCount: 4,
                  itemBuilder: (BuildContext context, int index) =>
                      const Padding(
                    padding: AppSpacing.itemBottom,
                    child: ListTileSkeleton(),
                  ),
                ),
                error: (Object error, StackTrace stackTrace) => ErrorState(
                  message: error.toString(),
                  onRetry: () =>
                      ref.read(conversationsProvider.notifier).refresh(),
                ),
                data: (List<Conversation> conversations) {
                  final String q = _query.trim().toLowerCase();
                  final List<Conversation> filtered = q.isEmpty
                      ? conversations
                      : conversations
                          .where(
                            (Conversation c) =>
                                c.peerUsername.toLowerCase().contains(q) ||
                                c.lastMessage.toLowerCase().contains(q),
                          )
                          .toList(growable: false);

                  if (filtered.isEmpty) {
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () =>
                          ref.read(conversationsProvider.notifier).refresh(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: AppSpacing.screenPadding,
                        children: <Widget>[
                          const SizedBox(height: AppSpacing.xxl),
                          EmptyState(
                            icon: LucideIcons.messageSquare,
                            title: q.isEmpty
                                ? 'Belum ada percakapan'
                                : 'Percakapan tidak ditemukan',
                            message: q.isEmpty
                                ? 'Mulai chat dengan temanmu dari tab Teman atau profilnya.'
                                : 'Coba kata kunci username atau isi pesan lain.',
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () =>
                        ref.read(conversationsProvider.notifier).refresh(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: AppSpacing.screenPadding,
                      itemCount: filtered.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Conversation conv = filtered[index];
                        return Padding(
                          padding: AppSpacing.itemBottom,
                          child: _ConversationCard(
                            conversation: conv,
                            onTap: () => context.push(
                              '/chat/${conv.id}',
                              extra: conv,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({
    required this.conversation,
    required this.onTap,
  });

  final Conversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: BorderSide(color: AppColors.borderSoft, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardAll,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Row(
            children: <Widget>[
              AppAvatar(
                name: conversation.peerUsername,
                imageUrl: conversation.peerAvatarUrl,
                size: 38,
              ),
              const SizedBox(width: AppSpacing.gapRow),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '@${conversation.peerUsername}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleItem,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      conversation.lastMessage.isNotEmpty
                          ? conversation.lastMessage
                          : 'Belum ada pesan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.meta,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gapChip),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    AppDateUtils.formatRelative(conversation.lastMessageAt),
                    style: AppTextStyles.micro,
                  ),
                  if (conversation.unreadCount > 0) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    CountBadge(count: conversation.unreadCount),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
