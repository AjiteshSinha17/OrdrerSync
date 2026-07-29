import 'package:test_app/features/orders/domain/entities/order_item.dart';

class OrderItemModel extends OrderItem {
  const OrderItemModel({
    required super.sku,
    required super.name,
    required super.quantity,
    required super.price,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String? ?? 'Item';
    // Generate a simple SKU
    final sku = name.replaceAll(RegExp(r'\s+'), '').toUpperCase();

    return OrderItemModel(
      sku: sku,
      name: name,
      quantity: json['quantity'] as int? ?? 1,
      price: (json['price'] as num? ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'quantity': quantity, 'price': price};
  }
}
