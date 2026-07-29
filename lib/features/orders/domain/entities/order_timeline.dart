import 'package:equatable/equatable.dart';

class OrderTimeline extends Equatable {
  const OrderTimeline({
    required this.status,
    required this.timestamp,
    required this.updatedBy,
  });
  final String status;
  final DateTime timestamp;
  final String updatedBy;

  @override
  List<Object?> get props => [status, timestamp, updatedBy];
}
