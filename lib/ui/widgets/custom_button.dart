import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

enum ButtonVariant { primary, secondary, outline, danger }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final double? width;
  final double height;
  final double borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.width,
    this.height = 48,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    Color getBackgroundColor() {
      if (onPressed == null) return Colors.grey.shade300;
      switch (variant) {
        case ButtonVariant.primary:
          return AppColors.primary;
        case ButtonVariant.secondary:
          return AppColors.primarySubtle;
        case ButtonVariant.outline:
          return Colors.transparent;
        case ButtonVariant.danger:
          return AppColors.error;
      }
    }

    Color getForegroundColor() {
      if (onPressed == null) return Colors.grey.shade500;
      switch (variant) {
        case ButtonVariant.primary:
        case ButtonVariant.danger:
          return Colors.white;
        case ButtonVariant.secondary:
          return AppColors.primary;
        case ButtonVariant.outline:
          return AppColors.primary;
      }
    }

    BorderSide? getBorderSide() {
      if (variant == ButtonVariant.outline) {
        return BorderSide(
          color: onPressed == null ? Colors.grey.shade300 : AppColors.primary,
          width: 1.5,
        );
      }
      return null;
    }

    final child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(getForegroundColor()),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: getForegroundColor()),
                const SizedBox(width: 8),
              ],
              Text(
                text,
                style: TextStyle(
                  color: getForegroundColor(),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: getBackgroundColor(),
          foregroundColor: getForegroundColor(),
          elevation: 0,
          side: getBorderSide(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: child,
      ),
    );
  }
}
