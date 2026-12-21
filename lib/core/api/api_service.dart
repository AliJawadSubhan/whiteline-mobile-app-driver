import 'dart:convert';
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/support_info.dart';
import 'package:dio/dio.dart';
import 'dart:convert';

import 'package:customerapp/models/vehicle/vehicle_class.dart';
import 'package:customerapp/models/vehicle/vehicle_model.dart';

class ApiService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  void initializeAuthToken() {
    final token = _prefs.getAccessToken();
    if (token.isNotEmpty) {
      _apiClient.setAuthToken(token);
    }
  }

  // Get vehicle classes
  Future<List<VehicleClass>> getVehicleClasses() async {
    try {
      final response = await _apiClient.get(
        '/api/v1/customers/vehicle-classes',
      );

      print('Response Status: ${response.statusCode}');
      print('Response Data: ${response.data}');

      final jsonResponse = response.data as Map<String, dynamic>;

      // Manually parse the response
      if (jsonResponse['success'] == true) {
        final dataList = jsonResponse['data'] as List;
        final classes = dataList
            .map((item) => VehicleClass.fromJson(item))
            .toList();
        print('Loaded ${classes.length} vehicle classes');
        return classes;
      } else {
        throw ApiMessageException(
          jsonResponse['message'] ?? 'Failed to load vehicle classes',
        );
      }
    } catch (e) {
      print('Error in getVehicleClasses: $e');
      rethrow;
    }
  }

  Future<List<Vehicle>> getVehiclesByClassId(String classId) async {
    try {
      final response = await _apiClient.get(
        '/api/v1/customers/vehicle-classes/$classId/vehicles',
      );

      print('Response Status: ${response.statusCode}');
      print('Response Data: ${response.data}');

      final jsonResponse = response.data as Map<String, dynamic>;

      if (jsonResponse['success'] == true) {
        final dataList = jsonResponse['data'] as List;
        final vehicles = dataList
            .map((item) => Vehicle.fromJson(item))
            .toList();
        print('Loaded ${vehicles.length} vehicles');
        return vehicles;
      } else {
        throw ApiMessageException(
          jsonResponse['message'] ?? 'Failed to load vehicles',
        );
      }
    } catch (e) {
      print('Error in getVehiclesByClassId: $e');
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // SUPPORT — GET /api/v1/drivers/support
  // ═══════════════════════════════════════════════════════════════════
  Future<SupportInfo> getSupportInfo() async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.get('/api/v1/drivers/support');

      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (data is Map<String, dynamic>) {
          return SupportInfo.fromJson(data);
        }
        throw ApiMessageException('Unexpected support payload');
      }
      throw ApiMessageException(
        'Failed to load support info: ${response.statusCode}',
      );
    } on DioException catch (e) {
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> registerFcmToken(String fcmToken) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.post(
        '/api/v1/drivers/fcm-token',
        data: {'fcm_token': fcmToken},
      );
      print("registerFcmToken ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Persist so we don't resend the same token on every launch
        return;
      }

      // Try to surface a backend-provided message, fall back to generic
      String errorMessage = 'Failed to register FCM token';
      try {
        final data = response.data;
        if (data is Map<String, dynamic> && data['message'] != null) {
          errorMessage = data['message'].toString();
        } else {
          errorMessage =
              'Failed to register FCM token (Status: ${response.statusCode})';
        }
      } catch (_) {
        errorMessage =
            'Failed to register FCM token (Status: ${response.statusCode})';
      }
      throw ApiMessageException(errorMessage);
    } on DioException catch (e) {
      // 401 — token expired; force a re-login flow elsewhere
      if (e.response?.statusCode == 401) {
        throw ApiMessageException('Session expired. Please log in again.');
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // LOGOUT — POST /api/v1/auth/logout
  // ═══════════════════════════════════════════════════════════════════
  Future<void> logout() async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      // Best-effort — even if the API fails, we still clear local state
      await _apiClient.post('/api/v1/auth/logout');
    } catch (_) {
      // Ignore network/server errors on logout
    } finally {
      await _prefs.clearAuthData();
      _apiClient.clearAuthToken();
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // DELETE ACCOUNT — DELETE /api/v1/drivers/account
  // ═══════════════════════════════════════════════════════════════════
  Future<void> deleteAccount() async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.delete('/api/v1/drivers/account');

      if (response.statusCode != 200 && response.statusCode != 204) {
        String errorMessage = 'Failed to delete account';
        try {
          final data = response.data;
          if (data is Map<String, dynamic> && data.containsKey('message')) {
            errorMessage = data['message'].toString();
          }
        } catch (_) {
          errorMessage =
              'Failed to delete account (Status: ${response.statusCode})';
        }
        throw ApiMessageException(errorMessage);
      }

      // Clear all local state after successful deletion
      await _prefs.clearAuthData();
      _apiClient.clearAuthToken();
    } on DioException catch (e) {
      // 400 — active trip in progress (backend message has details)
      if (e.response?.statusCode == 400) {
        final data = e.response?.data;
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Cannot delete your account while you have an active trip';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  bool isLoggedIn() {
    return _prefs.isLoggedIn();
  }
}
