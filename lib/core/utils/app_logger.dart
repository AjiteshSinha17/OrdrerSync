import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Enterprise wrapper for logging. Logs are disabled in Release Mode.
class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      lineLength: 80,
      dateTimeFormat: DateTimeFormat.dateAndTime,
    ),
  );

  /// Log message at debug level.
  static void debug(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _logger.d(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log message at info level.
  static void info(String message) {
    if (kDebugMode) {
      _logger.i(message);
    }
  }

  /// Log message at warning level.
  static void warning(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _logger.w(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log message at error level.
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _logger.e(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log message for operations that completed successfully (prints green/info-style).
  static void success(String message) {
    if (kDebugMode) {
      // Emojis and checkmarks indicate success in log output
      _logger.i('✅ SUCCESS: $message');
    }
  }
}
