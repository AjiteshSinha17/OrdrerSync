import 'package:dartz/dartz.dart' hide Order;
import 'package:equatable/equatable.dart';
import 'package:test_app/core/network/failures.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';
import 'package:test_app/features/orders/domain/repositories/order_repository.dart';

class GetOrders {
  GetOrders(this.repository);
  final OrderRepository repository;

  Future<Either<Failure, List<Order>>> call(GetOrdersParams params) {
    return repository.getOrders(
      page: params.page,
      limit: params.limit,
      status: params.status,
      search: params.search,
      employee: params.employee,
    );
  }
}

class GetOrdersParams extends Equatable {
  const GetOrdersParams({
    this.page = 1,
    this.limit = 10,
    this.status,
    this.search,
    this.employee,
  });
  final int page;
  final int limit;
  final String? status;
  final String? search;
  final String? employee;

  @override
  List<Object?> get props => [page, limit, status, search, employee];
}
