// lib/utils/map_launcher.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens Google Maps with driving directions.
///
/// Accepts either coordinates or free-text addresses. Coordinates are
/// preferred when both are provided, since they skip Google's geocoding
/// step and land on the exact point.
///
/// Returns `true` if the map was launched successfully.
class MapLauncher {
  MapLauncher._();

  /// Opens directions between two locations.
  ///
  /// At least one of [pickupLat]/[pickupLng] or [pickupAddress] must be
  /// provided for each endpoint. Same for dropoff.
  static Future<bool> openDirections({
    // Pickup
    double? pickupLat,
    double? pickupLng,
    String? pickupAddress,

    // Dropoff
    double? dropoffLat,
    double? dropoffLng,
    String? dropoffAddress,

    /// Optional context for showing a SnackBar on failure.
    /// If null, failures are silent (only returns false).
    BuildContext? context,

    /// Travel mode sent to Google Maps. Defaults to driving.
    /// Valid values: 'driving', 'walking', 'bicycling', 'transit'.
    String travelMode = 'driving',
  }) async {
    final origin = _resolveEndpoint(
      lat: pickupLat,
      lng: pickupLng,
      address: pickupAddress,
    );
    final destination = _resolveEndpoint(
      lat: dropoffLat,
      lng: dropoffLng,
      address: dropoffAddress,
    );

    if (origin == null || destination == null) {
      _showError(context, 'Missing pickup or dropoff location');
      return false;
    }

    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=$origin'
      '&destination=$destination'
      '&travelmode=$travelMode',
    );

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
      _showError(context, 'Google Maps is not available on this device');
      return false;
    } catch (e) {
      debugPrint('[MapLauncher] launch failed: $e');
      _showError(context, 'Could not open Google Maps');
      return false;
    }
  }

  // ── Internals ─────────────────────────────────────────────────────

  /// Prefers coordinates over address. Returns a URL-safe string, or null.
  static String? _resolveEndpoint({double? lat, double? lng, String? address}) {
    if (lat != null && lng != null) {
      return '$lat,$lng';
    }
    final trimmed = address?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return Uri.encodeComponent(trimmed);
    }
    return null;
  }

  static void _showError(BuildContext? context, String message) {
    if (context == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
