import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../services/storage_service.dart';
import 'api_logger.dart';
import 'exceptions.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  /// Optional global hook triggered when an authenticated request returns 401.
  static void Function()? onUnauthorized;

  late final Dio dio;

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(seconds: 25),
        sendTimeout: const Duration(seconds: 25),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // 1. Auth token interceptor
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = StorageService.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );

    // 2. Comprehensive API Logger interceptor for all requests, responses, errors & URLs
    dio.interceptors.add(ApiLoggingInterceptor());
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return _normalizeResponseData(response.data, path);
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      _handleDioError(e, path);
    } on SocketException {
      throw NetworkException();
    } on HandshakeException {
      throw NetworkException(message: 'Unable to establish a secure connection. Check your network.');
    } catch (e) {
      throw ApiException(message: 'Unexpected error occurred. Please try again.');
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return _normalizeResponseData(response.data, path);
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      _handleDioError(e, path);
    } on SocketException {
      throw NetworkException();
    } on HandshakeException {
      throw NetworkException(message: 'Unable to establish a secure connection. Check your network.');
    } catch (e) {
      throw ApiException(message: 'Unexpected error occurred. Please try again.');
    }
  }

  Map<String, dynamic> _normalizeResponseData(dynamic raw, String path) {
    Map<String, dynamic>? map;
    if (raw is Map<String, dynamic>) {
      map = raw;
    } else if (raw is Map) {
      map = Map<String, dynamic>.from(raw);
    } else if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw.trim());
        if (decoded is Map) {
          map = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        throw ServerException(message: 'Received an unexpected response from the server.');
      }
    }

    if (map == null) {
      throw ServerException(message: 'Empty or invalid response received from server.');
    }

    final statusStr = map['status']?.toString().toUpperCase() ?? '';
    final msg = map['message']?.toString() ?? '';
    if (statusStr == 'FAILED' &&
        msg.toLowerCase().contains('unauthorized') &&
        !path.contains('/auth/login')) {
      onUnauthorized?.call();
      throw UnauthorizedException(message: msg.isNotEmpty ? msg : 'Session expired. Please log in again.');
    }

    return map;
  }

  Never _handleDioError(DioException error, String path) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      throw NetworkException(message: 'Connection timed out. Please check your internet and try again.');
    }

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.badCertificate) {
      throw NetworkException(message: 'Unable to connect to the server. Check your internet connection.');
    }

    if (error.type == DioExceptionType.cancel) {
      throw ApiException(message: 'Request was cancelled.');
    }

    if (error.type == DioExceptionType.unknown &&
        (error.error is SocketException ||
            error.error is HandshakeException ||
            error.error is HttpException)) {
      throw NetworkException();
    }

    final httpCode = error.response?.statusCode;
    final rawData = error.response?.data;

    Map<String, dynamic>? dataMap;
    if (rawData is Map<String, dynamic>) {
      dataMap = rawData;
    } else if (rawData is Map) {
      dataMap = Map<String, dynamic>.from(rawData);
    } else if (rawData is String && rawData.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(rawData.trim());
        if (decoded is Map) {
          dataMap = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    if (dataMap != null) {
      final message = dataMap['message']?.toString() ?? 'Something went wrong';
      final statusCode = dataMap['statusCode'] is int
          ? dataMap['statusCode'] as int
          : int.tryParse(dataMap['statusCode']?.toString() ?? '1') ?? 1;

      if ((httpCode == 401 || message.toLowerCase().contains('unauthorized')) &&
          !path.contains('/auth/login')) {
        onUnauthorized?.call();
        throw UnauthorizedException(message: message);
      }

      throw ApiException(
        message: message,
        statusCode: statusCode,
        data: dataMap['data'],
      );
    }

    if (httpCode == 401 && !path.contains('/auth/login')) {
      onUnauthorized?.call();
      throw UnauthorizedException();
    }

    if (httpCode != null && httpCode >= 500) {
      throw ServerException(
        message: 'Server error ($httpCode). Please try again in a moment.',
        statusCode: httpCode,
      );
    }

    if (httpCode == 404) {
      throw ApiException(
        message: 'Requested service endpoint was not found (404).',
        statusCode: 404,
      );
    }

    throw NetworkException(
      message: 'Network error occurred. Please check your internet connection.',
    );
  }
}
