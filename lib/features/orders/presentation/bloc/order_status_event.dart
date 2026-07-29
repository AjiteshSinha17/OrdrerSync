import 'package:equatable/equatable.dart';

abstract class OrderStatusEvent extends Equatable {
  const OrderStatusEvent();

  @override
  List<Object?> get props => [];
}

class UpdateStatus extends OrderStatusEvent {
  const UpdateStatus({required this.orderId, required this.status});
  final String orderId;
  final String status;

  @override
  List<Object?> get props => [orderId, status];
}

class Reset extends OrderStatusEvent {}
