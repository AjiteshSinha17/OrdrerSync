import 'package:test_app/features/orders/domain/entities/customer.dart';

class CustomerModel extends Customer {
  const CustomerModel({
    required super.name,
    required super.phone,
    required super.address,
    required super.city,
    required super.state,
    required super.postalCode,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      name: json['customerName'] as String? ?? 'Unknown Customer',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerName': name,
      'phone': phone,
      'address': address,
      'city': city,
      'state': state,
      'postalCode': postalCode,
    };
  }
}
