import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_avatar.dart';
import 'app_tag.dart';
import 'media_widgets.dart';
import 'reaction_button.dart';

/// Kartu postingan Immuno sesuai Bagian 6 `DESIGN.md` & aturan D-01..D-04.
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.authorUsername,
    this.authorAvatarUrl,
    required this.roomName,
    required this.timeLabel,
    required this.content,
    required this.isDidengar,
    this.isAnonymous = false,
    this.isOwnPost = false,
    this.isPinned = false,
    this.showRoomName = true,
    this.mediaLabel,
    this.isVideo = false,
    this.videoDuration,
    required this.hugCount,
    this.hasHugged = false,
    required this.spiritCount,
    this.hasSpirited = false,
    required this.commentCount,
    this.isBookmarked = false,
    this.onTap,
    this.onAuthorTap,
    this.onHugTap,
    this.onSpiritTap,
    this.onCommentTap,
    this.onBookmarkTap,
    this.trailing,
  });

  final String authorUsername;
  final String? authorAvatarUrl;
  final String roomName;
  final String timeLabel;
  final String content;
  final bool isDidengar;
  final bool isAnonymous;
  final bool isOwnPost;
  final bool isPinned;
  final bool showRoomName;
  final String? mediaLabel;
  final bool isVideo;
  final String? videoDuration;
  final int hugCount;
  final bool hasHugged;
  final int spiritCount;
  final bool hasSpirited;
  final int commentCount;
  final bool isBookmarked;
  final VoidCallback? onTap;
  final VoidCallback? onAuthorTap;
  final VoidCallback? onHugTap;
  final VoidCallback? onSpiritTap;
  final VoidCallback? onCommentTap;
  final VoidCallback? onBookmarkTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final String displayName = isAnonymous
        ? (isOwnPost ? 'Anonim (Ceritamu)' : 'Anonim')
        : '@$authorUsername';
    final String metaText = showRoomName ? '$roomName · $timeLabel' : timeLabel;

    return Material(
      color: isPinned ? AppColors.primarySurface : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: BorderSide(color: AppColors.borderSoft, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardAll,
        splashColor: AppColors.primarySoft,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  GestureDetector(
                    onTap: isAnonymous ? null : onAuthorTap,
                    child: AppAvatar(
                      name: displayName,
                      imageUrl: authorAvatarUrl,
                      isAnonymous: isAnonymous,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gapRow),
                  Expanded(
                    child: GestureDetector(
                      onTap: isAnonymous ? null : onAuthorTap,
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
                            metaText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.meta,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (trailing != null)
                    trailing!
                  else if (onBookmarkTap != null)
                    IconButton(
                      onPressed: onBookmarkTap,
                      tooltip: isBookmarked ? 'Hapus tersimpan' : 'Simpan',
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 20,
                        color: isBookmarked
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.gapCard),
              Wrap(
                spacing: AppSpacing.gapChip,
                runSpacing: AppSpacing.gapChip,
                children: <Widget>[
                  if (isPinned) const AppTag(label: 'Disematkan'),
                  if (isDidengar)
                    const AppTag.didengar()
                  else
                    const AppTag.saran(),
                ],
              ),
              const SizedBox(height: AppSpacing.gapCard),
              Text(content, style: AppTextStyles.body),
              if (mediaLabel != null && mediaLabel!.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.gapCard),
                MediaPreview(
                  label: mediaLabel!,
                  isVideo: isVideo,
                  durationLabel: videoDuration,
                  onTap: onTap,
                ),
              ],
              const SizedBox(height: AppSpacing.gapCard),
              Wrap(
                spacing: AppSpacing.gapChip,
                runSpacing: AppSpacing.gapChip,
                children: <Widget>[
                  ReactionButton(
                    label: 'Peluk',
                    count: hugCount,
                    isActive: hasHugged,
                    onTap: onHugTap,
                  ),
                  if (isDidengar) ...<Widget>[
                    ReactionButton(
                      label: 'Semangat',
                      count: spiritCount,
                      isActive: hasSpirited,
                      onTap: onSpiritTap,
                    ),
                    ReactionButton(
                      label: 'Komentar',
                      count: commentCount,
                      icon: LucideIcons.messageSquare,
                      onTap: onCommentTap ?? onTap,
                    ),
                  ] else
                    ReactionButton(
                      label: 'Saran',
                      count: commentCount,
                      icon: LucideIcons.messageSquare,
                      onTap: onCommentTap ?? onTap,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
