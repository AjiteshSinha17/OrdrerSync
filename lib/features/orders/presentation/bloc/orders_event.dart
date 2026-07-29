import 'package:equatable/equatable.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrders extends OrdersEvent {}

class RefreshOrders extends OrdersEvent {}

class LoadNextPage extends OrdersEvent {}

class SearchOrders extends OrdersEvent {
  const SearchOrders(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

class FilterOrders extends OrdersEvent {
  const FilterOrders(this.status);
  final String status;

  @override
  List<Object?> get props => [status];
}

class ClearFilters extends OrdersEvent {}
