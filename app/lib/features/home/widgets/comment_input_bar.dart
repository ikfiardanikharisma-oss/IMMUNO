import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';

/// Kolom input komentar lengket di bagian bawah Detail Postingan.
class CommentInputBar extends StatelessWidget {
  const CommentInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.isSending,
    required this.onSend,
    this.showKindSelector = false,
    this.selectedKind = CommentKind.saran,
    this.onKindChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final bool isSending;
  final VoidCallback onSend;
  final bool showKindSelector;
  final CommentKind selectedKind;
  final ValueChanged<CommentKind>? onKindChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.screenPadding,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.borderSoft, width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (showKindSelector) ...<Widget>[
            Row(
              children: <Widget>[
                AppChip(
                  label: 'Saran',
                  isSelected: selectedKind == CommentKind.saran,
                  onTap: () => onKindChanged?.call(CommentKind.saran),
                ),
                const SizedBox(width: AppSpacing.gapChip),
                AppChip(
                  label: 'Dukungan',
                  isSelected: selectedKind == CommentKind.dukungan,
                  onTap: () => onKindChanged?.call(CommentKind.dukungan),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gapChip),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: AppConstants.commentMaxChars,
                  style: AppTextStyles.body,
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration(
                    hintText: hint,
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
                width: 44,
                height: 44,
                child: Material(
                  color: AppColors.primary,
                  borderRadius: AppRadius.controlAll,
                  child: InkWell(
                    onTap: isSending ? null : onSend,
                    borderRadius: AppRadius.controlAll,
                    child: Center(
                      child: isSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.onPrimary,
                                ),
                              ),
                            )
                          : const Icon(
                              LucideIcons.send,
                              size: 18,
                              color: AppColors.onPrimary,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
