// lib/providers/auth_provider.dart
import 'dart:developer';
import 'dart:io';

import 'package:customerapp/core/api/api_service.dart';
import 'package:customerapp/core/api/auth_service.dart';
import 'package:customerapp/models/auth/signup_models.dart';
import 'package:flutter/material.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/auth/auth_models.dart';

enum AuthStatus {
  unauthenticated,
  authenticating,
  authenticated,
  signupRequired,
  pendingReview,
  rejected,
  approved,
  error,
}

class AuthProvider extends ChangeNotifier {
  final DriverApiService _apiService = DriverApiService();
  final ApiService _authService = ApiService();

  final PrefsManager _prefs = PrefsManager();

  AuthStatus _status = AuthStatus.unauthenticated;
  String? _errorMessage;
  String? _phoneNumber;
  DriverVerifyOtpResponse? _verifyResponse;
  SignupStatusResponse? _signupStatus;

  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get phoneNumber => _phoneNumber;
  DriverVerifyOtpResponse? get verifyResponse => _verifyResponse;
  SignupStatusResponse? get signupStatus => _signupStatus;
  bool get isLoading => _status == AuthStatus.authenticating;

  // Helper method to get signup phone
  String getSignupPhone() {
    return _prefs.getString(PrefsManager.signupPhone);
  }

  // Check if user has valid session
  bool hasValidSession() {
    final token = _prefs.getAccessToken();
    return token.isNotEmpty;
  }

  // Check if user has seen onboarding
  Future<bool> hasSeenOnboarding() async {
    return _prefs.getBool('has_seen_onboarding', defaultValue: false);
  }

  // Mark onboarding as seen
  Future<void> markOnboardingSeen() async {
    await _prefs.saveBool('has_seen_onboarding', true);
  }

