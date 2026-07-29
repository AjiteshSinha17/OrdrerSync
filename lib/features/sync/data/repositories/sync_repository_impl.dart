import 'package:dartz/dartz.dart' hide Order;
import 'package:test_app/core/network/error_handler.dart';
import 'package:test_app/core/network/failures.dart';
import 'package:test_app/features/orders/data/datasources/order_local_data_source.dart';
import 'package:test_app/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';
import 'package:test_app/features/sync/data/datasources/queue_local_data_source.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';
import 'package:test_app/features/sync/domain/repositories/sync_repository.dart';

class SyncRepositoryImpl implements SyncRepository {
  SyncRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.queueLocalDataSource,
  });
  final OrderRemoteDataSource remoteDataSource;
  final OrderLocalDataSource localDataSource;
  final QueueLocalDataSource queueLocalDataSource;

  @override
  Future<Either<Failure, Order>> syncSingleItem(QueueItemModel item) async {
    try {
      final payload = item.payload;
      final id = payload['id'] as String? ?? '';
      final status = payload['status'] as String? ?? '';

      if (id.isEmpty || status.isEmpty) {
        // Corrupted payload, remove it to prevent blockage
        await queueLocalDataSource.remove(item.id);
        return const Left(CacheFailure('Invalid sync item payload'));
      }

      // 1. Submit patch request to the server
      await remoteDataSource.updateOrderStatus(id, status);

      // 2. Fetch full fresh order detail from server (handles timeline updates)
      final freshOrder = await remoteDataSource.getOrderById(id);

      // 3. Save order to Hive database cache
      await localDataSource.saveOrder(freshOrder);

      // 4. Remove successfully processed item from queue
      await queueLocalDataSource.remove(item.id);

      return Right(freshOrder);
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }
}
