// lib/core/location/location_service.dart
import 'package:customerapp/core/api/driver_api_service.dart';
import 'package:geolocator/geolocator.dart';

/// High-level outcome of a location request.
enum LocationResult {
  success, // got a fix and (optionally) posted it
  serviceDisabled, // GPS is turned off on the device
  permissionDenied, // user denied this time (can ask again)
  permissionDeniedForever, // user chose "don't ask again"
  error, // anything else (timeout, platform error, …)
}

class LocationService {
  final DriversApiService _driversApi = DriversApiService();

  // ─────────────────────────────────────────────────────────────
  // PUBLIC API
  // ─────────────────────────────────────────────────────────────

  /// Ensures GPS is on and permission is granted.
  /// Returns a [LocationResult] describing the current state.
  /// Does NOT fetch a position.
  Future<LocationResult> ensureReady() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationResult.serviceDisabled;
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return LocationResult.permissionDenied;
    }
    if (permission == LocationPermission.deniedForever) {
      return LocationResult.permissionDeniedForever;
    }

    return LocationResult.success;
  }

  /// Fetches current position and POSTs it to the backend.
  /// Never throws — returns a [LocationResult] so callers can react.
  Future<LocationResult> pushCurrentLocation() async {
    final ready = await ensureReady();
    if (ready != LocationResult.success) return ready;

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      await _driversApi.updateLocation(lat: pos.latitude, lng: pos.longitude);
      return LocationResult.success;
    } catch (_) {
      return LocationResult.error;
    }
  }

  /// Opens the system settings so the user can grant permission or turn on GPS.
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  /// Convenience: opens the right settings page based on the result.
  Future<void> openSettingsFor(LocationResult result) async {
    switch (result) {
      case LocationResult.serviceDisabled:
        await openLocationSettings();
        break;
      case LocationResult.permissionDeniedForever:
        await openAppSettings();
        break;
      default:
        break;
    }
  }
}
