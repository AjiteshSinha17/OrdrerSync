import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';

/// Enterprise primary action button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.text,
    super.key,
    this.onPressed,
    this.isLoading = false,
    this.icon,
  });
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Semantics(
      button: true,
      enabled: onPressed != null && !isLoading,
      child: Container(
        height: 56,
        decoration: onPressed != null && !isLoading
            ? AppTheme.neumorphicBox(
                borderRadius: AppTheme.radiusLarge,
                isDark: isDark,
                customColor: AppColors.primary,
              )
            : null,
        child: ElevatedButton(
          onPressed: onPressed != null && !isLoading
              ? () {
                  HapticFeedback.lightImpact();
                  onPressed?.call();
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: isDark
                ? AppColors.cardDark.withValues(alpha: 0.3)
                : AppColors.outlineVariantLight.withValues(alpha: 0.4),
            disabledForegroundColor: isDark
                ? Colors.white30
                : AppColors.outlineLight.withValues(alpha: 0.5),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(text),
                  ],
                ),
        ),
      ),
    );
  }
}
