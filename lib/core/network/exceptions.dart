class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;
  final bool isNetworkError;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
    this.isNetworkError = false,
  });

  @override
  String toString() => message;
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({
    super.message = 'Session expired. Please log in again.',
  }) : super(statusCode: 401);
}

class NetworkException extends ApiException {
  NetworkException({
    super.message = 'No internet connection. Please check your network and try again.',
  }) : super(isNetworkError: true);
}

class ServerException extends ApiException {
  ServerException({
    super.message = 'Server is temporarily unavailable. Please try again later.',
    super.statusCode,
  });
}
