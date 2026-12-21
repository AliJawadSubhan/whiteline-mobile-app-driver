// lib/core/api/dio_exception_extension.dart
import 'package:dio/dio.dart';

extension DioExceptionExtension on DioException {
  String getErrorMessage() {
    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.badResponse:
        return _handleBadResponse();
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  String _handleBadResponse() {
    final statusCode = response?.statusCode;
    final data = response?.data;

    // Check if response has a message field
    if (data is Map && data.containsKey('message')) {
      return data['message'].toString();
    }

    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your input.';
      case 401:
        return 'Unauthorized. Please login again.';
      case 403:
        return 'Access denied.';
      case 404:
        return 'Resource not found.';
      case 429:
        return 'Too many requests. Please wait a moment.';
      case 500:
        return 'Server error. Please try again later.';
      default:
        return 'Something went wrong. (Error: $statusCode)';
    }
  }
}
