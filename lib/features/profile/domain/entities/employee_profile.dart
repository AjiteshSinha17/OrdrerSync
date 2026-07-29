import 'package:equatable/equatable.dart';

/// Entity representing an Enterprise Employee Profile.
class EmployeeProfile extends Equatable {
  const EmployeeProfile({
    required this.employeeId,
    required this.name,
    required this.designation,
    required this.role,
    required this.photoUrl,
    required this.email,
    required this.phone,
    required this.assignedRegion,
    required this.shift,
    required this.joinDate,
    required this.isOnline,
    required this.totalAssignedOrders,
    required this.completedOrders,
    required this.pendingOrders,
    required this.todaysDeliveries,
  });
  final String employeeId;
  final String name;
  final String designation;
  final String role;
  final String photoUrl;
  final String email;
  final String phone;
  final String assignedRegion;
  final String shift;
  final String joinDate;
  final bool isOnline;
  final int totalAssignedOrders;
  final int completedOrders;
  final int pendingOrders;
  final int todaysDeliveries;

  @override
  List<Object?> get props => [
    employeeId,
    name,
    designation,
    role,
    photoUrl,
    email,
    phone,
    assignedRegion,
    shift,
    joinDate,
    isOnline,
    totalAssignedOrders,
    completedOrders,
    pendingOrders,
    todaysDeliveries,
  ];
}
