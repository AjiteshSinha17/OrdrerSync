import 'package:equatable/equatable.dart';

class QueueItemModel extends Equatable {
  // PENDING, SYNCING, FAILED, COMPLETED

  const QueueItemModel({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.createdAt,
    this.retryCount = 0,
    this.status = 'PENDING',
  });

  factory QueueItemModel.fromJson(Map<String, dynamic> json) {
    return QueueItemModel(
      id: json['id'] as String? ?? '',
      entityType: json['entityType'] as String? ?? 'Order',
      entityId: json['entityId'] as String? ?? '',
      operation: json['operation'] as String? ?? 'UPDATE',
      payload: json['payload'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.parse(
        json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
      ),
      retryCount: json['retryCount'] as int? ?? 0,
      status: json['status'] as String? ?? 'PENDING',
    );
  }
  final String id;
  final String entityType;
  final String entityId;
  final String operation; // CREATE, UPDATE, DELETE
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final int retryCount;
  final String status;

  QueueItemModel copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? operation,
    Map<String, dynamic>? payload,
    DateTime? createdAt,
    int? retryCount,
    String? status,
  }) {
    return QueueItemModel(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entityType': entityType,
      'entityId': entityId,
      'operation': operation,
      'payload': payload,
      'createdAt': createdAt.toIso8601String(),
      'retryCount': retryCount,
      'status': status,
    };
  }

  @override
  List<Object?> get props => [
    id,
    entityType,
    entityId,
    operation,
    payload,
    createdAt,
    retryCount,
    status,
  ];
}
