import 'package:dartz/dartz.dart' hide Order;
import 'package:test_app/core/network/error_handler.dart';
import 'package:test_app/core/network/failures.dart';
import 'package:test_app/core/services/network_manager.dart';
import 'package:test_app/features/orders/data/datasources/order_local_data_source.dart';
import 'package:test_app/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';
import 'package:test_app/features/orders/domain/entities/order_timeline.dart';
import 'package:test_app/features/orders/domain/repositories/order_repository.dart';
import 'package:test_app/features/sync/data/datasources/queue_local_data_source.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';
import 'package:uuid/uuid.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.queueLocalDataSource,
    required this.networkManager,
    Uuid? uuid,
  }) : uuid = uuid ?? const Uuid();
  final OrderRemoteDataSource remoteDataSource;
  final OrderLocalDataSource localDataSource;
  final QueueLocalDataSource queueLocalDataSource;
  final NetworkManager networkManager;
  final Uuid uuid;

  @override
  Future<Either<Failure, List<Order>>> getOrders({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
    String? employee,
  }) async {
    try {
      if (networkManager.isOnline) {
        try {
          final remoteOrders = await remoteDataSource.getOrders(
            page: page,
            limit: limit,
            status: status,
            search: search,
            employee: employee,
          );
          await localDataSource.saveOrders(remoteOrders);
        } catch (e, stack) {
          print("REMOTE ERROR");
          print(e);
          print(stack);
          rethrow;
        }
      }

      final localOrders = await localDataSource.getOrders(
        status: status,
        search: search,
        employee: employee,
      );

      return Right(localOrders);
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<Failure, Order>> getOrderById(String id) async {
    try {
      if (networkManager.isOnline) {
        try {
          final remoteOrder = await remoteDataSource.getOrderById(id);
          await localDataSource.saveOrder(remoteOrder);
        } catch (e, stack) {
          print("REMOTE ERROR");
          print(e);
          print(stack);
          rethrow;
        }
      }

      final localOrder = await localDataSource.getOrderById(id);
      if (localOrder != null) {
        return Right(localOrder);
      } else {
        return const Left(CacheFailure('Order not found in cache'));
      }
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }

  @override
  Future<Either<Failure, Order>> updateOrderStatus(
    String id,
    String status,
  ) async {
    try {
      // 1. Fetch order from local database
      final localOrder = await localDataSource.getOrderById(id);
      if (localOrder == null) {
        return const Left(
          CacheFailure('Cannot update: order not found in cache'),
        );
      }

      // 2. Optimistic Update logic
      final now = DateTime.now();
      final updatedTimeline = List<OrderTimeline>.from(localOrder.timeline)
        ..add(
          OrderTimeline(
            status: status,
            timestamp: now,
            updatedBy: localOrder.assignedEmployee.isNotEmpty
                ? localOrder.assignedEmployee
                : 'System',
          ),
        );

      final updatedLocalOrder = OrderModel(
        id: localOrder.id,
        orderNumber: localOrder.orderNumber,
        customer: localOrder.customer,
        items: localOrder.items,
        amount: localOrder.amount,
        status: status,
        assignedEmployee: localOrder.assignedEmployee,
        createdAt: localOrder.createdAt,
        updatedAt: now,
        version: localOrder.version + 1,
        timeline: updatedTimeline,
      );

      // 3. Save modified order immediately in Hive cache
      await localDataSource.saveOrder(updatedLocalOrder);

      // 4. Create QueueItem task and register in queue
      final queueItem = QueueItemModel(
        id: uuid.v4(),
        entityType: 'Order',
        entityId: id,
        operation: 'UPDATE',
        payload: {'id': id, 'status': status},
        createdAt: now,
      );
      await queueLocalDataSource.add(queueItem);

      return Right(updatedLocalOrder);
    } catch (e) {
      return Left(ErrorHandler.handle(e));
    }
  }
}
