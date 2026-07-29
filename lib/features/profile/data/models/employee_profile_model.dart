import 'package:test_app/features/profile/domain/entities/employee_profile.dart';

/// Data Model for EmployeeProfile with serialization and sample enterprise defaults.
class EmployeeProfileModel extends EmployeeProfile {
  const EmployeeProfileModel({
    required super.employeeId,
    required super.name,
    required super.designation,
    required super.role,
    required super.photoUrl,
    required super.email,
    required super.phone,
    required super.assignedRegion,
    required super.shift,
    required super.joinDate,
    required super.isOnline,
    required super.totalAssignedOrders,
    required super.completedOrders,
    required super.pendingOrders,
    required super.todaysDeliveries,
  });

  factory EmployeeProfileModel.fromJson(Map<String, dynamic> json) {
    return EmployeeProfileModel(
      employeeId: json['employeeId'] as String? ?? 'EMP-88421',
      name: json['name'] as String? ?? 'Alex Mercer',
      designation: json['designation'] as String? ?? 'Store Manager',
      role: json['role'] as String? ?? 'Senior Logistics & Operations Lead',
      photoUrl: json['photoUrl'] as String? ?? '',
      email: json['email'] as String? ?? 'alex.mercer@ordersync.enterprise.com',
      phone: json['phone'] as String? ?? '+1 (555) 234-5678',
      assignedRegion:
          json['assignedRegion'] as String? ?? 'North America - East Coast',
      shift: json['shift'] as String? ?? 'Shift A (08:00 - 17:00 EST)',
      joinDate: json['joinDate'] as String? ?? '2023-01-15',
      isOnline: json['isOnline'] as bool? ?? true,
      totalAssignedOrders:
          (json['totalAssignedOrders'] as num?)?.toInt() ?? 142,
      completedOrders: (json['completedOrders'] as num?)?.toInt() ?? 128,
      pendingOrders: (json['pendingOrders'] as num?)?.toInt() ?? 14,
      todaysDeliveries: (json['todaysDeliveries'] as num?)?.toInt() ?? 8,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeId': employeeId,
      'name': name,
      'designation': designation,
      'role': role,
      'photoUrl': photoUrl,
      'email': email,
      'phone': phone,
      'assignedRegion': assignedRegion,
      'shift': shift,
      'joinDate': joinDate,
      'isOnline': isOnline,
      'totalAssignedOrders': totalAssignedOrders,
      'completedOrders': completedOrders,
      'pendingOrders': pendingOrders,
      'todaysDeliveries': todaysDeliveries,
    };
  }

  /// Default Enterprise Store Manager Profile.
  static const EmployeeProfileModel defaultProfile = EmployeeProfileModel(
    employeeId: 'EMP-88421',
    name: 'Alex Mercer',
    designation: 'Store Manager',
    role: 'Senior Logistics & Operations Lead',
    photoUrl: '',
    email: 'alex.mercer@ordersync.enterprise.com',
    phone: '+1 (555) 234-5678',
    assignedRegion: 'North America - East Coast',
    shift: 'Shift A (08:00 - 17:00 EST)',
    joinDate: '2023-01-15',
    isOnline: true,
    totalAssignedOrders: 142,
    completedOrders: 128,
    pendingOrders: 14,
    todaysDeliveries: 8,
  );
}
