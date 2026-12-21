// lib/core/api/dashboard_api_service.dart
import 'dart:developer';

import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/driver/dashboard_models.dart';
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:dio/dio.dart';

class DashboardApiService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  // Get driver dashboard data
  Future<DriverDashboardResponse> getDashboard() async {
    try {
      // Ensure token is set
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.get('/api/v1/drivers/dashboard');
      log("DASHBOARD API RESPONSE ${response.data}");
      if (response.statusCode == 200) {
        return DriverDashboardResponse.fromJson(response.data['data']);
      } else {
        throw ApiMessageException(
          'Failed to load dashboard: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Update driver availability status
  Future<bool> updateAvailability(String status) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      // Only allow 'online' or 'offline'
      if (status != 'online' && status != 'offline') {
        throw ApiMessageException(
          'Invalid status. Only "online" or "offline" are allowed.',
        );
      }

      final response = await _apiClient.put(
        '/api/v1/drivers/availability',
        data: {'availability_status': status},
      );

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 400) {
        // Handle specific error responses
        final message = response.data['message'] ?? 'Invalid status update';
        throw ApiMessageException(message);
      } else {
        throw ApiMessageException(
          'Failed to update availability: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      // Handle Dio errors
      if (e.response?.statusCode == 400) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('message')) {
          throw ApiMessageException(data['message']);
        }
        throw ApiMessageException('Cannot go offline while on a trip');
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Get notifications count
  Future<int> getUnreadNotificationCount() async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.get(
        '/api/v1/notifications/unread-count',
      );

      if (response.statusCode == 200) {
        return response.data['unread_count'] ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  Future<TripDetail?> getActiveTrip() async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) _apiClient.setAuthToken(token);

      final response = await _apiClient.get('/api/v1/drivers/trips/active');
      log("GET ACTIVE TRIP ${response.data}");
      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (data == null) return null;
        final trip = TripDetail.fromJson(data as Map<String, dynamic>);
        return trip;
      }

      // 404 → no active trip; treat as null, not an error
      if (response.statusCode == 404) return null;

      throw ApiMessageException(
        'Failed to load active trip: ${response.statusCode}',
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw ApiMessageException(e.getErrorMessage());
    }
  }
}
