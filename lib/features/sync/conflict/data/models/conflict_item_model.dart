import 'package:hive/hive.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';

class ConflictItemModel {
  // 'PENDING', 'RESOLVED', 'SKIPPED', 'FAILED'

  const ConflictItemModel({
    required this.id,
    required this.orderId,
    required this.localOrder,
    required this.serverOrder,
    required this.localVersion,
    required this.serverVersion,
    required this.localUpdatedAt,
    required this.serverUpdatedAt,
    required this.detectedAt,
    required this.status,
  });
  final String id;
  final String orderId;
  final OrderModel localOrder;
  final OrderModel serverOrder;
  final int localVersion;
  final int serverVersion;
  final DateTime localUpdatedAt;
  final DateTime serverUpdatedAt;
  final DateTime detectedAt;
  final String status;

  ConflictItemModel copyWith({
    String? id,
    String? orderId,
    OrderModel? localOrder,
    OrderModel? serverOrder,
    int? localVersion,
    int? serverVersion,
    DateTime? localUpdatedAt,
    DateTime? serverUpdatedAt,
    DateTime? detectedAt,
    String? status,
  }) {
    return ConflictItemModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      localOrder: localOrder ?? this.localOrder,
      serverOrder: serverOrder ?? this.serverOrder,
      localVersion: localVersion ?? this.localVersion,
      serverVersion: serverVersion ?? this.serverVersion,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      detectedAt: detectedAt ?? this.detectedAt,
      status: status ?? this.status,
    );
  }
}

class ConflictItemModelAdapter extends TypeAdapter<ConflictItemModel> {
  @override
  final int typeId = 7;

  @override
  ConflictItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return ConflictItemModel(
      id: fields[0] as String,
      orderId: fields[1] as String,
      localOrder: fields[2] as OrderModel,
      serverOrder: fields[3] as OrderModel,
      localVersion: fields[4] as int,
      serverVersion: fields[5] as int,
      localUpdatedAt: DateTime.parse(fields[6] as String),
      serverUpdatedAt: DateTime.parse(fields[7] as String),
      detectedAt: DateTime.parse(fields[8] as String),
      status: fields[9] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ConflictItemModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.orderId)
      ..writeByte(2)
      ..write(obj.localOrder)
      ..writeByte(3)
      ..write(obj.serverOrder)
      ..writeByte(4)
      ..write(obj.localVersion)
      ..writeByte(5)
      ..write(obj.serverVersion)
      ..writeByte(6)
      ..write(obj.localUpdatedAt.toIso8601String())
      ..writeByte(7)
      ..write(obj.serverUpdatedAt.toIso8601String())
      ..writeByte(8)
      ..write(obj.detectedAt.toIso8601String())
      ..writeByte(9)
      ..write(obj.status);
  }
}
