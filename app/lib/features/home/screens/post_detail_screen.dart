import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/post_detail_provider.dart';
import '../../../providers/posts_provider.dart';
import '../../../providers/session_provider.dart';
import '../widgets/comment_input_bar.dart';
import '../widgets/comment_item_card.dart';
import '../widgets/feed_post_item.dart';

/// Layar Detail Postingan (/post/:id) sesuai aturan D-04.
class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocus = FocusNode();
  final ScrollController _scrollController = ScrollController();
  CommentKind _selectedKind = CommentKind.saran;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _commentController.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 200) {
      ref.read(postCommentsProvider(widget.postId).notifier).loadMore().catchError((
        Object _,
      ) {});
    }
  }

  Future<void> _sendComment(Post post) async {
    final String text = _commentController.text.trim();
    if (text.isEmpty) {
      showAppSnackBar(context, 'Tulis pesanmu dulu ya.');
      return;
    }
    if (text.length > AppConstants.commentMaxChars) {
      showAppSnackBar(
        context,
        'Maksimal ${AppConstants.commentMaxChars} karakter ya.',
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final CommentKind kind = post.kind == PostKind.didengar
          ? CommentKind.dukungan
          : _selectedKind;
      await ref
          .read(postCommentsProvider(widget.postId).notifier)
          .addComment(kind: kind, content: text);
      if (!mounted) return;
      _commentController.clear();
      _commentFocus.unfocus();
      setState(() => _isSending = false);
      showAppSnackBar(
        context,
        kind == CommentKind.dukungan
            ? 'Dukunganmu terkirim'
            : 'Saranmu terkirim',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSending = false);
      showAppSnackBar(context, error.toString());
    }
  }

  void _replyTo(Comment comment) {
    if (comment.isAnonymous) {
      _commentFocus.requestFocus();
      return;
    }
    final String prefix = '@${comment.authorUsername} ';
    _commentController.text = prefix;
    _commentController.selection = TextSelection.fromPosition(
      TextPosition(offset: prefix.length),
    );
    _commentFocus.requestFocus();
  }

  Future<void> _toggleCommentLike(String commentId) async {
    try {
      await ref
          .read(postCommentsProvider(widget.postId).notifier)
          .toggleLike(commentId);
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    }
  }

  Future<void> _deleteOwnPost(Post post) async {
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: 'Hapus postingan?',
      message: 'Postingan ini akan dihapus dari daftar cerita.',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(feedProvider.notifier).deletePost(post.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Postingan dihapus');
      context.pop();
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    }
  }

  Future<void> _deleteComment(Comment comment) async {
    final bool confirmed = await ConfirmDialog.show(
      context,
      title: 'Hapus komentar?',
      message: 'Komentar ini akan dihapus secara permanen.',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref
          .read(postCommentsProvider(widget.postId).notifier)
          .deleteComment(comment.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Komentar dihapus');
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Post?> postAsync = ref.watch(
      postDetailProvider(widget.postId),
    );
    final AsyncValue<CommentsState> commentsAsync = ref.watch(
      postCommentsProvider(widget.postId),
    );
    final String currentUserId =
        ref.watch(sessionProvider).value?.id ?? 'u_kupu';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppSubHeader(
              title: 'Cerita',
              compactTitle: true,
              trailing: TextButton(
                onPressed: () =>
                    context.push('/laporkan?type=POST&id=${widget.postId}'),
                child: Text(
                  'Laporkan',
                  style: AppTextStyles.label.copyWith(color: AppColors.primary),
                ),
              ),
            ),
            Expanded(
              child: postAsync.when(
                loading: () => ListView(
                  padding: AppSpacing.screenPadding,
                  children: const <Widget>[
                    PostCardSkeleton(),
                    SizedBox(height: AppSpacing.gapSection),
                    ListTileSkeleton(),
                  ],
                ),
                error: (Object error, StackTrace stackTrace) => ErrorState(
                  message: error.toString(),
                  onRetry: () => ref
                      .read(postDetailProvider(widget.postId).notifier)
                      .refresh(),
                ),
                data: (Post? post) {
                  if (post == null) {
                    return EmptyState(
                      icon: LucideIcons.messageSquare,
                      title: 'Cerita tidak ditemukan',
                      message: 'Cerita ini mungkin sudah dihapus atau privat.',
                      actionLabel: 'Kembali',
                      onAction: () => context.pop(),
                    );
                  }

                  final bool isDidengar = post.kind == PostKind.didengar;
                  final List<Comment> comments =
                      commentsAsync.value?.items ?? const <Comment>[];
                  final int count = post.commentCount > comments.length
                      ? post.commentCount
                      : comments.length;
                  final String sectionTitle =
                      isDidengar ? 'Dukungan ($count)' : 'Saran ($count)';

                  return Column(
                    children: <Widget>[
                      Expanded(
                        child: ListView(
                          controller: _scrollController,
                          padding: AppSpacing.screenPadding,
                          children: <Widget>[
                            FeedPostItem(
                              post: post,
                              enableOpenDetail: false,
                              trailing: post.isOwnPost
                                  ? IconButton(
                                      onPressed: () => _deleteOwnPost(post),
                                      tooltip: 'Hapus postingan',
                                      icon: const Icon(
                                        LucideIcons.trash2,
                                        size: 20,
                                        color: AppColors.textMuted,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.cardPad),
                            Text(sectionTitle, style: AppTextStyles.h3),
                            if (isDidengar) ...<Widget>[
                              const SizedBox(height: AppSpacing.gapChip),
                              Container(
                                padding: AppSpacing.optionPadding,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySurface,
                                  borderRadius: AppRadius.controlAll,
                                  border: Border.all(
                                    color: AppColors.borderSoft,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  'Komentar saran dinonaktifkan karena postingan ini meminta didengar.',
                                  style: AppTextStyles.meta.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.gapSection),
                            commentsAsync.when(
                              loading: () => const Column(
                                children: <Widget>[
                                  ListTileSkeleton(),
                                  SizedBox(height: AppSpacing.gapChip),
                                  ListTileSkeleton(),
                                ],
                              ),
                              error: (Object err, StackTrace st) => ErrorState(
                                message: err.toString(),
                                onRetry: () => ref
                                    .read(
                                      postCommentsProvider(
                                        widget.postId,
                                      ).notifier,
                                    )
                                    .refresh(),
                              ),
                              data: (CommentsState commentsState) {
                                final List<Comment> list = commentsState.items;
                                if (list.isEmpty) {
                                  return EmptyState(
                                    title: isDidengar
                                        ? 'Belum ada dukungan'
                                        : 'Belum ada saran',
                                    message: isDidengar
                                        ? 'Jadilah yang pertama mengirim kata hangat.'
                                        : 'Bagikan pengalamanmu yang relevan dengan hangat.',
                                  );
                                }
                                return Column(
                                  children: <Widget>[
                                    ...list.map((Comment comment) {
                                      return Padding(
                                        padding: AppSpacing.itemBottom,
                                        child: CommentItemCard(
                                          comment: comment,
                                          isOwnComment: comment.isOwnComment ||
                                              comment.authorId == currentUserId,
                                          onLikeTap: () =>
                                              _toggleCommentLike(comment.id),
                                          onReplyTap: () => _replyTo(comment),
                                          onDeleteTap: () =>
                                              _deleteComment(comment),
                                        ),
                                      );
                                    }),
                                    if (commentsState.isLoadingMore)
                                      const Padding(
                                        padding: AppSpacing.itemBottom,
                                        child: ListTileSkeleton(),
                                      )
                                    else if (commentsState.hasMore)
                                      SecondaryButton(
                                        label: 'Muat komentar lainnya',
                                        onPressed: () => ref
                                            .read(
                                              postCommentsProvider(
                                                widget.postId,
                                              ).notifier,
                                            )
                                            .loadMore(),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      CommentInputBar(
                        controller: _commentController,
                        focusNode: _commentFocus,
                        hint: isDidengar || _selectedKind == CommentKind.dukungan
                            ? 'Kirim dukungan...'
                            : 'Tulis saran...',
                        showKindSelector: !isDidengar,
                        selectedKind: _selectedKind,
                        onKindChanged: (CommentKind kind) =>
                            setState(() => _selectedKind = kind),
                        isSending: _isSending,
                        onSend: () => _sendComment(post),
                      ),
                    ],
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
