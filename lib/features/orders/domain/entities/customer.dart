import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  const Customer({
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.state,
    required this.postalCode,
  });
  final String name;
  final String phone;
  final String address;
  final String city;
  final String state;
  final String postalCode;

  @override
  List<Object?> get props => [name, phone, address, city, state, postalCode];
}
