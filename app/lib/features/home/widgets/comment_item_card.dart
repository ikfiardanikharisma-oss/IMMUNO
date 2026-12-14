import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';

/// Kartu komentar pada Detail Postingan (Suka, Balas, dan Hapus milik sendiri).
class CommentItemCard extends StatelessWidget {
  const CommentItemCard({
    super.key,
    required this.comment,
    required this.isOwnComment,
    required this.onLikeTap,
    required this.onReplyTap,
    this.onDeleteTap,
  });

  final Comment comment;
  final bool isOwnComment;
  final VoidCallback onLikeTap;
  final VoidCallback onReplyTap;
  final VoidCallback? onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final String displayName = comment.isAnonymous
        ? (isOwnComment ? 'Anonim (Komentarmu)' : 'Anonim')
        : '@${comment.authorUsername}';

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.itemAll,
        border: Border.all(color: AppColors.borderSoft, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              AppAvatar(
                name: comment.authorUsername,
                imageUrl: comment.authorAvatarUrl,
                size: 32,
                isAnonymous: comment.isAnonymous,
              ),
              const SizedBox(width: AppSpacing.gapChip),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleItem,
                    ),
                    Text(
                      AppDateUtils.formatRelative(comment.createdAt),
                      style: AppTextStyles.micro,
                    ),
                  ],
                ),
              ),
              if (comment.kind == CommentKind.saran)
                const AppTag(label: 'Saran'),
              if (isOwnComment && onDeleteTap != null) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  onPressed: onDeleteTap,
                  tooltip: 'Hapus komentar',
                  icon: const Icon(
                    LucideIcons.trash2,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.gapChip),
          Text(comment.content, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.gapChip),
          Wrap(
            spacing: AppSpacing.gapSection,
            children: <Widget>[
              InkWell(
                onTap: onLikeTap,
                borderRadius: AppRadius.smallAll,
                child: Padding(
                  padding: AppSpacing.tagPadding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        LucideIcons.heart,
                        size: 14,
                        color: comment.isLiked
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        comment.likeCount > 0
                            ? 'Suka ${comment.likeCount}'
                            : 'Suka',
                        style: AppTextStyles.metaTabular.copyWith(
                          color: comment.isLiked
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: comment.isLiked
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: onReplyTap,
                borderRadius: AppRadius.smallAll,
                child: Padding(
                  padding: AppSpacing.tagPadding,
                  child: Text('Balas', style: AppTextStyles.meta),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
