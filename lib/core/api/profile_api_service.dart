// lib/core/api/profile_api_service.dart
import 'dart:developer';

import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/driver/earnings_models.dart';
import 'package:customerapp/models/driver/profile_models.dart';
import 'package:dio/dio.dart';

class ProfileApiService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  // Get driver profile
  Future<DriverProfile> getProfile() async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.get('/api/v1/drivers/profile');

      if (response.statusCode == 200) {
        return DriverProfile.fromJson(response.data['data']);
      } else {
        throw ApiMessageException(
          'Failed to load profile: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print("getProfile ${e}");
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Update driver profile
  Future<DriverProfile> updateProfile(UpdateProfileRequest request) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.patch(
        '/api/v1/drivers/profile',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return DriverProfile.fromJson(response.data['data']);
      } else if (response.statusCode == 400) {
        // Validation failed
        final data = response.data;
        if (data is Map && data.containsKey('message')) {
          final messages = data['message'];
          if (messages is List) {
            throw ApiMessageException(messages.join('\n'));
          }
          throw ApiMessageException(messages.toString());
        }
        throw ApiMessageException('Validation failed');
      } else if (response.statusCode == 409) {
        // Email already in use
        final data = response.data;
        final message = data['message'] ?? 'This email is already in use';
        throw ApiMessageException(message);
      } else {
        throw ApiMessageException(
          'Failed to update profile: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      // Handle Dio errors
      if (e.response?.statusCode == 400) {
        final data = e.response?.data;
        if (data is Map) {
          if (data.containsKey('message')) {
            final messages = data['message'];
            if (messages is List) {
              throw ApiMessageException(messages.join('\n'));
            }
            throw ApiMessageException(messages.toString());
          }
        }
        throw ApiMessageException(
          'Validation failed. Please check your input.',
        );
      } else if (e.response?.statusCode == 409) {
        final data = e.response?.data;
        final message = data['message'] ?? 'This email is already in use';
        throw ApiMessageException(message);
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Get driver earnings
  Future<EarningsResponse> getEarnings({
    EarningsPeriod period = EarningsPeriod.week,
  }) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.get(
        '/api/v1/drivers/earnings',
        queryParams: {'period': period.value},
      );
      log("EARNING API RESPONSE ${response.data}");
      if (response.statusCode == 200) {
        return EarningsResponse.fromJson(response.data['data']);
      } else {
        throw ApiMessageException(
          'Failed to load earnings: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      // Handle 403 - employee drivers don't have earnings
      if (e.response?.statusCode == 403) {
        throw ApiMessageException(
          'Earnings are only available for marketplace drivers',
        );
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Update only email
  Future<DriverProfile> updateEmail(String email) async {
    return updateProfile(UpdateProfileRequest(email: email));
  }

  // Update only name
  Future<DriverProfile> updateName(String fullName) async {
    return updateProfile(UpdateProfileRequest(fullName: fullName));
  }

  // Update only language

  Future<void> updateLanguage(String language) async {
    if (language != 'en' && language != 'ar') {
      throw ApiMessageException('Language must be "en" or "ar"');
    }

    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.patch(
        '/api/v1/drivers/profile/language',
        data: {'preferred_language': language},
      );

      if (response.statusCode != 200) {
        String errorMessage = 'Failed to update language';
        try {
          final data = response.data;
          if (data is Map && data.containsKey('message')) {
            final messages = data['message'];
            if (messages is List) {
              errorMessage = messages.join('\n');
            } else {
              errorMessage = messages.toString();
            }
          }
        } catch (_) {
          errorMessage =
              'Failed to update language (Status: ${response.statusCode})';
        }
        throw ApiMessageException(errorMessage);
      }
    } on DioException catch (e) {
      // Prefer server-provided message if present
      final data = e.response?.data;
      if (data is Map && data.containsKey('message')) {
        final messages = data['message'];
        if (messages is List) {
          throw ApiMessageException(messages.join('\n'));
        }
        throw ApiMessageException(messages.toString());
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }
}
