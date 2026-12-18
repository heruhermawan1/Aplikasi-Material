import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum MKButtonType { primary, secondary, outline, ghost, danger }

enum MKButtonSize { large, medium, small }

class MKButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final MKButtonType type;
  final MKButtonSize size;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool isLoading;
  final bool isFullWidth;

  const MKButton({
    super.key,
    required this.label,
    this.onPressed,
    this.type = MKButtonType.primary,
    this.size = MKButtonSize.large,
    this.prefixIcon,
    this.suffixIcon,
    this.isLoading = false,
    this.isFullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final height = size == MKButtonSize.large
        ? 52.0
        : size == MKButtonSize.medium
        ? 44.0
        : 36.0;
    final fontSize = size == MKButtonSize.large
        ? 16.0
        : size == MKButtonSize.medium
        ? 14.0
        : 13.0;

    Color bgColor;
    Color textColor;
    BorderSide border;

    switch (type) {
      case MKButtonType.primary:
        bgColor = AppColors.primary;
        textColor = Colors.white;
        border = BorderSide.none;
        break;
      case MKButtonType.secondary:
        bgColor = AppColors.secondary;
        textColor = Colors.white;
        border = BorderSide.none;
        break;
      case MKButtonType.outline:
        bgColor = Colors.transparent;
        textColor = AppColors.primary;
        border = const BorderSide(color: AppColors.primary, width: 1.5);
        break;
      case MKButtonType.ghost:
        bgColor = AppColors.primarySurface;
        textColor = AppColors.primary;
        border = BorderSide.none;
        break;
      case MKButtonType.danger:
        bgColor = AppColors.error;
        textColor = Colors.white;
        border = BorderSide.none;
        break;
    }

    final child = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          )
        : Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (prefixIcon != null) ...[
                prefixIcon!,
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: AppTextStyles.buttonMedium.copyWith(
                  fontSize: fontSize,
                  color: textColor,
                ),
              ),
              if (suffixIcon != null) ...[
                const SizedBox(width: 8),
                suffixIcon!,
              ],
            ],
          );

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: border,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: size == MKButtonSize.small ? 12 : 16,
          ),
        ),
        child: child,
      ),
    );
  }
}
