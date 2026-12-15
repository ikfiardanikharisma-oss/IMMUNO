import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_date_utils.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/posts_provider.dart';

/// Pembungkus PostCard yang menghubungkan Post ke feedProvider dan navigasi.
class FeedPostItem extends ConsumerWidget {
  const FeedPostItem({
    super.key,
    required this.post,
    this.enableOpenDetail = true,
    this.trailing,
    this.onHugTap,
    this.onSpiritTap,
  });

  final Post post;
  final bool enableOpenDetail;
  final Widget? trailing;
  final Future<void> Function()? onHugTap;
  final Future<void> Function()? onSpiritTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PostMedia? primaryMedia =
        post.media.isNotEmpty ? post.media.first : null;

    return PostCard(
      authorUsername: post.authorUsername,
      authorAvatarUrl: post.authorAvatarUrl,
      roomName: post.roomName,
      timeLabel: AppDateUtils.formatRelative(post.createdAt),
      content: post.content,
      isDidengar: post.kind == PostKind.didengar,
      isAnonymous: post.isAnonymous,
      isOwnPost: post.isOwnPost,
      isPinned: post.isPinned,
      mediaLabel: primaryMedia?.label,
      mediaUrl: primaryMedia?.url,
      isVideo: primaryMedia?.type == PostMediaType.video,
      videoDuration: primaryMedia?.formattedDuration,
      hugCount: post.hugCount,
      hasHugged: post.hasHugged,
      spiritCount: post.spiritCount,
      hasSpirited: post.hasSpirited,
      commentCount: post.commentCount,
      isBookmarked: post.isBookmarked,
      trailing: trailing,
      onTap: enableOpenDetail ? () => context.push('/post/${post.id}') : null,
      onCommentTap:
          enableOpenDetail ? () => context.push('/post/${post.id}') : null,
      onAuthorTap: (!post.isAnonymous && post.authorId.isNotEmpty)
          ? () => context.push('/pengguna/${post.authorId}')
          : null,
      onHugTap: () async {
        try {
          if (onHugTap != null) {
            await onHugTap!();
          } else {
            await ref
                .read(feedProvider.notifier)
                .toggleHug(post.id, currentPost: post);
          }
        } catch (error) {
          if (!context.mounted) return;
          showAppSnackBar(context, error.toString());
        }
      },
      onSpiritTap: () async {
        try {
          if (onSpiritTap != null) {
            await onSpiritTap!();
          } else {
            await ref
                .read(feedProvider.notifier)
                .toggleSpirit(post.id, currentPost: post);
          }
        } catch (error) {
          if (!context.mounted) return;
          showAppSnackBar(context, error.toString());
        }
      },
      onBookmarkTap: () async {
        try {
          await ref
              .read(feedProvider.notifier)
              .toggleBookmark(post.id, currentPost: post);
          if (!context.mounted) return;
          showAppSnackBar(
            context,
            post.isBookmarked
                ? 'Dihapus dari tersimpan'
                : 'Disimpan ke daftar tersimpan',
          );
        } catch (error) {
          if (!context.mounted) return;
          showAppSnackBar(context, error.toString());
        }
      },
    );
  }
}
