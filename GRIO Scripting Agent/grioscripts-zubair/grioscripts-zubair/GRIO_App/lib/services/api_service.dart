import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import '../core/constants/api_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/network/dio_client.dart';

/// Central API client wrapping Dio with `connectivity_plus` pre-checks,
/// 20s timeouts, 3-attempt exponential-backoff retries, and `/health` cold-start wake-up.
class ApiService {
  ApiService(this._client);

  final DioClient _client;

  DioClient get client => _client;

  String get baseUrl => _client.baseUrl;

  void setBaseUrl(String url) {
    _client.updateBaseUrl(url);
  }

  /// Checks whether the device has an active network interface via `connectivity_plus`.
  Future<bool> hasDeviceConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.isNotEmpty &&
          !results.every((r) => r == ConnectivityResult.none);
    } on MissingPluginException {
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Calls `/health` (falling back to `/api/health`) to wake sleeping cloud backends
  /// before retrying failed requests.
  Future<bool> wakeBackend({
    Duration settleDelay = const Duration(milliseconds: 900),
  }) async {
    for (final path in const [
      ApiConstants.healthPath,
      ApiConstants.apiHealthPath,
    ]) {
      try {
        final res = await _client.dio.get<dynamic>(
          path,
          options: Options(
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 20),
          ),
        );
        if (res.statusCode != null &&
            res.statusCode! >= 200 &&
            res.statusCode! < 300) {
          await Future<void>.delayed(settleDelay);
          return true;
        }
      } catch (_) {
        // Try fallback path
      }
    }
    return false;
  }

  /// Retries transient network errors, timeouts, and 502/503/504 responses up to 3 attempts
  /// with exponential backoff and an automatic `/health` wake-up after the first failure.
  Future<Response<T>> _executeWithRetry<T>(
    Future<Response<T>> Function() operation, {
    int maxAttempts = 3,
  }) async {
    if (!await hasDeviceConnectivity()) {
      throw const AppException(
        message:
            'You appear to be offline. Turn on Wi-Fi or mobile data and try again.',
        code: 'connection_error',
      );
    }

    var attempt = 0;
    while (true) {
      attempt++;
      try {
        return await operation();
      } catch (e) {
        final mapped = DioClient.mapError(e);
        final isTransientStatus = mapped.statusCode == 502 ||
            mapped.statusCode == 503 ||
            mapped.statusCode == 504;

        if (attempt < maxAttempts &&
            (mapped.isNetworkError || isTransientStatus)) {
          if (attempt == 1) {
            await wakeBackend(settleDelay: const Duration(milliseconds: 700));
          } else {
            await Future<void>.delayed(
              Duration(milliseconds: 700 * (1 << (attempt - 1))),
            );
          }
          continue;
        }
        throw mapped;
      }
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    int maxRetries = 3,
  }) {
    return _executeWithRetry<T>(
      () => _client.dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      ),
      maxAttempts: maxRetries,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Options? options,
    CancelToken? cancelToken,
    int maxAttempts = 3,
  }) {
    return _executeWithRetry<T>(
      () => _client.dio.post<T>(
        path,
        data: data,
        options: options,
        cancelToken: cancelToken,
      ),
      maxAttempts: maxAttempts,
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Options? options,
    int maxRetries = 3,
  }) {
    return _executeWithRetry<T>(
      () => _client.dio.put<T>(
        path,
        data: data,
        options: options,
      ),
      maxAttempts: maxRetries,
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    Options? options,
    int maxRetries = 3,
  }) {
    return _executeWithRetry<T>(
      () => _client.dio.delete<T>(
        path,
        options: options,
      ),
      maxAttempts: maxRetries,
    );
  }

  /// Verifies reachability via `/health` (fallback `/api/health`) and reports exact
  /// latency & DB health or the clear reason for failure.
  Future<({bool reachable, int? latencyMs, String message})>
      testConnection() async {
    if (!await hasDeviceConnectivity()) {
      return (
        reachable: false,
        latencyMs: null,
        message:
            'No internet connection on device. Enable Wi-Fi or mobile data and try again.',
      );
    }

    final stopwatch = Stopwatch()..start();
    AppException? lastError;

    for (final path in const [
      ApiConstants.healthPath,
      ApiConstants.apiHealthPath,
    ]) {
      try {
        final res = await _client.dio.get<dynamic>(
          path,
          options: Options(
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 20),
          ),
        );
        stopwatch.stop();
        if (res.statusCode != null &&
            res.statusCode! >= 200 &&
            res.statusCode! < 300) {
          final data = res.data;
          final dbStatus = data is Map ? data['database']?.toString() : null;
          final dbInfo = dbStatus == 'connected' ? ' • DB connected' : '';
          return (
            reachable: true,
            latencyMs: stopwatch.elapsedMilliseconds,
            message:
                'Connected to GRIO backend (${stopwatch.elapsedMilliseconds} ms$dbInfo)',
          );
        }
      } catch (e) {
        lastError = DioClient.mapError(e);
      }
    }

    stopwatch.stop();
    if (lastError != null) {
      return (
        reachable: false,
        latencyMs: null,
        message: AppException.userFriendly(
          lastError,
          fallback:
              'Unable to reach the configured backend URL. Verify it is live over HTTPS.',
        ),
      );
    }

    return (
      reachable: false,
      latencyMs: null,
      message: 'Backend health check failed. Please verify the Settings URL.',
    );
  }
}
