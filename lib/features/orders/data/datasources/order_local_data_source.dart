import 'package:hive/hive.dart';
import 'package:test_app/core/constants/storage_constants.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';

abstract class OrderLocalDataSource {
  Future<List<OrderModel>> getOrders({
    String? status,
    String? search,
    String? employee,
  });

  Future<OrderModel?> getOrderById(String id);

  Future<void> saveOrders(List<OrderModel> orders);

  Future<void> saveOrder(OrderModel order);
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  @override
  Future<List<OrderModel>> getOrders({
    String? status,
    String? search,
    String? employee,
  }) async {
    final box = Hive.box<dynamic>(StorageConstants.boxOrders);
    var list = box.values.cast<OrderModel>().toList();

    // 1. Search locally by Order Number, Customer Name, Phone, and Item SKUs/Names
    if (search != null && search.isNotEmpty) {
      final query = search.toLowerCase();
      list = list.where((o) {
        final matchesNum = o.orderNumber.toLowerCase().contains(query);
        final matchesCust = o.customer.name.toLowerCase().contains(query);
        final matchesPhone = o.customer.phone.toLowerCase().contains(query);
        final matchesItems = o.items.any(
          (item) =>
              item.sku.toLowerCase().contains(query) ||
              item.name.toLowerCase().contains(query),
        );
        return matchesNum || matchesCust || matchesPhone || matchesItems;
      }).toList();
    }

    // 2. Filter locally by Status (ignoring "All")
    if (status != null && status != 'All') {
      list = list
          .where((o) => o.status.toLowerCase() == status.toLowerCase())
          .toList();
    }

    // 3. Filter locally by Employee
    if (employee != null && employee.isNotEmpty) {
      final empLower = employee.toLowerCase();
      list = list
          .where((o) => o.assignedEmployee.toLowerCase() == empLower)
          .toList();
    }

    // 4. Default Sort by createdAt descending
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return list;
  }

  @override
  Future<OrderModel?> getOrderById(String id) async {
    final box = Hive.box<dynamic>(StorageConstants.boxOrders);
    final data = box.get(id);
    if (data is OrderModel) return data;
    return null;
  }

  @override
  Future<void> saveOrders(List<OrderModel> orders) async {
    final box = Hive.box<dynamic>(StorageConstants.boxOrders);
    // Overlay or add individual orders
    for (final order in orders) {
      await box.put(order.id, order);
    }
  }

  @override
  Future<void> saveOrder(OrderModel order) async {
    final box = Hive.box<dynamic>(StorageConstants.boxOrders);
    await box.put(order.id, order);
  }
}
