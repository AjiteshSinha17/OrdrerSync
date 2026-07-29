import 'package:flutter/material.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';

/// Card container styled with neumorphic depth shadows.
class NeumorphicCard extends StatelessWidget {
  const NeumorphicCard({
    required this.child,
    super.key,
    this.borderRadius,
    this.isConcave = false,
    this.customColor,
    this.padding,
    this.margin,
  });
  final Widget child;
  final double? borderRadius;
  final bool isConcave;
  final Color? customColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final r = borderRadius ?? AppTheme.radiusLarge;

    return Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: AppTheme.neumorphicBox(
        borderRadius: r,
        isDark: isDark,
        isConcave: isConcave,
        customColor: customColor,
      ),
      child: child,
    );
  }
}
