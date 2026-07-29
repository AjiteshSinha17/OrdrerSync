import 'package:test_app/features/orders/data/models/order_model.dart';

class ConflictDetector {
  const ConflictDetector();

  /// Detects if a conflict exists between the local cached order and the remote server order.
  bool detectConflict(OrderModel local, OrderModel server) {
    final versionConflict = compareVersions(local.version, server.version);
    final timestampConflict = compareTimestamps(
      local.updatedAt,
      server.updatedAt,
    );
    return versionConflict && timestampConflict;
  }

  /// Returns true if local version is different from the server version.
  bool compareVersions(int local, int server) {
    return local != server;
  }

  /// Returns true if the server order was updated after the local order was last loaded/synced.
  bool compareTimestamps(DateTime local, DateTime server) {
    return server.isAfter(local);
  }
}
