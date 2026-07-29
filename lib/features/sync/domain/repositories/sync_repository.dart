import 'package:dartz/dartz.dart' hide Order;
import 'package:test_app/core/network/failures.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';

abstract class SyncRepository {
  /// Synchronizes a single offline queue item.
  Future<Either<Failure, Order>> syncSingleItem(QueueItemModel item);
}