  // Check auth status (called from splash)
  Future<void> checkAuthStatus() async {
    try {
      // First check if there's a valid session token
      final token = _prefs.getAccessToken();

      if (token.isNotEmpty) {
        // Check if token is valid by making a test request
        // For now, assume valid if exists
        _status = AuthStatus.authenticated;
        notifyListeners();
        return;
      }

      // Check if there's a signup token (pending signup)
      final signupToken = _prefs.getString(PrefsManager.signupToken);
      final signupRequestId = _prefs.getString(PrefsManager.signupRequestId);

      if (signupToken.isNotEmpty) {
        // Check signup status
        try {
          final status = await _apiService.getSignupStatus();
          _signupStatus = status;

          if (status.isApproved) {
            // Approved but no session yet - user needs to login
            _status = AuthStatus.approved;
          } else if (status.isRejected) {
            _status = AuthStatus.rejected;
          } else {
            _status = AuthStatus.pendingReview;
          }
          notifyListeners();
          return;
        } catch (e) {
          // If status check fails, might be expired token
          // Clear signup token and proceed
          await _prefs.removeKey(PrefsManager.signupToken);
          await _prefs.removeKey(PrefsManager.signupPhone);
        }
      }

      // Check if there's a signup phone (OTP verified but not submitted)
      final signupPhone = _prefs.getString(PrefsManager.signupPhone);
      if (signupPhone.isNotEmpty) {
        _status = AuthStatus.signupRequired;
        _phoneNumber = signupPhone;
        notifyListeners();
        return;
      }

      // If none of the above, user is unauthenticated
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Send OTP
  Future<bool> sendOtp(String mobile) async {
    try {
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      _phoneNumber = mobile;
      notifyListeners();

      await _apiService.sendOtp(mobile);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Verify OTP
  Future<bool> verifyOtp({
    required String mobile,
    required String otpCode,
    required String purpose,
    String? fcmToken,
  }) async {
    try {
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      notifyListeners();

      final response = await _apiService.verifyOtp(
        mobile: mobile,
        otpCode: otpCode,
        purpose: purpose,
        fcmToken: fcmToken,
      );

      _verifyResponse = response;

      if (response.isRegistered) {
        // Registered driver - go to dashboard
        _status = AuthStatus.authenticated;
        await _prefs.saveString('user_role', 'driver');
        notifyListeners();
        return true;
      } else if (response?.registrationStatus == "rejected" ||
          response?.registrationStatus == "pending") {
        _status = AuthStatus.pendingReview;

        // Save signup info
        await _prefs.saveString(PrefsManager.signupPhone, mobile);
        _phoneNumber = mobile;
        notifyListeners();
        return true;
      } else {
        // New driver - need to complete signup
        _status = AuthStatus.signupRequired;
        // Save signup info
        await _prefs.saveString(PrefsManager.signupPhone, mobile);
        _phoneNumber = mobile;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Submit signup application
  Future<bool> submitSignup({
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
      _status = AuthStatus.authenticating;
      _errorMessage = null;
      notifyListeners();

      final response = await _apiService.submitSignup(
        request: request,
        profilePhoto: profilePhoto,
        nationalIdDoc: nationalIdDoc,
        licenseDoc: licenseDoc,
        vehicleFrontPhoto: vehicleFrontPhoto,
        vehicleRearPhoto: vehicleRearPhoto,
        vehicleIstamaraCard: vehicleIstamaraCard,
        vehicleInsuranceDoc: vehicleInsuranceDoc,
      );

      log("submitSignup ${response.status} ${response.message}");

      // Save signup request ID
      await _prefs.saveString(
        PrefsManager.signupRequestId,
        response.signupRequestId,
      );

      // Clear signup phone but keep signup token for status checking
      await _prefs.removeKey(PrefsManager.signupPhone);

      _status = AuthStatus.pendingReview;
      notifyListeners();
      return true;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Check signup status
  Future<bool> checkSignupStatus() async {
    try {
      _status = AuthStatus.authenticating;
      notifyListeners();

      final status = await _apiService.getSignupStatus();
      _signupStatus = status;

      // Save signup request ID if not saved
      if (status.signupRequestId.isNotEmpty) {
        await _prefs.saveString(
          PrefsManager.signupRequestId,
          status.signupRequestId,
        );
      }

      if (status.isApproved) {
        // Approved! Should have full session
        _status = AuthStatus.approved;
        // Clear signup token and set session
        await _prefs.removeKey(PrefsManager.signupToken);
        // Save driver info
        if (status.driverCode != null) {
          await _prefs.saveString(PrefsManager.driverCode, status.driverCode!);
        }
        notifyListeners();
        return true;
      } else if (status.isRejected) {
        _status = AuthStatus.rejected;
        notifyListeners();
        return false;
      } else {
        // pending
        _status = AuthStatus.pendingReview;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Resend OTP
  Future<bool> resendOtp(String mobile) async {
    return sendOtp(mobile);
  }

  // ═══════════════════════════════════════════════════════════════════
  // LOGOUT
  // ═══════════════════════════════════════════════════════════════════
  Future<void> logout() async {
    try {
      await _authService.logout();
    } finally {
      _status = AuthStatus.unauthenticated;
      _verifyResponse = null;
      _signupStatus = null;
      _errorMessage = null;
      await _prefs.clearAuthData();
      await _prefs.removeKey(PrefsManager.signupToken);
      await _prefs.removeKey(PrefsManager.signupPhone);
      await _prefs.removeKey(PrefsManager.signupRequestId);
      await _prefs.removeKey(PrefsManager.driverCode);
      await _prefs.removeKey(PrefsManager.userRole);
      _status = AuthStatus.unauthenticated;
      _verifyResponse = null;
      _signupStatus = null;
      _errorMessage = null;
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // DELETE ACCOUNT
  // ═══════════════════════════════════════════════════════════════════
  Future<void> deleteAccount() async {
    await _authService.deleteAccount();
    _status = AuthStatus.unauthenticated;
    _verifyResponse = null;
    _signupStatus = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
