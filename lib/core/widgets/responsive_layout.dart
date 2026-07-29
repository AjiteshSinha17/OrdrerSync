import 'package:flutter/material.dart';

/// Screen size breakpoints following Material 3 design guidelines.
class ResponsiveBreakpoints {
  ResponsiveBreakpoints._();

  static const double phoneMax = 599;
  static const double tabletSmallMax = 899;
}

/// Utility for building adaptive UI across Phone, Tablet, and Desktop screens.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    required this.phone,
    super.key,
    this.tablet,
    this.desktop,
  });
  final Widget phone;
  final Widget? tablet;
  final Widget? desktop;

  static bool isPhone(BuildContext context) =>
      MediaQuery.of(context).size.width <= ResponsiveBreakpoints.phoneMax;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width > ResponsiveBreakpoints.phoneMax &&
        width <= ResponsiveBreakpoints.tabletSmallMax;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width > ResponsiveBreakpoints.tabletSmallMax;

  static int gridCrossAxisCount(BuildContext context, {int base = 1}) {
    final width = MediaQuery.of(context).size.width;
    if (width > ResponsiveBreakpoints.tabletSmallMax) {
      return base * 3;
    } else if (width > ResponsiveBreakpoints.phoneMax) {
      return base * 2;
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > ResponsiveBreakpoints.tabletSmallMax) {
          return desktop ?? tablet ?? phone;
        }
        if (constraints.maxWidth > ResponsiveBreakpoints.phoneMax) {
          return tablet ?? phone;
        }
        return phone;
      },
    );
  }
}
