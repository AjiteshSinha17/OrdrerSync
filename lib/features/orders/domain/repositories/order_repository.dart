import 'package:dartz/dartz.dart' hide Order;
import 'package:test_app/core/network/failures.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';

abstract class OrderRepository {
  Future<Either<Failure, List<Order>>> getOrders({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
    String? employee,
  });

  Future<Either<Failure, Order>> getOrderById(String id);

  Future<Either<Failure, Order>> updateOrderStatus(String id, String status);
}
