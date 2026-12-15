import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Pratinjau foto/video pada PostCard & Detail Event (Bagian 6 DESIGN.md).
class MediaPreview extends StatelessWidget {
  const MediaPreview({
    super.key,
    this.label = 'Foto',
    this.isVideo = false,
    this.durationLabel,
    this.imageUrl,
    this.height = 170,
    this.onTap,
  });

  final String label;
  final bool isVideo;
  final String? durationLabel;
  final String? imageUrl;
  final double height;
  final VoidCallback? onTap;

  Widget _labelRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(LucideIcons.image, size: 18, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: AppTextStyles.label.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImage =
        !isVideo && imageUrl != null && imageUrl!.isNotEmpty;

    return Material(
      color: Colors.transparent,
      borderRadius: AppRadius.controlAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.controlAll,
        child: Ink(
          height: height,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: AppColors.mediaGradient,
            borderRadius: AppRadius.controlAll,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              if (hasImage)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: AppRadius.controlAll,
                    child: Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (BuildContext c, Object e, StackTrace? s) =>
                          Center(child: _labelRow()),
                    ),
                  ),
                )
              else if (!isVideo)
                _labelRow(),
              if (isVideo)
                Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    color: AppColors.scrim,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.play,
                    size: 20,
                    color: AppColors.onPrimary,
                  ),
                ),
              if (isVideo && durationLabel != null)
                Positioned(
                  right: AppSpacing.gapCard,
                  bottom: AppSpacing.gapChip,
                  child: Container(
                    padding: AppSpacing.tagPadding,
                    decoration: const BoxDecoration(
                      color: AppColors.scrim,
                      borderRadius: AppRadius.smallAll,
                    ),
                    child: Text(
                      durationLabel!,
                      style: AppTextStyles.tag.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thumbnail media 84x84 dengan tombol hapus 22 bulat di pojok kanan atas.
class MediaThumb extends StatelessWidget {
  const MediaThumb({
    super.key,
    this.label = 'Foto',
    this.isVideo = false,
    this.onRemove,
  });

  final String label;
  final bool isVideo;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        children: <Widget>[
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              gradient: AppColors.mediaGradient,
              borderRadius: AppRadius.smallAll,
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  isVideo ? LucideIcons.play : LucideIcons.image,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.tag.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          if (onRemove != null)
            Positioned(
              top: AppSpacing.xs,
              right: AppSpacing.xs,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: AppColors.scrim,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.x,
                    size: 13,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grid media 3 kolom (jarak 6 dp, rasio 1:1, radius 10) untuk tab Media.
class MediaGrid extends StatelessWidget {
  const MediaGrid({
    super.key,
    required this.labels,
    this.onItemTap,
  });

  final List<String> labels;
  final ValueChanged<int>? onItemTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: labels.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: AppSpacing.gridGap,
        mainAxisSpacing: AppSpacing.gridGap,
        childAspectRatio: 1,
      ),
      itemBuilder: (BuildContext context, int index) {
        return Material(
          color: Colors.transparent,
          borderRadius: AppRadius.gridAll,
          child: InkWell(
            onTap: onItemTap == null ? null : () => onItemTap!(index),
            borderRadius: AppRadius.gridAll,
            child: Ink(
              decoration: const BoxDecoration(
                gradient: AppColors.mediaGradient,
                borderRadius: AppRadius.gridAll,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.gapChip),
                  child: Text(
                    labels[index],
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tagBold.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
