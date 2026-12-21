import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:dio/dio.dart';
import 'auth_interceptor.dart';
import 'error_interceptor.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late Dio _dio;
  String? _authToken;

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    _initializeDio();
  }

  void _initializeDio() {
    final baseOptions = BaseOptions(
      baseUrl: 'https://api.whitelineglobal.com',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    _dio = Dio(baseOptions);

    // Add interceptors
    _dio.interceptors.add(AuthInterceptor(this));
    _dio.interceptors.add(ErrorInterceptor());
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseBody: true,
      ),
    );
  }

  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  String? getAuthToken() => _authToken;

  // API Methods
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    try {
      return await _dio.get(path, queryParameters: queryParams);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await _dio.put(path, data: data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> patch(String path, {dynamic data}) async {
    try {
      return await _dio.patch(path, data: data);
    } on DioException catch (e) {
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> delete(String path) async {
    try {
      return await _dio.delete(path);
    } on DioException catch (e) {
      // Handle Dio errors and extract message from response
      String errorMessage = 'Request failed';
      if (e.response != null) {
        final data = e.response!.data;
        if (data is Map<String, dynamic>) {
          if (data.containsKey('message')) {
            errorMessage = data['message'].toString();
          }
        }
      } else {
        errorMessage = e.message ?? 'Network error';
      }
      throw ApiMessageException(errorMessage);
    } catch (e) {
      rethrow;
    }
  }
}

class ApiMessageException implements Exception {
  final String message;
  const ApiMessageException(this.message);
  @override
  String toString() => message; // no "Exception:" prefix
}
