class ApiResponse<T> {
  final String status;
  final int statusCode;
  final String message;
  final T? data;

  ApiResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    this.data,
  });

  bool get isSuccess => status.toUpperCase() == 'SUCCESS' && statusCode == 0;

  factory ApiResponse.fromJson(
    dynamic json,
    T Function(dynamic json)? fromJsonT,
  ) {
    if (json is! Map) {
      return ApiResponse<T>(
        status: 'FAILED',
        statusCode: 1,
        message: 'Invalid server response format',
        data: null,
      );
    }
    final map = json is Map<String, dynamic> ? json : Map<String, dynamic>.from(json);
    return ApiResponse<T>(
      status: map['status']?.toString() ?? 'FAILED',
      statusCode: map['statusCode'] is int
          ? map['statusCode'] as int
          : int.tryParse(map['statusCode']?.toString() ?? '1') ?? 1,
      message: map['message']?.toString() ?? '',
      data: (map['data'] != null && fromJsonT != null)
          ? fromJsonT(map['data'])
          : map['data'] as T?,
    );
  }
}
