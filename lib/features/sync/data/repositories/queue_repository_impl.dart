import 'package:test_app/features/sync/data/datasources/queue_local_data_source.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';
import 'package:test_app/features/sync/domain/repositories/queue_repository.dart';

class QueueRepositoryImpl implements QueueRepository {
  QueueRepositoryImpl({required this.localDataSource});
  final QueueLocalDataSource localDataSource;

  @override
  Future<void> add(QueueItemModel item) => localDataSource.add(item);

  @override
  Future<void> remove(String id) => localDataSource.remove(id);

  @override
  Future<void> update(QueueItemModel item) => localDataSource.update(item);

  @override
  Future<void> clear() => localDataSource.clear();

  @override
  Future<List<QueueItemModel>> getPending() => localDataSource.getPending();

  @override
  Future<List<QueueItemModel>> getFailed() => localDataSource.getFailed();

  @override
  Future<int> count() => localDataSource.count();
}
