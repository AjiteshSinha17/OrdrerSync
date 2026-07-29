import 'package:equatable/equatable.dart';

class OrderItem extends Equatable {
  const OrderItem({
    required this.sku,
    required this.name,
    required this.quantity,
    required this.price,
  });
  final String sku;
  final String name;
  final int quantity;
  final double price;

  @override
  List<Object?> get props => [sku, name, quantity, price];
}
