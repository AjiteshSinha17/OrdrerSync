import 'package:hive_flutter/hive_flutter.dart';
import 'package:test_app/core/constants/storage_constants.dart';
import 'package:test_app/core/database/hive_adapters.dart';
import 'package:test_app/core/utils/app_logger.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';

/// Database service to configure Hive local storage, open/close boxes, and clear cache.
class HiveService {
  HiveService();

  Box<dynamic> get ordersBox => Hive.box<dynamic>(StorageConstants.boxOrders);
  Box<dynamic> get pendingQueueBox =>
      Hive.box<dynamic>(StorageConstants.boxPendingQueue);
  Box<dynamic> get settingsBox =>
      Hive.box<dynamic>(StorageConstants.boxSettings);
  Box<dynamic> get cacheBox => Hive.box<dynamic>(StorageConstants.boxCache);
  Box<dynamic> get conflictsBox =>
      Hive.box<dynamic>(StorageConstants.boxConflicts);

  /// Initializes Hive and registers adapters.
  Future<void> init() async {
    try {
      await Hive.initFlutter();

      // Register custom TypeAdapters
      Hive
        ..registerAdapter(CustomerModelAdapter())
        ..registerAdapter(OrderItemModelAdapter())
        ..registerAdapter(OrderTimelineAdapter())
        ..registerAdapter(OrderModelAdapter())
        ..registerAdapter(QueueItemModelAdapter())
        ..registerAdapter(EmployeeModelAdapter())
        ..registerAdapter(SettingsModelAdapter())
        ..registerAdapter(ConflictItemModelAdapter());

      AppLogger.success('Hive database initialized successfully');
    } catch (e, stack) {
      AppLogger.error('Failed to initialize Hive database', e, stack);
      rethrow;
    }
  }

  /// Opens all boxes required for OrderSync.
  Future<void> openBoxes() async {
    try {
      await Future.wait([
        Hive.openBox<dynamic>(StorageConstants.boxOrders),
        Hive.openBox<dynamic>(StorageConstants.boxPendingQueue),
        Hive.openBox<dynamic>(StorageConstants.boxSettings),
        Hive.openBox<dynamic>(StorageConstants.boxCache),
        Hive.openBox<dynamic>(StorageConstants.boxConflicts),
      ]);
      AppLogger.success('All Hive boxes opened successfully');
    } catch (e, stack) {
      AppLogger.error('Failed to open Hive boxes', e, stack);
      rethrow;
    }
  }

  /// Closes all opened boxes.
  Future<void> closeBoxes() async {
    await Hive.close();
    AppLogger.info('Hive boxes closed');
  }

  /// Clears all data from all boxes.
  Future<void> clear() async {
    try {
      await Future.wait([
        Hive.box<dynamic>(StorageConstants.boxOrders).clear(),
        Hive.box<dynamic>(StorageConstants.boxPendingQueue).clear(),
        Hive.box<dynamic>(StorageConstants.boxSettings).clear(),
        Hive.box<dynamic>(StorageConstants.boxCache).clear(),
        Hive.box<dynamic>(StorageConstants.boxConflicts).clear(),
      ]);
      AppLogger.success('All Hive boxes cleared successfully');
    } catch (e, stack) {
      AppLogger.error('Failed to clear Hive boxes', e, stack);
    }
  }

  /// Deletes a specific box from disk.
  Future<void> deleteBox(String boxName) async {
    try {
      await Hive.deleteBoxFromDisk(boxName);
      AppLogger.success('Hive box "$boxName" deleted from disk');
    } catch (e, stack) {
      AppLogger.error(
        'Failed to delete Hive box "$boxName" from disk',
        e,
        stack,
      );
    }
  }
}
