import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Bubble pesan chat (teks dan foto) sesuai Bagian 6 `DESIGN.md`.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    this.text,
    this.photoLabel,
    required this.isSelf,
    this.timeLabel,
  });

  final String? text;
  final String? photoLabel;
  final bool isSelf;
  final String? timeLabel;

  @override
  Widget build(BuildContext context) {
    final double maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.78;
    final bool isPhotoOnly = photoLabel != null && (text == null || text!.isEmpty);

    return Align(
      alignment: isSelf ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Column(
          crossAxisAlignment: isSelf
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: isPhotoOnly
                  ? AppSpacing.bubblePhotoPadding
                  : AppSpacing.bubblePadding,
              decoration: BoxDecoration(
                color: isSelf ? AppColors.primary : AppColors.surface,
                borderRadius: isSelf
                    ? AppRadius.bubbleSelf
                    : AppRadius.bubbleOther,
                border: isSelf
                    ? null
                    : Border.all(color: AppColors.borderSoft, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (photoLabel != null)
                    Container(
                      width: 190,
                      height: 120,
                      decoration: const BoxDecoration(
                        gradient: AppColors.mediaGradient,
                        borderRadius: AppRadius.controlAll,
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            LucideIcons.image,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              photoLabel!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.tagBold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (photoLabel != null &&
                      text != null &&
                      text!.isNotEmpty)
                    const SizedBox(height: AppSpacing.gapChip),
                  if (text != null && text!.isNotEmpty)
                    Text(
                      text!,
                      style: AppTextStyles.bodyBubble.copyWith(
                        color: isSelf
                            ? AppColors.onPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                ],
              ),
            ),
            if (timeLabel != null && timeLabel!.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Text(
                timeLabel!,
                style: AppTextStyles.micro.copyWith(color: AppColors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
