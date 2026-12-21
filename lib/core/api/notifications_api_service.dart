// lib/core/api/notifications_api_service.dart
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/notification/notification_models.dart';
import 'package:dio/dio.dart';

class NotificationsApiService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  // Get notifications list
  Future<NotificationResponse> getNotifications({
    int limit = 20,
    int page = 1,
  }) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.get(
        '/api/v1/drivers/notifications',
        queryParams: {'limit': limit, 'page': page},
      );

      if (response.statusCode == 200) {
        return NotificationResponse.fromJson(response.data['data']);
      } else {
        throw ApiMessageException(
          'Failed to load notifications: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Get unread count (for bell badge)
  Future<int> getUnreadCount() async {
    try {
      final response = await getNotifications(limit: 1, page: 1);
      return response.unread;
    } catch (e) {
      return 0;
    }
  }

  // Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.patch(
        '/api/v1/drivers/notifications/$notificationId/read',
      );

      return response.statusCode == 200;
    } on DioException catch (e) {
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Mark all as read
  Future<bool> markAllAsRead() async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.patch(
        '/api/v1/drivers/notifications/read-all',
      );

      return response.statusCode == 200;
    } on DioException catch (e) {
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }
}
