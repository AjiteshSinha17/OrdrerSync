import 'package:flutter/material.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';

/// Styled low-contrast divider matching light and dark modes.
class AppDivider extends StatelessWidget {
  const AppDivider({
    super.key,
    this.height = 16,
    this.thickness = 1,
    this.indent = 0,
    this.endIndent = 0,
  });
  final double height;
  final double thickness;
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Divider(
      height: height,
      thickness: thickness,
      indent: indent,
      endIndent: endIndent,
      color: isDark
          ? Colors.white.withValues(alpha: 0.1)
          : AppColors.outlineVariantLight.withValues(alpha: 0.5),
    );
  }
}
