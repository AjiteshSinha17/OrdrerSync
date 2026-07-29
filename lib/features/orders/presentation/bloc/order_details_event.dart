import 'package:equatable/equatable.dart';

abstract class OrderDetailsEvent extends Equatable {
  const OrderDetailsEvent();

  @override
  List<Object?> get props => [];
}

class LoadDetails extends OrderDetailsEvent {
  const LoadDetails(this.orderId);
  final String orderId;

  @override
  List<Object?> get props => [orderId];
}

class RefreshDetails extends OrderDetailsEvent {
  const RefreshDetails(this.orderId);
  final String orderId;

  @override
  List<Object?> get props => [orderId];
}
