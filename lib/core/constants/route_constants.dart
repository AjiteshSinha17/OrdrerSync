/// Routing path constants for navigation.
class RouteConstants {
  RouteConstants._();

  /// Splash screen route.
  static const String splashPath = '/';

  /// Dashboard screen route.
  static const String dashboardPath = '/dashboard';

  /// Order details screen route.
  static const String orderDetailsPath = '/order/:id';

  /// Update order status screen route.
  static const String updateStatusPath = '/order/:id/update';

  /// Profile / Employee Hub screen route.
  static const String profilePath = '/profile';

  /// Employee Profile details sub-route.
  static const String profileDetailsPath = '/profile/details';

  /// Application Settings sub-route.
  static const String settingsPath = '/profile/settings';

  /// Synchronization Center sub-route.
  static const String syncCenterPath = '/profile/sync';

  /// Developer Tools sub-route.
  static const String developerToolsPath = '/profile/developer';

  /// Activity Notification Center sub-route.
  static const String notificationsPath = '/profile/notifications';

  /// About Screen sub-route.
  static const String aboutPath = '/profile/about';

  /// Sync Queue debugger route.
  static const String queuePath = '/queue';

  /// Conflict Resolution Center route.
  static const String conflictPath = '/conflict';

  /// Analytics route.
  static const String analyticsPath = '/analytics';
}
