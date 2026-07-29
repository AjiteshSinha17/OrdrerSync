import 'package:test_app/core/network/api_client.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';

abstract class OrderRemoteDataSource {
  Future<List<OrderModel>> getOrders({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
    String? employee,
  });

  Future<OrderModel> getOrderById(String id);

  /// Updates status on the server. Returns a map with 'status', 'updatedAt', 'version'.
  Future<Map<String, dynamic>> updateOrderStatus(String id, String status);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  OrderRemoteDataSourceImpl(this.apiClient);
  final ApiClient apiClient;

  @override
  Future<List<OrderModel>> getOrders({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
    String? employee,
  }) async {
    final queryParams = <String, dynamic>{'page': page, 'limit': limit};

    if (status != null && status != 'All') {
      queryParams['status'] = status;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (employee != null && employee.isNotEmpty) {
      queryParams['employee'] = employee;
    }

    final response = await apiClient.get<Map<String, dynamic>>(
      '/api/v1/orders',
      queryParameters: queryParams,
    );

    final responseData = response.data;
    if (responseData != null && responseData['success'] == true) {
      final list = responseData['data'] as List<dynamic>? ?? [];
      return list
          .map((order) => OrderModel.fromJson(order as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(responseData?['message'] ?? 'Failed to fetch orders');
    }
  }

  @override
  Future<OrderModel> getOrderById(String id) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/api/v1/orders/$id',
    );

    final responseData = response.data;
    if (responseData != null && responseData['success'] == true) {
      return OrderModel.fromJson(responseData['data'] as Map<String, dynamic>);
    } else {
      throw Exception(responseData?['message'] ?? 'Order not found');
    }
  }

  @override
  Future<Map<String, dynamic>> updateOrderStatus(
    String id,
    String status,
  ) async {
    final response = await apiClient.patch<Map<String, dynamic>>(
      '/api/v1/orders/$id',
      data: {'status': status},
    );

    final responseData = response.data;
    if (responseData != null && responseData['success'] == true) {
      return responseData['data'] as Map<String, dynamic>;
    } else {
      throw Exception(
        responseData?['message'] ?? 'Failed to update order status',
      );
    }
  }
}
