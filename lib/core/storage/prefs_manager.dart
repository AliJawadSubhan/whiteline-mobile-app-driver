import 'package:shared_preferences/shared_preferences.dart';

class PrefsManager {
  PrefsManager._internal();

  static final PrefsManager _instance = PrefsManager._internal();

  factory PrefsManager() => _instance;

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Keys
  static const String isOnboardedKey = 'is_onboarded';
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String isProfileCompletedKey = 'is_new_user';
  static const String userPhoneKey = 'user_phone';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';
  static const String fcmToken = 'fcm_token';

  static const String signupToken = 'signup_token';
  static const String signupPhone = 'signup_phone';
  static const String signupRequestId = 'signup_request_id';
  static const String driverCode = 'driver_code';
  static const String userRole = 'user_role';
  static const String hasSeenOnboarding = 'has_seen_onboarding';

  static const String driverTypeKey = 'driver_type';
  static const String isMarketplaceDriverKey = 'is_marketplace_driver';
  static const String driverCodeKey = 'driver_code';
  static const String profilePhotoUrlKey = 'profile_photo_url';
  static const String nationalIdNumberKey = 'national_id_number';
  static const String licenseNumberKey = 'license_number';
  static const String preferredLanguageKey = 'preferred_language';

  // String
  Future<bool> saveString(String key, String value) {
    return _prefs.setString(key, value);
  }

  String getString(String key, {String defaultValue = ""}) {
    return _prefs.getString(key) ?? defaultValue;
  }

  // Bool
  Future<bool> saveBool(String key, bool value) {
    return _prefs.setBool(key, value);
  }

  bool getBool(String key, {bool defaultValue = false}) {
    return _prefs.getBool(key) ?? defaultValue;
  }

  // Int
  Future<bool> saveInt(String key, int value) {
    return _prefs.setInt(key, value);
  }

  int getInt(String key, {int defaultValue = 0}) {
    return _prefs.getInt(key) ?? defaultValue;
  }

  // Remove
  Future<bool> removeKey(String key) {
    return _prefs.remove(key);
  }

  // Clear all
  Future<bool> clear() {
    return _prefs.clear();
  }

  Future<void> saveAuthData({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required String username,
    required String email,
    required int isProfileCompleted,
    required String phone,
  }) async {
    await saveString(accessTokenKey, accessToken);
    await saveString(refreshTokenKey, refreshToken);
    await saveString(userIdKey, userId);
    await saveString(userNameKey, username);
    await saveString(userEmailKey, email);
    await saveInt(isProfileCompletedKey, isProfileCompleted);
    await saveString(userPhoneKey, phone);
  }

  bool isLoggedIn() {
    final token = getString(accessTokenKey);
    return token.isNotEmpty;
  }

  Future<void> clearAuthData() async {
    await removeKey(accessTokenKey);
    await removeKey(refreshTokenKey);
    await removeKey(userIdKey);
    await removeKey(isProfileCompletedKey);
    await removeKey(userPhoneKey);
    await removeKey(userNameKey);
    await removeKey(userEmailKey);
  }

  String getAccessToken() => getString(accessTokenKey);
  String getRefreshToken() => getString(refreshTokenKey);
  String getUserId() => getString(userIdKey);
  bool isProfileCompleted() => getInt(isProfileCompletedKey) == 1;
  String getUserPhone() => getString(userPhoneKey);
  String getUserName() => getString(userNameKey);
  String getUserEmail() => getString(userEmailKey);

  String getSignupToken() => getString(signupToken);
  String getSignupPhone() => getString(signupPhone);
  String getSignupRequestId() => getString(signupRequestId);
  String getDriverCode() => getString(driverCode);
  String getUserRole() => getString(userRole);

  String getDriverType() => getString(driverTypeKey);
  bool getIsMarketplaceDriver() =>
      getBool(isMarketplaceDriverKey, defaultValue: true);
  bool getIsEmployeeDriver() => !getIsMarketplaceDriver();
  String getProfilePhotoUrl() => getString(profilePhotoUrlKey);
  String getNationalIdNumber() => getString(nationalIdNumberKey);
  String getLicenseNumber() => getString(licenseNumberKey);

  Future<void> setLanguageCode(String code) async =>
      await _prefs.setString(preferredLanguageKey, code);

  String? getLanguageCode() => _prefs.getString(preferredLanguageKey);
}
