import 'package:dio/dio.dart';
import 'package:test_app/core/constants/api_constants.dart';
import 'package:test_app/core/network/api_interceptor.dart';

/// HTTP client wrapping Dio with centralized request handling and JSON parsing.
class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? Dio() {
    if (_dio.options.baseUrl.isEmpty) {
      _dio.options.baseUrl = ApiConstants.baseUrl;
    }
    _dio.options.connectTimeout ??= const Duration(
      milliseconds: ApiConstants.connectTimeout,
    );
    _dio.options.receiveTimeout ??= const Duration(
      milliseconds: ApiConstants.receiveTimeout,
    );
    if (!_dio.interceptors.any((i) => i is ApiInterceptor)) {
      _dio.interceptors.add(ApiInterceptor());
    }
  }

  final Dio _dio;

  /// Sends a GET request to the given [path].
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException {
      rethrow;
    }
  }

  /// Sends a POST request to the given [path].
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException {
      rethrow;
    }
  }

  /// Sends a PATCH request to the given [path].
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException {
      rethrow;
    }
  }

  /// Sends a PUT request to the given [path].
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException {
      rethrow;
    }
  }

  /// Sends a DELETE request to the given [path].
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException {
      rethrow;
    }
  }
}
