import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/dialogs/session_expired_dialog.dart';
import 'package:dio/dio.dart';
import 'dart:developer' as developer;
import 'api_client.dart';

class AuthInterceptor extends Interceptor {
  final ApiClient apiClient;
  final PrefsManager _prefs = PrefsManager();

  // To prevent multiple refresh requests
  bool _isRefreshing = false;
  final List<
    ({
      RequestOptions options,
      ErrorInterceptorHandler handler,
      RequestInterceptorHandler? requestHandler,
    })
  >
  _failedRequests = [];

  AuthInterceptor(this.apiClient);

  // ---------------------------------------------------------------------------
  // Logging helpers
  // ---------------------------------------------------------------------------
  static const _tag = 'AuthInterceptor';

  void _log(String message) {
    developer.log(message, name: _tag);
  }

  void _logError(String message, [Object? error, StackTrace? stackTrace]) {
    developer.log(
      message,
      name: _tag,
      error: error,
      stackTrace: stackTrace,
      level: 1000,
    );
  }

  // ---------------------------------------------------------------------------
  // Interceptor overrides
  // ---------------------------------------------------------------------------
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = apiClient.getAuthToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      _log(
        '➡️ onRequest ${options.method} ${options.uri} — token attached '
        '($token)',
      );
    } else {
      _log('➡️ onRequest ${options.method} ${options.uri} — no token');
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode;
    _log(
      '⚠️ onError ${err.requestOptions.method} '
      '${err.requestOptions.uri} — status=$status type=${err.type}',
    );

    // Handle 401 Unauthorized - Token expired
    if (status == 401) {
      _log('🔒 401 detected — starting token refresh flow');
      _handleTokenRefresh(err, handler);
    } else {
      handler.next(err);
    }
  }

  // ---------------------------------------------------------------------------
  // Token refresh flow
  // ---------------------------------------------------------------------------
  Future<void> _handleTokenRefresh(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final uri = err.requestOptions.uri;

    // If a refresh is already in flight, queue this request and wait.
    if (_isRefreshing) {
      _log(
        '⏳ Refresh already in progress — queueing request: $uri '
        '(queue size before add: ${_failedRequests.length})',
      );
      _failedRequests.add((
        options: err.requestOptions,
        handler: handler,
        requestHandler: null,
      ));
      _log(
        '📥 Request queued: $uri (queue size now: '
        '${_failedRequests.length})',
      );
      return;
    }

    _log('🚀 Starting refresh (no refresh in progress). Triggered by: $uri');
    _isRefreshing = true;

    try {
      final refreshToken = _prefs.getRefreshToken();
      _log('🔑 Refresh token retrieved: $refreshToken');

      if (refreshToken.isEmpty) {
        _logError('❌ No refresh token stored — cannot refresh. Logging out.');
        _handleLogout(err, handler);
        return;
      }

      final dio = Dio(
        BaseOptions(
          baseUrl: err.requestOptions.baseUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      final refreshUrl = '${err.requestOptions.baseUrl}/api/v1/auth/refresh';
      _log('📡 Calling refresh endpoint: $refreshUrl');

      final response = await dio.post(
        '/api/v1/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      _log('📥 Refresh response status: ${response.statusCode}');
      _log('📥 Refresh response body: ${response.data}');

      final status = response.statusCode ?? 0;
      if (status >= 200 && status < 300) {
        final newAccessToken = response.data['data']['access_token'] as String;
        final newRefreshToken =
            response.data['data']['refresh_token'] as String;

        _log(
          '✅ Refresh succeeded. New access token: $newAccessToken, '
          'new refresh token: $newRefreshToken',
        );

        await _prefs.saveString(PrefsManager.accessTokenKey, newAccessToken);
        await _prefs.saveString(PrefsManager.refreshTokenKey, newRefreshToken);
        _log('💾 New tokens persisted to prefs');

        apiClient.setAuthToken(newAccessToken);
        _log('🔧 ApiClient auth token updated');

        // Retry every queued request with the new token.
        _log('🔁 Retrying ${_failedRequests.length} queued request(s)...');
        await _retryFailedRequests(newAccessToken);

        // Retry the request that triggered this refresh.
        _log('🔁 Retrying original request: $uri');
        final newRequest = await _retryRequest(
          err.requestOptions,
          newAccessToken,
        );
        _log(
          '✅ Original request retried successfully: $uri '
          '(status=${newRequest.statusCode})',
        );
        handler.resolve(newRequest);
      } else {
        _logError(
          '❌ Refresh endpoint returned non-200 '
          '(${response.statusCode}) — logging out.',
        );
        _handleLogout(err, handler);
      }
    } catch (e, st) {
      _logError('❌ Exception during token refresh — logging out.', e, st);
      _handleLogout(err, handler);
    } finally {
      // No matter which branch above ran (success, logout, or exception),
      // this flag and the queue always get cleared.
      _log(
        '🧹 Cleanup: _isRefreshing=false, clearing '
        '${_failedRequests.length} queued request(s)',
      );
      _isRefreshing = false;
      _failedRequests.clear();
    }
  }

  Future<void> _retryFailedRequests(String newToken) async {
    final failedRequests = List.from(_failedRequests);
    _failedRequests.clear();
    _log(
      '🔄 _retryFailedRequests: processing ${failedRequests.length} '
      'request(s) with token: $newToken',
    );

    for (var i = 0; i < failedRequests.length; i++) {
      final failed = failedRequests[i];
      final uri = failed.options.uri;
      try {
        _log('  ↪ [$i/${failedRequests.length}] retrying $uri');
        final response = await _retryRequest(failed.options, newToken);
        _log(
          '  ✅ [$i/${failedRequests.length}] retried $uri '
          '(status=${response.statusCode})',
        );
        failed.handler.resolve(response);
      } catch (e, st) {
        _logError(
          '  ❌ [$i/${failedRequests.length}] retry failed for $uri',
          e,
          st,
        );
        failed.handler.reject(e as DioException);
      }
    }
  }

  Future<Response> _retryRequest(
    RequestOptions options,
    String newToken,
  ) async {
    _log(
      '↪ _retryRequest ${options.method} ${options.uri} '
      'with token: $newToken',
    );

    // Clone the original request options
    final newOptions = options.copyWith(
      headers: {...options.headers, 'Authorization': 'Bearer $newToken'},
    );

    final dio = Dio(
      BaseOptions(
        baseUrl: options.baseUrl,
        connectTimeout: options.connectTimeout,
        receiveTimeout: options.receiveTimeout,
        headers: options.headers,
      ),
    );

    // Execute the request based on method
    switch (options.method.toUpperCase()) {
      case 'GET':
        return await dio.get(
          options.path,
          queryParameters: options.queryParameters,
          options: Options(
            headers: newOptions.headers,
            responseType: options.responseType,
          ),
        );
      case 'POST':
        return await dio.post(
          options.path,
          data: options.data,
          queryParameters: options.queryParameters,
          options: Options(
            headers: newOptions.headers,
            responseType: options.responseType,
          ),
        );
      case 'PUT':
        return await dio.put(
          options.path,
          data: options.data,
          queryParameters: options.queryParameters,
          options: Options(
            headers: newOptions.headers,
            responseType: options.responseType,
          ),
        );
      case 'DELETE':
        return await dio.delete(
          options.path,
          queryParameters: options.queryParameters,
          options: Options(
            headers: newOptions.headers,
            responseType: options.responseType,
          ),
        );
      default:
        _logError('❌ Unsupported HTTP method: ${options.method}');
        throw DioException(
          requestOptions: options,
          error: 'Unsupported HTTP method: ${options.method}',
        );
    }
  }

  void _handleLogout(DioException err, ErrorInterceptorHandler handler) {
    _log('🚪 _handleLogout triggered — clearing auth data');

    // Clear all auth data
    _prefs.clearAuthData();
    apiClient.clearAuthToken();
    _log('🗑️ Auth data cleared');

    // 🔴 Show the session-expired dialog
    SessionExpiredDialog.show();

    // Still pass the error along so any awaiting code can react
    handler.next(err);
  }
}
