import 'package:hive/hive.dart';
import 'package:test_app/core/constants/storage_constants.dart';
import 'package:test_app/features/orders/data/datasources/order_local_data_source.dart';
import 'package:test_app/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';
import 'package:test_app/features/sync/conflict/domain/repositories/conflict_repository.dart';
import 'package:test_app/features/sync/conflict/services/conflict_logger.dart';
import 'package:test_app/features/sync/data/datasources/queue_local_data_source.dart';

class ConflictRepositoryImpl implements ConflictRepository {
  ConflictRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.queueLocalDataSource,
    required this.conflictLogger,
    this.conflictsBox,
  });
  final OrderRemoteDataSource remoteDataSource;
  final OrderLocalDataSource localDataSource;
  final QueueLocalDataSource queueLocalDataSource;
  final ConflictLogger conflictLogger;
  final Box<dynamic>? conflictsBox;

  Box<dynamic> get _box =>
      conflictsBox ?? Hive.box<dynamic>(StorageConstants.boxConflicts);

  @override
  Future<void> saveConflict(ConflictItemModel conflict) async {
    await _box.put(conflict.id, conflict);
  }

  @override
  List<ConflictItemModel> getConflicts() {
    return _box.values.cast<ConflictItemModel>().toList();
  }

  @override
  Future<void> clearResolved() async {
    final resolvedIds = _box.values
        .cast<ConflictItemModel>()
        .where((c) => c.status == 'RESOLVED')
        .map((c) => c.id)
        .toList();
    for (final id in resolvedIds) {
      await _box.delete(id);
    }
  }

  @override
  Future<void> resolveKeepLocal(ConflictItemModel conflict) async {
    final startTime = DateTime.now();

    // 1. Force upload local status update to the server
    await remoteDataSource.updateOrderStatus(
      conflict.orderId,
      conflict.localOrder.status,
    );

    // 2. Fetch fresh order from server
    final freshOrder = await remoteDataSource.getOrderById(conflict.orderId);

    // 3. Save server-confirmed order to Hive database cache
    await localDataSource.saveOrder(freshOrder);

    // 4. Discard pending queue operations for this order
    final queueItems = await queueLocalDataSource.getPending();
    for (final q in queueItems) {
      if (q.entityId == conflict.orderId) {
        await queueLocalDataSource.remove(q.id);
      }
    }

    // 5. Mark conflict resolved in local database
    final resolvedConflict = conflict.copyWith(status: 'RESOLVED');
    await _box.put(conflict.id, resolvedConflict);

    // 6. Log resolution details
    final durationMs = DateTime.now().difference(startTime).inMilliseconds;
    await conflictLogger.logConflict(
      orderId: conflict.orderId,
      action: 'KEEP_LOCAL',
      oldVersion: conflict.serverVersion,
      newVersion: freshOrder.version,
      decision: 'Keep Local',
      durationMs: durationMs,
    );
  }

  @override
  Future<void> resolveKeepServer(ConflictItemModel conflict) async {
    final startTime = DateTime.now();

    // 1. Replace local Hive cached order with the server version
    await localDataSource.saveOrder(conflict.serverOrder);

    // 2. Discard local queue changes
    final queueItems = await queueLocalDataSource.getPending();
    for (final q in queueItems) {
      if (q.entityId == conflict.orderId) {
        await queueLocalDataSource.remove(q.id);
      }
    }

    // 3. Mark conflict resolved in local database
    final resolvedConflict = conflict.copyWith(status: 'RESOLVED');
    await _box.put(conflict.id, resolvedConflict);

    // 4. Log resolution details
    final durationMs = DateTime.now().difference(startTime).inMilliseconds;
    await conflictLogger.logConflict(
      orderId: conflict.orderId,
      action: 'KEEP_SERVER',
      oldVersion: conflict.localVersion,
      newVersion: conflict.serverVersion,
      decision: 'Keep Server',
      durationMs: durationMs,
    );
  }
}
