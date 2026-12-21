// lib/providers/profile_provider.dart
import 'package:flutter/material.dart';
import 'package:customerapp/core/api/profile_api_service.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/driver/profile_models.dart';

enum ProfileStatus { loading, loaded, updating, error }

class ProfileProvider extends ChangeNotifier {
  final ProfileApiService _apiService = ProfileApiService();
  final PrefsManager _prefs = PrefsManager();

  ProfileStatus _status = ProfileStatus.loading;
  String? _errorMessage;
  DriverProfile? _profile;
  bool _isUpdating = false;

  ProfileStatus get status => _status;
  String? get errorMessage => _errorMessage;
  DriverProfile? get profile => _profile;
  bool get isLoading => _status == ProfileStatus.loading;
  bool get isUpdating => _isUpdating;
  bool get hasData => _profile != null;

  // Derived getters for UI
  String get fullName => _profile?.fullName ?? '';
  String get driverCode => _profile?.driverCode ?? 'WLD-000';
  String get email => _profile?.email ?? '';
  String get mobile => _profile?.mobile ?? '';
  String get nationalId => _profile?.nationalIdNumber ?? '';
  String get licenseNumber => _profile?.licenseNumber ?? '';
  String get driverType => _profile?.driverType ?? 'marketplace';
  bool get isMarketplace => _profile?.isMarketplace ?? false;
  bool get isEmployee => _profile?.isEmployee ?? false;
  bool get isOnline => _profile?.isOnline ?? false;
  String get preferredLanguage => _profile?.preferredLanguage ?? 'en';
  CurrentVehicle? get currentVehicle => _profile?.currentVehicle;
  String get profilePhotoUrl => _profile?.profilePhotoUrl ?? '';
  int get totalTrips => _profile?.totalTrips ?? 0;
  double get averageRating => _profile?.averageRating ?? 0.0;
  int get upcomingTrips => _profile?.upcomingTripsCount ?? 0;

  String _cleanError(Object e) =>
      e.toString().replaceFirst(RegExp(r'^\w*Exception:\s*'), '').trim();

  // Load profile
  Future<bool> loadProfile({bool silent = false}) async {
    try {
      if (!silent) {
        _status = ProfileStatus.loading;
      }
      _errorMessage = null;
      notifyListeners();

      final data = await _apiService.getProfile();
      _profile = data;

      // Update prefs with latest data
      await _prefs.saveString(PrefsManager.userNameKey, data.fullName);
      await _prefs.saveString(PrefsManager.userEmailKey, data.email ?? '');
      await _prefs.saveString('driver_code', data.driverCode);
      await _prefs.saveString('driver_type', data.driverType);

      _status = ProfileStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = ProfileStatus.error;
      _errorMessage = _cleanError(e);
      notifyListeners();
      return false;
    }
  }

  // Update profile
  Future<bool> updateProfile({
    String? fullName,
    String? email,
    String? preferredLanguage,
  }) async {
    try {
      _isUpdating = true;
      _errorMessage = null;
      notifyListeners();

      final request = UpdateProfileRequest(
        fullName: fullName,
        email: email,
        preferredLanguage: preferredLanguage,
      );

      final updatedProfile = await _apiService.updateProfile(request);
      _profile = updatedProfile;

      // Prefs writes are best-effort: a prefs failure must NOT mark the
      // server-side update as failed.
      try {
        if (fullName != null) {
          await _prefs.saveString(PrefsManager.userNameKey, fullName);
        }
        if (email != null) {
          await _prefs.saveString(PrefsManager.userEmailKey, email);
        }
        if (preferredLanguage != null) {
          await _prefs.saveString('preferred_language', preferredLanguage);
        }
      } catch (prefsError) {
        debugPrint('ProfileProvider: prefs save failed — $prefsError');
      }

      _isUpdating = false;
      _status = ProfileStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _isUpdating = false;
      _errorMessage = _cleanError(e);
      notifyListeners();
      return false;
    }
  }

  // Update only name
  Future<bool> updateName(String fullName) async {
    return updateProfile(fullName: fullName);
  }

  // Update only email
  Future<bool> updateEmail(String email) async {
    return updateProfile(email: email);
  }

  // Update only language
  Future<bool> updateLanguage(String language) async {
    return updateProfile(preferredLanguage: language);
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Reset provider
  void reset() {
    _status = ProfileStatus.loading;
    _errorMessage = null;
    _profile = null;
    _isUpdating = false;
    notifyListeners();
  }
}
