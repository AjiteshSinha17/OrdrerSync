import 'package:dio/dio.dart';
import 'package:test_app/core/network/exceptions.dart';
import 'package:test_app/core/network/failures.dart';
import 'package:test_app/core/utils/app_logger.dart';

/// ErrorHandler static utility to convert network/cache exceptions to Failure types.
class ErrorHandler {
  ErrorHandler._();

  /// Converts exceptions and errors (like DioException or local exceptions) to Failures.
  static Failure handle(dynamic error) {
    AppLogger.error('ErrorHandler captured error', error);

    if (error is DioException) {
      return _handleDioError(error);
    }

    if (error is ServerException) {
      return ServerFailure(
        message: error.message,
        statusCode: error.statusCode,
      );
    }

    if (error is CacheException) {
      return CacheFailure(error.message);
    }

    if (error is TimeoutException) {
      return TimeoutFailure(error.message);
    }

    if (error is NetworkException) {
      return NetworkFailure(error.message);
    }

    return UnknownFailure(error.toString());
  }

  static Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure('Network connection timed out');

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final responseData = error.response?.data;
        var message = 'Server error occurred';

        if (responseData is Map<String, dynamic>) {
          message =
              responseData['message'] as String? ??
              responseData['error'] as String? ??
              message;
        }

        return ServerFailure(message: message, statusCode: statusCode);

      case DioExceptionType.cancel:
        return const UnknownFailure('Request was cancelled');

      case DioExceptionType.connectionError:
        return const NetworkFailure('No Internet connection available');

      case DioExceptionType.badCertificate:
        return const ServerFailure(message: 'Invalid server certificate');

      case DioExceptionType.unknown:
      default:
        return UnknownFailure(error.message ?? 'Unknown network error');
    }
  }
}
