import 'package:equatable/equatable.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';

abstract class OrderStatusState extends Equatable {
  const OrderStatusState();

  @override
  List<Object?> get props => [];
}

class OrderStatusInitial extends OrderStatusState {}

class OrderStatusSubmitting extends OrderStatusState {}

class OrderStatusSuccess extends OrderStatusState {
  const OrderStatusSuccess(this.order);
  final Order order;

  @override
  List<Object?> get props => [order];
}

class OrderStatusError extends OrderStatusState {
  const OrderStatusError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
