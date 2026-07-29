import 'package:flutter/material.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/widgets/glass_card.dart';

/// Reusable Metadata Item Card for About Screen.
class AboutCard extends StatelessWidget {
  const AboutCard({
    required this.label,
    required this.value,
    required this.isDark,
    super.key,
    this.icon,
  });
  final String label;
  final String value;
  final IconData? icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: 14,
        opacity: isDark ? 0.1 : 0.55,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: isDark
                        ? AppColors.outlineVariantLight
                        : AppColors.outlineLight,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.outlineVariantLight
                        : AppColors.outlineLight,
                  ),
                ),
              ],
            ),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textLight,
                  fontFamily: 'monospace',
                ),
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
