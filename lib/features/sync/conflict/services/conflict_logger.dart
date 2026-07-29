import 'package:hive/hive.dart';
import 'package:test_app/core/constants/storage_constants.dart';

class ConflictLogItem {
  const ConflictLogItem({
    required this.conflictTime,
    required this.orderId,
    required this.selectedAction,
    required this.oldVersion,
    required this.newVersion,
    required this.userDecision,
    required this.durationMs,
  });

  factory ConflictLogItem.fromJson(Map<String, dynamic> json) =>
      ConflictLogItem(
        conflictTime: DateTime.parse(json['conflictTime'] as String),
        orderId: json['orderId'] as String? ?? '',
        selectedAction: json['selectedAction'] as String? ?? '',
        oldVersion: json['oldVersion'] as int? ?? 0,
        newVersion: json['newVersion'] as int? ?? 0,
        userDecision: json['userDecision'] as String? ?? '',
        durationMs: json['durationMs'] as int? ?? 0,
      );
  final DateTime conflictTime;
  final String orderId;
  final String selectedAction; // 'KEEP_LOCAL', 'KEEP_SERVER'
  final int oldVersion;
  final int newVersion;
  final String userDecision; // 'Keep Local', 'Keep Server'
  final int durationMs;

  Map<String, dynamic> toJson() => {
    'conflictTime': conflictTime.toIso8601String(),
    'orderId': orderId,
    'selectedAction': selectedAction,
    'oldVersion': oldVersion,
    'newVersion': newVersion,
    'userDecision': userDecision,
    'durationMs': durationMs,
  };
}

class ConflictLogger {
  const ConflictLogger();
  static const String _keyLogs = 'conflict_logs';

  Future<void> logConflict({
    required String orderId,
    required String action,
    required int oldVersion,
    required int newVersion,
    required String decision,
    required int durationMs,
  }) async {
    try {
      final box = Hive.box<dynamic>(StorageConstants.boxCache);
      final listDynamic = box.get(_keyLogs, defaultValue: []) as List<dynamic>;
      final list = listDynamic
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      final newLog = ConflictLogItem(
        conflictTime: DateTime.now(),
        orderId: orderId,
        selectedAction: action,
        oldVersion: oldVersion,
        newVersion: newVersion,
        userDecision: decision,
        durationMs: durationMs,
      );

      list.add(newLog.toJson());

      // Limit logs to last 50 entries
      if (list.length > 50) {
        list.removeRange(0, list.length - 50);
      }

      await box.put(_keyLogs, list);
    } catch (_) {}
  }

  List<ConflictLogItem> getLogs() {
    try {
      final box = Hive.box<dynamic>(StorageConstants.boxCache);
      final listDynamic = box.get(_keyLogs, defaultValue: []) as List<dynamic>;
      return listDynamic
          .map(
            (e) =>
                ConflictLogItem.fromJson(Map<String, dynamic>.from(e as Map)),
          )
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
