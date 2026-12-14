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
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.primarySoft,
        child: Container(
          padding: AppSpacing.cardPadding,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.borderSoft, width: 1),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GestureDetector(
                onTap: isAnonymous ? null : onAuthorTap,
                child: AppAvatar(
                  name: displayName,
                  imageUrl: authorAvatarUrl,
                  size: 40,
                  isAnonymous: isAnonymous,
                ),
              ),
              const SizedBox(width: AppSpacing.gapRow),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: GestureDetector(
                            onTap: isAnonymous ? null : onAuthorTap,
                            child: Text.rich(
                              TextSpan(
                                children: <InlineSpan>[
                                  TextSpan(
                                    text: displayName,
                                    style: AppTextStyles.titleItem,
                                  ),
                                  TextSpan(
                                    text: ' · $metaText',
                                    style: AppTextStyles.meta,
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (trailing != null) trailing!,
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      isPinned
                          ? 'Disematkan · ${isDidengar ? 'Butuh Didengar' : 'Butuh Saran'}'
                          : (isDidengar ? 'Butuh Didengar' : 'Butuh Saran'),
                      style: AppTextStyles.micro.copyWith(
                        color: isDidengar
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(content, style: AppTextStyles.body),
                    if (mediaLabel != null &&
                        mediaLabel!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.gapCard),
                      MediaPreview(
                        label: mediaLabel!,
                        isVideo: isVideo,
                        durationLabel: videoDuration,
                        onTap: onTap,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.gapCard),
                    Row(
                      children: <Widget>[
                        _FlatActionItem(
                          icon: hasHugged
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          label: 'Peluk',
                          count: hugCount,
                          isActive: hasHugged,
                          onTap: onHugTap,
                        ),
                        const SizedBox(width: AppSpacing.gapSection),
                        if (isDidengar) ...<Widget>[
                          _FlatActionItem(
                            icon: hasSpirited
                                ? Icons.auto_awesome_rounded
                                : Icons.auto_awesome_outlined,
                            label: 'Semangat',
                            count: spiritCount,
                            isActive: hasSpirited,
                            onTap: onSpiritTap,
                          ),
                          const SizedBox(width: AppSpacing.gapSection),
                          _FlatActionItem(
                            icon: LucideIcons.messageSquare,
                            label: 'Komentar',
                            count: commentCount,
                            onTap: onCommentTap ?? onTap,
                          ),
                        ] else
                          _FlatActionItem(
                            icon: LucideIcons.messageSquare,
                            label: 'Saran',
                            count: commentCount,
                            onTap: onCommentTap ?? onTap,
                          ),
                        const Spacer(),
                        if (onBookmarkTap != null)
                          InkWell(
                            onTap: onBookmarkTap,
                            borderRadius: AppRadius.smallAll,
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xs),
                              child: Icon(
                                isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 20,
                                color: isBookmarked
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlatActionItem extends StatelessWidget {
  const _FlatActionItem({
    required this.icon,
    required this.label,
    required this.count,
    this.isActive = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = isActive ? AppColors.primary : AppColors.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.smallAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.xs,
          horizontal: AppSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '$label $count',
              style: AppTextStyles.metaTabular.copyWith(
                color: color,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
