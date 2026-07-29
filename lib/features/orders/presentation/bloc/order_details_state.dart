import 'package:equatable/equatable.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';

abstract class OrderDetailsState extends Equatable {
  const OrderDetailsState();

  @override
  List<Object?> get props => [];
}

class OrderDetailsInitial extends OrderDetailsState {}

class OrderDetailsLoading extends OrderDetailsState {}

class OrderDetailsLoaded extends OrderDetailsState {
  const OrderDetailsLoaded(this.order);
  final Order order;

  @override
  List<Object?> get props => [order];
}

class OrderDetailsRefreshing extends OrderDetailsState {
  const OrderDetailsRefreshing(this.oldOrder);
  final Order oldOrder;

  @override
  List<Object?> get props => [oldOrder];
}

class OrderDetailsError extends OrderDetailsState {
  const OrderDetailsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
