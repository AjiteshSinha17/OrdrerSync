import 'package:equatable/equatable.dart';
import 'package:test_app/features/orders/domain/entities/customer.dart';
import 'package:test_app/features/orders/domain/entities/order_item.dart';
import 'package:test_app/features/orders/domain/entities/order_timeline.dart';

class Order extends Equatable {
  const Order({
    required this.id,
    required this.orderNumber,
    required this.customer,
    required this.items,
    required this.amount,
    required this.status,
    required this.assignedEmployee,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    required this.timeline,
  });
  final String id;
  final String orderNumber;
  final Customer customer;
  final List<OrderItem> items;
  final double amount;
  final String status;
  final String assignedEmployee;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int version;
  final List<OrderTimeline> timeline;

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    customer,
    items,
    amount,
    status,
    assignedEmployee,
    createdAt,
    updatedAt,
    version,
    timeline,
  ];
}
