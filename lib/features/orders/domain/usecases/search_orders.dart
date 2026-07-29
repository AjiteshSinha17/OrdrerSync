import 'package:dartz/dartz.dart' hide Order;
import 'package:test_app/core/network/failures.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';
import 'package:test_app/features/orders/domain/repositories/order_repository.dart';

class SearchOrders {
  SearchOrders(this.repository);
  final OrderRepository repository;

  Future<Either<Failure, List<Order>>> call(String search) {
    return repository.getOrders(search: search);
  }
}
