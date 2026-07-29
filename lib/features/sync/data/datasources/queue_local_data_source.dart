import 'package:hive/hive.dart';
import 'package:test_app/core/constants/storage_constants.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';

abstract class QueueLocalDataSource {
  Future<void> add(QueueItemModel item);
  Future<void> remove(String id);
  Future<void> update(QueueItemModel item);
  Future<void> clear();
  Future<List<QueueItemModel>> getPending();
  Future<List<QueueItemModel>> getFailed();
  Future<int> count();
}

class QueueLocalDataSourceImpl implements QueueLocalDataSource {
  @override
  Future<void> add(QueueItemModel item) async {
    final box = Hive.box<dynamic>(StorageConstants.boxPendingQueue);
    await box.put(item.id, item);
  }

  @override
  Future<void> remove(String id) async {
    final box = Hive.box<dynamic>(StorageConstants.boxPendingQueue);
    await box.delete(id);
  }

  @override
  Future<void> update(QueueItemModel item) async {
    final box = Hive.box<dynamic>(StorageConstants.boxPendingQueue);
    await box.put(item.id, item);
  }

  @override
  Future<void> clear() async {
    final box = Hive.box<dynamic>(StorageConstants.boxPendingQueue);
    await box.clear();
  }

  @override
  Future<List<QueueItemModel>> getPending() async {
    final box = Hive.box<dynamic>(StorageConstants.boxPendingQueue);
    return box.values
        .cast<QueueItemModel>()
        .where((item) => item.status == 'PENDING' || item.status == 'SYNCING')
        .toList();
  }

  @override
  Future<List<QueueItemModel>> getFailed() async {
    final box = Hive.box<dynamic>(StorageConstants.boxPendingQueue);
    return box.values
        .cast<QueueItemModel>()
        .where((item) => item.status == 'FAILED')
        .toList();
  }

  @override
  Future<int> count() async {
    final box = Hive.box<dynamic>(StorageConstants.boxPendingQueue);
    return box.length;
  }
}
