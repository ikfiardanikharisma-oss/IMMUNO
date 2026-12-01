import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Tombol utama Immuno (tinggi min 44, radius 14, tanpa bayangan).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !isLoading;
    final Color bgColor = enabled
        ? AppColors.primary
        : AppColors.primary.withValues(alpha: 0.4);

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Material(
          color: bgColor,
          borderRadius: AppRadius.controlAll,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: AppRadius.controlAll,
            splashColor: AppColors.onPrimary.withValues(alpha: 0.16),
            child: Padding(
              padding: AppSpacing.buttonPadding,
              child: Center(
                widthFactor: fullWidth ? null : 1,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.onPrimary,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          if (icon != null) ...<Widget>[
                            Icon(icon, size: 18, color: AppColors.onPrimary),
                            const SizedBox(width: AppSpacing.gapChip),
                          ],
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.button,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol sekunder (latar putih, border 1 primary, teks primary).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return _OutlinedActionButton(
      label: label,
      color: AppColors.primary,
      onPressed: onPressed,
      isLoading: isLoading,
      fullWidth: fullWidth,
      icon: icon,
    );
  }
}

/// Tombol destruktif (latar putih, border 1 danger, teks danger).
class DangerButton extends StatelessWidget {
  const DangerButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return _OutlinedActionButton(
      label: label,
      color: AppColors.danger,
      onPressed: onPressed,
      isLoading: isLoading,
      fullWidth: fullWidth,
      icon: icon,
    );
  }
}

class _OutlinedActionButton extends StatelessWidget {
  const _OutlinedActionButton({
    required this.label,
    required this.color,
    this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
    this.icon,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !isLoading;
    final Color effectiveColor = enabled ? color : color.withValues(alpha: 0.4);

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.controlAll,
            side: BorderSide(color: effectiveColor, width: 1),
          ),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: AppRadius.controlAll,
            splashColor: AppColors.primarySoft,
            child: Padding(
              padding: AppSpacing.buttonPadding,
              child: Center(
                widthFactor: fullWidth ? null : 1,
                child: isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            effectiveColor,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          if (icon != null) ...<Widget>[
                            Icon(icon, size: 18, color: effectiveColor),
                            const SizedBox(width: AppSpacing.gapChip),
                          ],
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.button.copyWith(
                                color: effectiveColor,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
