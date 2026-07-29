import 'package:test_app/features/orders/data/models/customer_model.dart';
import 'package:test_app/features/orders/data/models/order_item_model.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';
import 'package:test_app/features/orders/domain/entities/order_timeline.dart';

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.orderNumber,
    required super.customer,
    required super.items,
    required super.amount,
    required super.status,
    required super.assignedEmployee,
    required super.createdAt,
    required super.updatedAt,
    required super.version,
    required super.timeline,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final orderNumber = json['orderNumber'] as String? ?? '';
    final customer = CustomerModel.fromJson(json);

    final itemsList = json['products'] as List<dynamic>? ?? [];
    final items = itemsList
        .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
        .toList();

    final amount = (json['totalAmount'] as num? ?? 0.0).toDouble();
    final status = json['status'] as String? ?? 'Pending';
    final assignedEmployee = json['assignedEmployee'] as String? ?? 'System';
    final createdAt = DateTime.parse(
      json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
    );
    final updatedAt = DateTime.parse(
      json['updatedAt'] as String? ?? DateTime.now().toIso8601String(),
    );
    final version = json['version'] as int? ?? 1;

    // Generate virtual timeline based on current status
    final timeline = <OrderTimeline>[];

    timeline.add(
      OrderTimeline(
        status: 'Pending',
        timestamp: createdAt,
        updatedBy: 'System',
      ),
    );

    final statusList = [
      'Pending',
      'Confirmed',
      'Packed',
      'OutForDelivery',
      'Delivered',
    ];
    final currentIndex = statusList.indexOf(status);

    if (status == 'Cancelled') {
      timeline.add(
        OrderTimeline(
          status: 'Cancelled',
          timestamp: updatedAt,
          updatedBy: assignedEmployee,
        ),
      );
    } else {
      if (currentIndex >= 1) {
        timeline.add(
          OrderTimeline(
            status: 'Confirmed',
            timestamp: currentIndex == 1
                ? updatedAt
                : createdAt.add(const Duration(minutes: 30)),
            updatedBy: 'System',
          ),
        );
      }
      if (currentIndex >= 2) {
        timeline.add(
          OrderTimeline(
            status: 'Packed',
            timestamp: currentIndex == 2
                ? updatedAt
                : createdAt.add(const Duration(hours: 2)),
            updatedBy: assignedEmployee,
          ),
        );
      }
      if (currentIndex >= 3) {
        timeline.add(
          OrderTimeline(
            status: 'OutForDelivery',
            timestamp: currentIndex == 3
                ? updatedAt
                : createdAt.add(const Duration(hours: 4)),
            updatedBy: assignedEmployee,
          ),
        );
      }
      if (currentIndex >= 4) {
        timeline.add(
          OrderTimeline(
            status: 'Delivered',
            timestamp: updatedAt,
            updatedBy: assignedEmployee,
          ),
        );
      }
    }

    return OrderModel(
      id: id,
      orderNumber: orderNumber,
      customer: customer,
      items: items,
      amount: amount,
      status: status,
      assignedEmployee: assignedEmployee,
      createdAt: createdAt,
      updatedAt: updatedAt,
      version: version,
      timeline: timeline,
    );
  }

  Map<String, dynamic> toJson() {
    final customerModel = customer as CustomerModel;
    final jsonMap = <String, dynamic>{
      'id': id,
      'orderNumber': orderNumber,
      'totalAmount': amount,
      'status': status,
      'assignedEmployee': assignedEmployee,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'version': version,
      'products': items
          .map((item) => (item as OrderItemModel).toJson())
          .toList(),
    };
    jsonMap.addAll(customerModel.toJson());
    return jsonMap;
  }
}
