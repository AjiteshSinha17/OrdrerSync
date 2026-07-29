import 'package:test_app/features/sync/data/models/queue_item_model.dart';

abstract class QueueRepository {
  Future<void> add(QueueItemModel item);
  Future<void> remove(String id);
  Future<void> update(QueueItemModel item);
  Future<void> clear();
  Future<List<QueueItemModel>> getPending();
  Future<List<QueueItemModel>> getFailed();
  Future<int> count();
}
