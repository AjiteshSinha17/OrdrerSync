import 'package:hive/hive.dart';
import 'package:test_app/core/database/settings_model.dart';
import 'package:test_app/features/orders/data/models/customer_model.dart';
import 'package:test_app/features/orders/data/models/order_item_model.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';
import 'package:test_app/features/orders/domain/entities/order_timeline.dart';
import 'package:test_app/features/profile/data/models/employee_model.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';

class CustomerModelAdapter extends TypeAdapter<CustomerModel> {
  @override
  final int typeId = 0;

  @override
  CustomerModel read(BinaryReader reader) {
    return CustomerModel(
      name: reader.readString(),
      phone: reader.readString(),
      address: reader.readString(),
      city: reader.readString(),
      state: reader.readString(),
      postalCode: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, CustomerModel obj) {
    writer
      ..writeString(obj.name)
      ..writeString(obj.phone)
      ..writeString(obj.address)
      ..writeString(obj.city)
      ..writeString(obj.state)
      ..writeString(obj.postalCode);
  }
}

class OrderItemModelAdapter extends TypeAdapter<OrderItemModel> {
  @override
  final int typeId = 1;

  @override
  OrderItemModel read(BinaryReader reader) {
    return OrderItemModel(
      sku: reader.readString(),
      name: reader.readString(),
      quantity: reader.readInt(),
      price: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, OrderItemModel obj) {
    writer
      ..writeString(obj.sku)
      ..writeString(obj.name)
      ..writeInt(obj.quantity)
      ..writeDouble(obj.price);
  }
}

class OrderTimelineAdapter extends TypeAdapter<OrderTimeline> {
  @override
  final int typeId = 2;

  @override
  OrderTimeline read(BinaryReader reader) {
    return OrderTimeline(
      status: reader.readString(),
      timestamp: DateTime.parse(reader.readString()),
      updatedBy: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, OrderTimeline obj) {
    writer
      ..writeString(obj.status)
      ..writeString(obj.timestamp.toIso8601String())
      ..writeString(obj.updatedBy);
  }
}

class OrderModelAdapter extends TypeAdapter<OrderModel> {
  @override
  final int typeId = 3;

  @override
  OrderModel read(BinaryReader reader) {
    final id = reader.readString();
    final orderNumber = reader.readString();
    final customer = reader.read() as CustomerModel;
    final itemsList = reader.readList();
    final items = itemsList.cast<OrderItemModel>();
    final amount = reader.readDouble();
    final status = reader.readString();
    final assignedEmployee = reader.readString();
    final createdAt = DateTime.parse(reader.readString());
    final updatedAt = DateTime.parse(reader.readString());
    final version = reader.readInt();
    final timelineList = reader.readList();
    final timeline = timelineList.cast<OrderTimeline>();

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

  @override
  void write(BinaryWriter writer, OrderModel obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.orderNumber)
      ..write(obj.customer)
      ..writeList(obj.items)
      ..writeDouble(obj.amount)
      ..writeString(obj.status)
      ..writeString(obj.assignedEmployee)
      ..writeString(obj.createdAt.toIso8601String())
      ..writeString(obj.updatedAt.toIso8601String())
      ..writeInt(obj.version)
      ..writeList(obj.timeline);
  }
}

class QueueItemModelAdapter extends TypeAdapter<QueueItemModel> {
  @override
  final int typeId = 4;

  @override
  QueueItemModel read(BinaryReader reader) {
    final id = reader.readString();
    final entityType = reader.readString();
    final entityId = reader.readString();
    final operation = reader.readString();
    final payloadMap = reader.readMap();
    final payload = Map<String, dynamic>.from(payloadMap);
    final createdAt = DateTime.parse(reader.readString());
    final retryCount = reader.readInt();
    final status = reader.readString();

    return QueueItemModel(
      id: id,
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: payload,
      createdAt: createdAt,
      retryCount: retryCount,
      status: status,
    );
  }

  @override
  void write(BinaryWriter writer, QueueItemModel obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.entityType)
      ..writeString(obj.entityId)
      ..writeString(obj.operation)
      ..writeMap(obj.payload)
      ..writeString(obj.createdAt.toIso8601String())
      ..writeInt(obj.retryCount)
      ..writeString(obj.status);
  }
}

class EmployeeModelAdapter extends TypeAdapter<EmployeeModel> {
  @override
  final int typeId = 5;

  @override
  EmployeeModel read(BinaryReader reader) {
    return EmployeeModel(
      id: reader.readString(),
      name: reader.readString(),
      role: reader.readString(),
      department: reader.readString(),
      createdAt: DateTime.parse(reader.readString()),
    );
  }

  @override
  void write(BinaryWriter writer, EmployeeModel obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.name)
      ..writeString(obj.role)
      ..writeString(obj.department)
      ..writeString(obj.createdAt.toIso8601String());
  }
}

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 6;

  @override
  SettingsModel read(BinaryReader reader) {
    return SettingsModel(
      themeMode: reader.readString(),
      lastSyncTime: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeString(obj.themeMode)
      ..writeString(obj.lastSyncTime ?? '');
  }
}
