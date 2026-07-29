import 'package:flutter/material.dart';
import 'package:test_app/core/theme/app_theme.dart';

/// Reusable section header with uppercase title and accent pill indicator.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    required this.isDark,
    super.key,
    this.trailing,
  });
  final String title;
  final bool isDark;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4, right: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: isDark
                      ? AppColors.outlineVariantLight
                      : AppColors.outlineLight,
                  fontFamily: 'Plus Jakarta Sans',
                ),
              ),
            ],
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
