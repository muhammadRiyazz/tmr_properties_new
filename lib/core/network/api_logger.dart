import 'dart:convert';
import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiLogItem {
  final DateTime timestamp;
  final String method;
  final String url;
  final Map<String, dynamic>? queryParams;
  final Map<String, dynamic>? headers;
  final dynamic requestBody;
  final int? statusCode;
  final dynamic responseBody;
  final int? durationMs;
  final String? error;

  ApiLogItem({
    required this.timestamp,
    required this.method,
    required this.url,
    this.queryParams,
    this.headers,
    this.requestBody,
    this.statusCode,
    this.responseBody,
    this.durationMs,
    this.error,
  });

  bool get isSuccess => statusCode != null && statusCode! >= 200 && statusCode! < 300 && error == null;
}

class ApiLoggingInterceptor extends Interceptor {
  static final List<ApiLogItem> logHistory = [];
  static const int maxHistory = 100;

  final Map<String, DateTime> _requestTimestamps = {};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final startTime = DateTime.now();
    _requestTimestamps[options.uri.toString()] = startTime;

    final fullUrl = options.uri.toString();
    final method = options.method.toUpperCase();

    final buffer = StringBuffer();
    buffer.writeln('\n┌──────────────────────── [API REQUEST] ────────────────────────');
    buffer.writeln('│ URL: $method $fullUrl');
    buffer.writeln('│ Base: ${options.baseUrl}');
    buffer.writeln('│ Path: ${options.path}');

    if (options.queryParameters.isNotEmpty) {
      buffer.writeln('│ Query Params: ${_prettyFormat(options.queryParameters)}');
    }

    if (options.headers.isNotEmpty) {
      // Create sanitized copy of headers
      final sanitizedHeaders = Map<String, dynamic>.from(options.headers);
      buffer.writeln('│ Headers: ${_prettyFormat(sanitizedHeaders)}');
    }

    if (options.data != null) {
      if (options.data is FormData) {
        final formData = options.data as FormData;
        final fields = formData.fields.map((e) => '${e.key}: ${e.value}').toList();
        final files = formData.files.map((e) => '${e.key}: ${e.value.filename} (${e.value.length} bytes)').toList();
        buffer.writeln('│ FormData Fields: $fields');
        buffer.writeln('│ FormData Files: $files');
      } else {
        buffer.writeln('│ Request Body:\n${_formatBody(options.data)}');
      }
    } else {
      buffer.writeln('│ Request Body: (empty)');
    }
    buffer.writeln('└───────────────────────────────────────────────────────────────');

    _printLong(buffer.toString());
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final uriStr = response.requestOptions.uri.toString();
    final startTime = _requestTimestamps.remove(uriStr);
    final durationMs = startTime != null ? DateTime.now().difference(startTime).inMilliseconds : null;

    final fullUrl = response.requestOptions.uri.toString();
    final method = response.requestOptions.method.toUpperCase();
    final statusCode = response.statusCode ?? 200;

    final buffer = StringBuffer();
    buffer.writeln('\n┌────────────────── [API RESPONSE ($statusCode)] ──────────────────');
    buffer.writeln('│ URL: $method $fullUrl');
    buffer.writeln('│ Status: $statusCode ${response.statusMessage ?? ''}');
    if (durationMs != null) {
      buffer.writeln('│ Elapsed: ${durationMs}ms');
    }

    buffer.writeln('│ Response Body:\n${_formatBody(response.data)}');
    buffer.writeln('└───────────────────────────────────────────────────────────────');

    _printLong(buffer.toString());

    // Record in history
    _addLog(
      ApiLogItem(
        timestamp: DateTime.now(),
        method: method,
        url: fullUrl,
        queryParams: response.requestOptions.queryParameters,
        headers: response.requestOptions.headers,
        requestBody: response.requestOptions.data,
        statusCode: statusCode,
        responseBody: response.data,
        durationMs: durationMs,
      ),
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final uriStr = err.requestOptions.uri.toString();
    final startTime = _requestTimestamps.remove(uriStr);
    final durationMs = startTime != null ? DateTime.now().difference(startTime).inMilliseconds : null;

    final fullUrl = err.requestOptions.uri.toString();
    final method = err.requestOptions.method.toUpperCase();
    final statusCode = err.response?.statusCode;

    final buffer = StringBuffer();
    buffer.writeln('\n┌────────────────── [API ERROR (${statusCode ?? 'ERR'})] ──────────────────');
    buffer.writeln('│ URL: $method $fullUrl');
    buffer.writeln('│ Error Type: ${err.type}');
    buffer.writeln('│ Message: ${err.message}');
    if (statusCode != null) {
      buffer.writeln('│ HTTP Status: $statusCode');
    }
    if (durationMs != null) {
      buffer.writeln('│ Elapsed: ${durationMs}ms');
    }

    if (err.response?.data != null) {
      buffer.writeln('│ Error Response Body:\n${_formatBody(err.response?.data)}');
    }
    buffer.writeln('└───────────────────────────────────────────────────────────────');

    _printLong(buffer.toString());

    // Record in history
    _addLog(
      ApiLogItem(
        timestamp: DateTime.now(),
        method: method,
        url: fullUrl,
        queryParams: err.requestOptions.queryParameters,
        headers: err.requestOptions.headers,
        requestBody: err.requestOptions.data,
        statusCode: statusCode,
        responseBody: err.response?.data,
        durationMs: durationMs,
        error: err.message ?? err.toString(),
      ),
    );

    handler.next(err);
  }

  static void _addLog(ApiLogItem item) {
    logHistory.insert(0, item);
    if (logHistory.length > maxHistory) {
      logHistory.removeLast();
    }
  }

  static String _prettyFormat(dynamic object) {
    try {
      if (object is Map || object is List) {
        return const JsonEncoder.withIndent('  ').convert(object);
      }
      return object.toString();
    } catch (_) {
      return object.toString();
    }
  }

  static String _formatBody(dynamic data) {
    if (data == null) return '│   (null)';
    try {
      String pretty;
      if (data is Map || data is List) {
        pretty = const JsonEncoder.withIndent('  ').convert(data);
      } else if (data is String) {
        try {
          final parsed = jsonDecode(data);
          pretty = const JsonEncoder.withIndent('  ').convert(parsed);
        } catch (_) {
          pretty = data;
        }
      } else {
        pretty = data.toString();
      }

      final lines = pretty.split('\n');
      if (lines.length > 80) {
        // Prevent flood for huge responses while preserving head & tail
        final head = lines.take(50).map((l) => '│   $l').join('\n');
        final tail = lines.skip(lines.length - 20).map((l) => '│   $l').join('\n');
        return '$head\n│   ... [${lines.length - 70} lines truncated in log view] ...\n$tail';
      }
      return lines.map((l) => '│   $l').join('\n');
    } catch (_) {
      return '│   $data';
    }
  }

  static void _printLong(String text) {
    if (kDebugMode) {
      developer.log(text, name: 'TMRProperties.API');
      // Also use debugPrint in 1000-char chunks for consoles that do not show developer.log:
      const chunkSize = 1000;
      for (int i = 0; i < text.length; i += chunkSize) {
        final end = (i + chunkSize < text.length) ? i + chunkSize : text.length;
        debugPrint(text.substring(i, end));
      }
    }
  }
}
