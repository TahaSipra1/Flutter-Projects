import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';

typedef TokenReader = Future<String?> Function();

/// Centralized Dio HTTP client with auth headers, timeout configuration, and error mapping.
class DioClient {
  DioClient({
    String? baseUrl,
    this.readToken,
  }) : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? ApiConstants.defaultBaseUrl,
            connectTimeout: ApiConstants.connectTimeout,
            receiveTimeout: ApiConstants.receiveTimeout,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await readToken?.call();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenReader? readToken;

  Dio get dio => _dio;

  String get baseUrl => _dio.options.baseUrl;

  void updateBaseUrl(String newBaseUrl) {
    final normalized = newBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (normalized.isNotEmpty) {
      _dio.options.baseUrl = normalized;
    }
  }

  /// Maps Dio errors and Next.js `{ error: { code, message, details } }` payloads to AppException.
  static AppException mapError(Object error) {
    if (error is AppException) return error;

    if (error is DioException) {
      if (error.type == DioExceptionType.cancel) {
        return const AppException(
          message: 'Request cancelled by user.',
          code: 'cancelled',
        );
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return const AppException(
          message: 'Request timed out. Verify your GRIO backend is running and responsive.',
          code: 'timeout_error',
        );
      }
      if (error.type == DioExceptionType.connectionError) {
        return const AppException(
          message:
              'Unable to reach the GRIO backend server. Check the API Base URL in Settings.',
          code: 'connection_error',
        );
      }

      final response = error.response;
      if (response != null) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['error'] is Map) {
          final errMap = data['error'] as Map;
          final rawDetails = errMap['details'];
          List<ValidationIssue>? details;
          if (rawDetails is List) {
            details = rawDetails
                .whereType<Map>()
                .map((m) => ValidationIssue.fromJson(Map<String, dynamic>.from(m)))
                .toList();
          }
          return AppException(
            message: (errMap['message'] ?? 'Server error ${response.statusCode}')
                .toString(),
            code: (errMap['code'] ?? 'api_error').toString(),
            statusCode: response.statusCode,
            details: details,
          );
        }
        return AppException(
          message: 'Server returned status ${response.statusCode ?? 'unknown'}',
          code: 'http_error',
          statusCode: response.statusCode,
        );
      }

      return AppException(
        message: error.message ?? 'Network communication failed.',
        code: 'network_error',
      );
    }

    return const AppException(
      message: 'Something went wrong while communicating with GRIO.',
      code: 'unknown_error',
    );
  }
}
