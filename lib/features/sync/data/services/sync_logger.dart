import 'package:hive/hive.dart';
import 'package:test_app/core/constants/storage_constants.dart';

class SyncLogItem {
  const SyncLogItem({
    required this.startTime,
    required this.endTime,
    required this.totalItems,
    required this.completedItems,
    required this.failedItems,
    required this.errors,
  });

  factory SyncLogItem.fromJson(Map<String, dynamic> json) => SyncLogItem(
    startTime: DateTime.parse(json['startTime'] as String),
    endTime: DateTime.parse(json['endTime'] as String),
    totalItems: json['totalItems'] as int? ?? 0,
    completedItems: json['completedItems'] as int? ?? 0,
    failedItems: json['failedItems'] as int? ?? 0,
    errors: List<String>.from(json['errors'] as List<dynamic>? ?? []),
  );
  final DateTime startTime;
  final DateTime endTime;
  final int totalItems;
  final int completedItems;
  final int failedItems;
  final List<String> errors;

  Map<String, dynamic> toJson() => {
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'totalItems': totalItems,
    'completedItems': completedItems,
    'failedItems': failedItems,
    'errors': errors,
  };
}

class SyncLogger {
  const SyncLogger();
  static const String _keyLogs = 'sync_logs';

  Future<void> logSync({
    required DateTime startTime,
    required int totalItems,
    required int completedItems,
    required int failedItems,
    List<String>? errors,
  }) async {
    try {
      final box = Hive.box<dynamic>(StorageConstants.boxCache);
      final listDynamic = box.get(_keyLogs, defaultValue: []) as List<dynamic>;
      final list = listDynamic
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      final newLog = SyncLogItem(
        startTime: startTime,
        endTime: DateTime.now(),
        totalItems: totalItems,
        completedItems: completedItems,
        failedItems: failedItems,
        errors: errors ?? [],
      );

      list.add(newLog.toJson());

      // Limit logs to last 50 entries
      if (list.length > 50) {
        list.removeRange(0, list.length - 50);
      }

      await box.put(_keyLogs, list);
    } catch (_) {}
  }

  List<SyncLogItem> getLogs() {
    try {
      final box = Hive.box<dynamic>(StorageConstants.boxCache);
      final listDynamic = box.get(_keyLogs, defaultValue: []) as List<dynamic>;
      return listDynamic
          .map((e) => SyncLogItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> clearLogs() async {
    try {
      final box = Hive.box<dynamic>(StorageConstants.boxCache);
      await box.delete(_keyLogs);
    } catch (_) {}
  }
}
