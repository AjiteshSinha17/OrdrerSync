/// Storage keys and Hive box names.
class StorageConstants {
  StorageConstants._();

  /// Hive box name for caching orders.
  static const String boxOrders = 'orders';

  /// Hive box name for pending offline synchronization queue.
  static const String boxPendingQueue = 'pending_queue';

  /// Hive box name for local settings.
  static const String boxSettings = 'settings';

  /// Hive box name for general cache data.
  static const String boxCache = 'cache';

  /// Hive box name for conflicts history and active records.
  static const String boxConflicts = 'conflicts';

  /// Hive box name for activity feed notifications.
  static const String boxActivityFeed = 'activity_feed';

  /// Settings key for app theme mode (dark/light/system).
  static const String keyThemeMode = 'theme_mode';

  /// Settings key for app language.
  static const String keyLanguage = 'language';

  /// Settings key for developer mode state.
  static const String keyDevMode = 'dev_mode';

  /// Settings key for notification preference toggle.
  static const String keyNotifications = 'notifications_enabled';

  /// Settings key for auto sync preference toggle.
  static const String keyAutoSync = 'auto_sync_enabled';

  /// Settings key for sync over mobile data preference toggle.
  static const String keySyncMobileData = 'sync_mobile_data';

  /// Settings key for last synchronized timestamp.
  static const String keyLastSyncTime = 'last_sync_time';

  /// Settings key for last login timestamp string.
  static const String keyLastLogin = 'last_login';

  /// Settings key for app version.
  static const String keyAppVersion = 'app_version';
}
