import 'package:flutter/material.dart';

/// Context extensions for cleaner UI code.
extension BuildContextExt on BuildContext {
  /// Easy access to theme data.
  ThemeData get theme => Theme.of(this);

  /// Easy access to color scheme.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Easy access to text theme.
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Checks if the app is currently in dark mode.
  bool get isDarkMode => theme.brightness == Brightness.dark;

  /// Easy screen width.
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Easy screen height.
  double get screenHeight => MediaQuery.of(this).size.height;
}

/// String extensions.
extension StringExt on String {
  /// Capitalize first letter of string.
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
