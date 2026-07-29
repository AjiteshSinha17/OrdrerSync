import 'package:dio/dio.dart';
import 'package:test_app/core/constants/api_constants.dart';
import 'package:test_app/core/utils/app_logger.dart';

/// Custom Dio interceptor for request tracking, authorization, and timing logs.
class ApiInterceptor extends Interceptor {
  int _requestIdCounter = 0;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Track timing
    options.extra['startTime'] = DateTime.now().millisecondsSinceEpoch;

    // Attach request metadata
    _requestIdCounter++;
    final requestId =
        'REQ-$_requestIdCounter-${DateTime.now().millisecondsSinceEpoch}';
    options.headers[ApiConstants.headerRequestId] = requestId;
    options.headers[ApiConstants.headerDeviceType] =
        ApiConstants.deviceTypeMobile;
    options.headers['Content-Type'] = 'application/json';

    // Authorization header placeholder
    options.headers['Authorization'] = 'Bearer MOCK_TOKEN_AJITESH_0042';

    AppLogger.info(
      '🌐 REQUEST[$requestId] => PATH: ${options.path} | METHOD: ${options.method}\n'
      'HEADERS: ${options.headers}\n'
      'BODY: ${options.data}',
    );

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final requestId =
        response.requestOptions.headers[ApiConstants.headerRequestId] ??
        'UNKNOWN';
    final startTime = response.requestOptions.extra['startTime'] as int?;
    final duration = startTime != null
        ? DateTime.now().millisecondsSinceEpoch - startTime
        : 0;

    AppLogger.success(
      '📥 RESPONSE[$requestId] <= STATUS: ${response.statusCode} | TIME: ${duration}ms\n'
      'DATA: ${response.data}',
    );

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final requestId =
        err.requestOptions.headers[ApiConstants.headerRequestId] ?? 'UNKNOWN';
    final startTime = err.requestOptions.extra['startTime'] as int?;
    final duration = startTime != null
        ? DateTime.now().millisecondsSinceEpoch - startTime
        : 0;

    final errorMessage =
        (err.message != null && err.message!.isNotEmpty)
            ? err.message
            : (err.error?.toString() ?? err.type.name);

    final errorData = err.response?.data ?? err.error?.toString() ?? 'No response data';

    AppLogger.error(
      '❌ ERROR[$requestId] <= STATUS: ${err.response?.statusCode ?? 'N/A (${err.type.name})'} | TIME: ${duration}ms\n'
      'MESSAGE: $errorMessage\n'
      'ERROR_DATA: $errorData',
    );

    super.onError(err, handler);
  }
}
