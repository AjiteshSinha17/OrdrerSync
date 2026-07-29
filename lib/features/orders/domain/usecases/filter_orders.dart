import 'package:dartz/dartz.dart' hide Order;
import 'package:test_app/core/network/failures.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';
import 'package:test_app/features/orders/domain/repositories/order_repository.dart';

class FilterOrders {
  FilterOrders(this.repository);
  final OrderRepository repository;

  Future<Either<Failure, List<Order>>> call(String status) {
    return repository.getOrders(status: status);
  }
}
