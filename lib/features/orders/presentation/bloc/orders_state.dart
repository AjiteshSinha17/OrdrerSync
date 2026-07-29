import 'package:equatable/equatable.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';

abstract class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  const OrdersLoaded({
    required this.orders,
    required this.hasReachedMax,
    this.searchQuery,
    this.statusFilter = 'All',
  });
  final List<Order> orders;
  final bool hasReachedMax;
  final String? searchQuery;
  final String statusFilter;

  OrdersLoaded copyWith({
    List<Order>? orders,
    bool? hasReachedMax,
    String? searchQuery,
    String? statusFilter,
  }) {
    return OrdersLoaded(
      orders: orders ?? this.orders,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }

  @override
  List<Object?> get props => [orders, hasReachedMax, searchQuery, statusFilter];
}

class OrdersRefreshing extends OrdersState {
  const OrdersRefreshing(this.oldOrders);
  final List<Order> oldOrders;

  @override
  List<Object?> get props => [oldOrders];
}

class OrdersLoadingMore extends OrdersState {
  const OrdersLoadingMore(this.oldOrders);
  final List<Order> oldOrders;

  @override
  List<Object?> get props => [oldOrders];
}

class OrdersEmpty extends OrdersState {
  const OrdersEmpty({this.searchQuery, this.statusFilter = 'All'});
  final String? searchQuery;
  final String statusFilter;

  @override
  List<Object?> get props => [searchQuery, statusFilter];
}

class OrdersError extends OrdersState {
  const OrdersError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
