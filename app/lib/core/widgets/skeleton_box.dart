import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Blok loading shimmer lembut berwarna primarySoft sesuai Bagian 6 DESIGN.md.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = AppRadius.smallAll,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final Color color = Color.lerp(
          AppColors.primarySoft,
          AppColors.primarySurface,
          _controller.value,
        )!;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: widget.borderRadius,
          ),
        );
      },
    );
  }
}

/// Skeleton pengganti PostCard saat state memuat.
class PostCardSkeleton extends StatelessWidget {
  const PostCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: AppColors.borderSoft, width: 1),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SkeletonBox(
                width: 38,
                height: 38,
                borderRadius: AppRadius.fullAll,
              ),
              SizedBox(width: AppSpacing.gapRow),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SkeletonBox(width: 120, height: 14),
                    SizedBox(height: AppSpacing.xs),
                    SkeletonBox(width: 160, height: 12),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.gapCard),
          SkeletonBox(width: 100, height: 22),
          SizedBox(height: AppSpacing.gapCard),
          SkeletonBox(height: 14),
          SizedBox(height: AppSpacing.sm),
          SkeletonBox(width: 240, height: 14),
          SizedBox(height: AppSpacing.gapCard),
          Row(
            children: <Widget>[
              SkeletonBox(
                width: 84,
                height: 36,
                borderRadius: AppRadius.cardAll,
              ),
              SizedBox(width: AppSpacing.gapChip),
              SkeletonBox(
                width: 96,
                height: 36,
                borderRadius: AppRadius.cardAll,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton pengganti AppListTile saat state memuat.
class ListTileSkeleton extends StatelessWidget {
  const ListTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.listTilePadding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.itemAll,
        border: Border.all(color: AppColors.borderSoft, width: 1),
      ),
      child: const Row(
        children: <Widget>[
          SkeletonBox(
            width: 38,
            height: 38,
            borderRadius: AppRadius.fullAll,
          ),
          SizedBox(width: AppSpacing.gapRow),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SkeletonBox(width: 140, height: 14),
                SizedBox(height: AppSpacing.xs),
                SkeletonBox(width: 200, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
