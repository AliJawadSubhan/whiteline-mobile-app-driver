// lib/utils/routes_api_helper.dart
import 'dart:convert';

import 'package:customerapp/main.dart';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class RoutesApiHelper {
  static const _endpoint =
      'https://routes.googleapis.com/directions/v2:computeRoutes';

  /// Returns decoded route points between two coordinates,
  /// or an empty list if the call fails.
  static Future<List<LatLng>> computeRoutePoints({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final body = jsonEncode({
        "origin": {
          "location": {
            "latLng": {
              "latitude": origin.latitude,
              "longitude": origin.longitude,
            },
          },
        },
        "destination": {
          "location": {
            "latLng": {
              "latitude": destination.latitude,
              "longitude": destination.longitude,
            },
          },
        },
        "travelMode": "DRIVE",
        "routingPreference": "TRAFFIC_AWARE",
      });

      debugPrint('[RoutesApi] → $body');

      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': googleMapsApiKey,
          'X-Goog-FieldMask':
              'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline',
        },
        body: body,
      );

      debugPrint('[RoutesApi] status: ${response.statusCode}');
      debugPrint('[RoutesApi] body  : ${response.body}');

      if (response.statusCode != 200) {
        return const [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final routes = data['routes'] as List?;
      if (routes == null || routes.isEmpty) return const [];

      final encoded = routes.first['polyline']?['encodedPolyline'] as String?;
      if (encoded == null || encoded.isEmpty) return const [];

      return decodePolyline(encoded);
    } catch (e, st) {
      debugPrint('[RoutesApi] exception: $e\n$st');
      return const [];
    }
  }

  /// Standard Google polyline decoder.
  static List<LatLng> decodePolyline(String encoded) {
    final points = <LatLng>[];
    int index = 0;
    final len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return points;
  }
}
