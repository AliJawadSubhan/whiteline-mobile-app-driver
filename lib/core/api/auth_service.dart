// lib/core/api/driver_api_service.dart
import 'dart:developer';
import 'dart:io';
import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:customerapp/models/auth/signup_models.dart';
import 'package:dio/dio.dart';
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/auth/auth_models.dart';

class DriverApiService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  void initializeAuthToken() {
    final token = _prefs.getAccessToken();
    if (token.isNotEmpty) {
      _apiClient.setAuthToken(token);
    }
  }

  // Send OTP for driver auth
  Future<SendOtpResponse> sendOtp(String mobile) async {
    try {
      final request = SendOtpRequest(mobile: mobile);
      final response = await _apiClient.post(
        '/api/v1/auth/driver/send-otp',
        data: request.toJson(),
      );
      print("sendOtp response ${response.data}");
      return SendOtpResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // Verify OTP for driver
  // lib/core/api/driver_api_service.dart
  Future<DriverVerifyOtpResponse> verifyOtp({
    required String mobile,
    required String otpCode,
    required String purpose,
    String? fcmToken,
  }) async {
    try {
      final request = VerifyOtpRequest(
        mobile: mobile,
        otpCode: otpCode,
        purpose: purpose,
        fcmToken: fcmToken ?? _prefs.getString(PrefsManager.fcmToken),
      );

      final response = await _apiClient.post(
        '/api/v1/auth/otp/verify',
        data: request.toJson(),
      );
      log("verifyOtp response ${response.data}");

      final result = DriverVerifyOtpResponse.fromJson(response.data);

      // ─── Registered driver (has full session) ───────────────────────
      if (result.isRegistered && result.refreshToken != null) {
        await _prefs.saveAuthData(
          accessToken: result.accessToken,
          refreshToken: result.refreshToken!,
          userId: result.driver?.id ?? result.userId ?? '',
          username: result.driver?.fullName ?? '',
          email: result.driver?.email ?? '',
          isProfileCompleted: 1,
          phone: mobile,
        );

        // Save driver-specific data
        await _prefs.saveString('user_role', 'driver');
        await _prefs.saveString('driver_code', result.driver?.driverCode ?? '');
        await _prefs.saveString(
          'driver_type',
          result.driverType ?? result.driver?.driverType ?? 'marketplace',
        );
        await _prefs.saveString(
          'profile_photo_url',
          result.driver?.profilePhotoUrl ?? '',
        );
        await _prefs.saveString(
          'national_id_number',
          result.driver?.nationalIdNumber ?? '',
        );
        await _prefs.saveString(
          'license_number',
          result.driver?.licenseNumber ?? '',
        );
        await _prefs.saveString(
          'preferred_language',
          result.driver?.preferredLanguage ?? 'en',
        );

        // ⭐ Save marketplace boolean for quick access
        final isMarketplace =
            result.driverType == 'marketplace' ||
            result.driver?.driverType == 'marketplace';
        await _prefs.saveBool(
          PrefsManager.isMarketplaceDriverKey,
          isMarketplace,
        );
      }
      // ─── New driver (signup required) ───────────────────────────────
      else if (!result.isRegistered) {
        await _prefs.saveString('signup_token', result.accessToken);
        await _prefs.saveString('signup_phone', mobile);
        // Default to marketplace for new signups (both types use same signup flow)
        await _prefs.saveBool(PrefsManager.isMarketplaceDriverKey, true);
      }

      // Update API client with token
      _apiClient.setAuthToken(result.accessToken);

      return result;
    } catch (e) {
      rethrow;
    }
  }

  // Submit driver signup application
  Future<SignupResponse> submitSignup({
    required SignupRequest request,
    File? profilePhoto,
    File? nationalIdDoc,
    File? licenseDoc,
    File? vehicleFrontPhoto,
    File? vehicleRearPhoto,
    File? vehicleIstamaraCard,
    File? vehicleInsuranceDoc,
  }) async {
    try {
      // Get signup token
      final signupToken = _prefs.getString('signup_token');
      if (signupToken.isEmpty) {
        throw ApiMessageException(
          'Signup token not found. Please verify OTP again.',
        );
      }

      // Create form data
      final formData = FormData.fromMap({
        ...request.toMap(),
        if (profilePhoto != null)
          'profile_photo': await MultipartFile.fromFile(profilePhoto.path),
        if (nationalIdDoc != null)
          'national_id_doc': await MultipartFile.fromFile(nationalIdDoc.path),
        if (licenseDoc != null)
          'license_doc': await MultipartFile.fromFile(licenseDoc.path),
        if (vehicleFrontPhoto != null)
          'vehicle_front_photo': await MultipartFile.fromFile(
            vehicleFrontPhoto.path,
          ),
        if (vehicleRearPhoto != null)
          'vehicle_rear_photo': await MultipartFile.fromFile(
            vehicleRearPhoto.path,
          ),
        if (vehicleIstamaraCard != null)
          'vehicle_istamara_card': await MultipartFile.fromFile(
            vehicleIstamaraCard.path,
          ),
        if (vehicleInsuranceDoc != null)
          'vehicle_insurance_doc': await MultipartFile.fromFile(
            vehicleInsuranceDoc.path,
          ),
      });

      // Use a separate Dio instance for form data
      final dio = Dio(
        BaseOptions(
          baseUrl: 'https://api.whitelineglobal.com',
          headers: {
            'Content-Type': 'multipart/form-data',
            'Accept': 'application/json',
            'Authorization': 'Bearer $signupToken',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      // Log the request for debugging
      log('📤 Signup Request:', name: 'API');
      formData.fields.forEach((field) {
        log('  ${field.key}: ${field.value}', name: 'API');
      });
      formData.files.forEach((file) {
        log(
          '  ${file.key}: ${file.value.filename ?? file.value.length}',
          name: 'API',
        );
      });

      final response = await dio.post('/api/v1/drivers/signup', data: formData);

      log('📥 Signup Response Status: ${response.statusCode}', name: 'API');
      log('📥 Signup Response Data: ${response.data}', name: 'API');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return SignupResponse.fromJson(response.data);
      } else if (response.statusCode == 400) {
        // Validation failed - extract error messages
        throw ApiMessageException(_extractErrorMessage(response.data));
      } else if (response.statusCode == 401) {
        // Signup token expired
        throw ApiMessageException(
          'Your signup session has expired. Please verify your OTP again.',
        );
      } else if (response.statusCode == 409) {
        // Conflict - driver already exists
        throw ApiMessageException(_extractErrorMessage(response.data));
      } else {
        throw ApiMessageException(
          _extractErrorMessage(response.data) ??
              'Failed to submit application (${response.statusCode})',
        );
      }
    } on DioException catch (e) {
      log('❌ Signup DioException: ${e.message}', name: 'API');
      log('❌ Response: ${e.response?.data}', name: 'API');

      if (e.response != null) {
        throw ApiMessageException(_extractErrorMessage(e.response!.data));
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      log('❌ Signup Error: $e', name: 'API');
      rethrow;
    }
  } // Helper to extract error messages from various response formats

  String _extractErrorMessage(dynamic data) {
    if (data == null) return 'Something went wrong. Please try again.';

    if (data is Map) {
      // Case 1: { "message": "string" }
      if (data['message'] != null) {
        final message = data['message'];

        // Case 1a: message is a String
        if (message is String) {
          return message;
        }

        // Case 1b: message is a List (NestJS validation errors)
        if (message is List) {
          return message.map((e) => e.toString()).join('\n');
        }

        // Case 1c: message is a Map
        if (message is Map) {
          return message.values
              .map((v) => v is List ? v.join(', ') : v.toString())
              .join('\n');
        }
      }

      // Case 2: { "error": "string" }
      if (data['error'] != null) {
        return data['error'].toString();
      }

      // Case 3: Validation errors like { "field": "error message" }
      final errors = <String>[];
      data.forEach((key, value) {
        if (key == 'success' || key == 'statusCode' || key == 'timestamp') {
          return;
        }
        if (value is List) {
          errors.add('$key: ${value.join(', ')}');
        } else if (value is String) {
          errors.add('$key: $value');
        }
      });
      if (errors.isNotEmpty) {
        return errors.join('\n');
      }
    }

    if (data is String) {
      return data;
    }

    return 'Something went wrong. Please try again.';
  }

  // Get signup status
  Future<SignupStatusResponse> getSignupStatus() async {
    try {
      final signupToken = _prefs.getString('signup_token');
      if (signupToken.isEmpty) {
        throw ApiMessageException(
          'Signup token not found. Please verify OTP again.',
        );
      }

      final dio = Dio(
        BaseOptions(
          baseUrl: 'https://api.whitelineglobal.com',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $signupToken',
          },
        ),
      );

      final response = await dio.get('/api/v1/drivers/signup/status');
      print("application status response ${response.data}");
      if (response.statusCode == 200) {
        return SignupStatusResponse.fromJson(response.data['data']);
      } else {
        throw ApiMessageException(
          'Failed to get status: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get signup status by ID (alternative method)
  Future<SignupStatusResponse> getSignupStatusById(String requestId) async {
    try {
      final signupToken = _prefs.getString('signup_token');
      if (signupToken.isEmpty) {
        throw ApiMessageException(
          'Signup token not found. Please verify OTP again.',
        );
      }

      final dio = Dio(
        BaseOptions(
          baseUrl: 'https://api.whitelineglobal.com',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $signupToken',
          },
        ),
      );

      final response = await dio.get(
        '/api/v1/drivers/signup/$requestId/status',
      );

      if (response.statusCode == 200) {
        return SignupStatusResponse.fromJson(response.data);
      } else {
        throw ApiMessageException(
          'Failed to get status: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  // Upload document for signup (alternative to submitting all at once)
  Future<void> uploadDocument({
    required String signupRequestId,
    required String documentType,
    required File file,
  }) async {
    try {
      final signupToken = _prefs.getString('signup_token');
      if (signupToken.isEmpty) {
        throw ApiMessageException('Signup token not found');
      }

      final formData = FormData.fromMap({
        'document': await MultipartFile.fromFile(file.path),
        'type': documentType,
      });

      final dio = Dio(
        BaseOptions(
          baseUrl: 'https://api.whitelineglobal.com',
          headers: {
            'Content-Type': 'multipart/form-data',
            'Accept': 'application/json',
            'Authorization': 'Bearer $signupToken',
          },
        ),
      );

      await dio.post(
        '/api/v1/drivers/signup/$signupRequestId/documents',
        data: formData,
      );
    } catch (e) {
      rethrow;
    }
  }
}
