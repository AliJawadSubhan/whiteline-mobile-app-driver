// lib/core/api/b2b_api_service.dart
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:customerapp/models/ride/trip_status.dart';
import 'package:dio/dio.dart';

class B2BApiService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  void _attachToken() {
    final token = _prefs.getAccessToken();
    if (token.isNotEmpty) _apiClient.setAuthToken(token);
  }

  /// GET /api/v1/drivers/trips/{id}
  /// Returns the full trip detail, including `is_ongoing`.
  Future<TripDetail> getTripDetail(String id) async {
    try {
      _attachToken();
      final response = await _apiClient.get('/api/v1/drivers/trips/$id');

      if (response.statusCode == 200) {
        return TripDetail.fromJson(response.data['data']);
      }
      if (response.statusCode == 404) {
        throw ApiMessageException('Trip not found, or not assigned to you');
      }
      throw ApiMessageException('Failed to load trip: ${response.statusCode}');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw ApiMessageException('Trip not found, or not assigned to you');
      }
      throw ApiMessageException(e.getErrorMessage());
    }
  }

  /// PUT /api/v1/drivers/trips/{id}/b2b-ride/start
  Future<B2BRideStatusResponse> startB2BRide(String id) async {
    try {
      _attachToken();
      final response = await _apiClient.put(
        '/api/v1/drivers/trips/$id/b2b-ride/start',
      );

      if (response.statusCode == 200) {
        return B2BRideStatusResponse.fromJson(response.data);
      }
      if (response.statusCode == 422) {
        final msg = response.data is Map && response.data['message'] != null
            ? response.data['message'].toString()
            : 'Cannot start this ride';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(
        'Failed to start B2B ride: ${response.statusCode}',
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Cannot start this ride';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(e.getErrorMessage());
    }
  }

  /// PUT /api/v1/drivers/trips/{id}/b2b-ride/stop
  Future<B2BRideStatusResponse> stopB2BRide(String id) async {
    try {
      _attachToken();
      final response = await _apiClient.put(
        '/api/v1/drivers/trips/$id/b2b-ride/stop',
      );

      if (response.statusCode == 200) {
        return B2BRideStatusResponse.fromJson(response.data);
      }
      if (response.statusCode == 422) {
        final msg = response.data is Map && response.data['message'] != null
            ? response.data['message'].toString()
            : 'Cannot stop this ride';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(
        'Failed to stop B2B ride: ${response.statusCode}',
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Cannot stop this ride';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(e.getErrorMessage());
    }
  }
}
