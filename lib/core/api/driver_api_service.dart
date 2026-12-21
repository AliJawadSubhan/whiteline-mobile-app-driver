// lib/core/api/drivers_api_service.dart
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:dio/dio.dart';

class DriversApiService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  /// POST /api/v1/drivers/location
  Future<void> updateLocation({
    required double lat,
    required double lng,
  }) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.post(
        '/api/v1/drivers/location',
        data: {'lat': lat, 'lng': lng},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiMessageException(
          'Failed to update location: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }
}
