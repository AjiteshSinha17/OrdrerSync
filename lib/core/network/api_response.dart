/// Reusable API response wrapper.
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.errorCode,
  });

  /// Factory constructor to parse standard API response structure.
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? true,
      message: json['message'] as String?,
      errorCode: json['errorCode'] as String?,
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }

  /// Raw or parsed data of type T.
  final T? data;

  /// Human friendly message (e.g. from backend).
  final String? message;

  /// Flag indicating success.
  final bool success;

  /// Custom error code if any.
  final String? errorCode;
}
