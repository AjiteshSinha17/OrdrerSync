import 'package:flutter/foundation.dart';

/// Constants related to API endpoints and network configurations.
class ApiConstants {
  ApiConstants._();

  /// Server base URL dynamically set based on target platform.
  /// Android emulator requires 10.0.2.2 to access host localhost.
  /// Windows, Web, macOS, Linux, iOS simulator use localhost.
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  /// Network connection timeout in milliseconds.
  static const int connectTimeout = 10000;

  /// Network receive timeout in milliseconds.
  static const int receiveTimeout = 10000;

  /// Header key for client request ID.
  static const String headerRequestId = 'X-Request-ID';

  /// Header key for device type info.
  static const String headerDeviceType = 'X-Device-Type';

  /// Device type value.
  static const String deviceTypeMobile = 'mobile';
}
