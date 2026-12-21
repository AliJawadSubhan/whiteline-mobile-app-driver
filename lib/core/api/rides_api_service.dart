// lib/core/api/rides_api_service.dart
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/models/ride/ride_models.dart';
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:customerapp/models/ride/trip_status.dart';
import 'package:dio/dio.dart';

class RidesApiService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  // Get rides with filters
  Future<RidesResponse> getRides({
    BookingType? bookingType,
    RidesTab? tab,
    String? status,
    int limit = 10,
    int page = 1,
  }) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final queryParams = <String, dynamic>{'limit': limit, 'page': page};

      if (bookingType != null) {
        queryParams['booking_type'] = bookingType.value;
      }
      if (tab != null) {
        queryParams['tab'] = tab.value;
      }
      if (status != null) {
        queryParams['status'] = status;
      }

      final response = await _apiClient.get(
        '/api/v1/drivers/trips',
        queryParams: queryParams,
      );

      if (response.statusCode == 200) {
        return RidesResponse.fromJson(response.data['data']);
      } else {
        throw ApiMessageException(
          'Failed to load rides: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Get B2C rides for a specific tab
  Future<RidesResponse> getB2CRides({
    required RidesTab tab,
    int limit = 10,
    int page = 1,
  }) async {
    return getRides(
      bookingType: BookingType.b2c,
      tab: tab,
      limit: limit,
      page: page,
    );
  }

  // Get B2B rides
  Future<RidesResponse> getB2BRides({
    RidesTab? tab,
    int limit = 10,
    int page = 1,
  }) async {
    return getRides(
      bookingType: BookingType.b2b,
      tab: tab,
      limit: limit,
      page: page,
    );
  }

  // Get trip detail by ID
  Future<TripDetail> getTripDetail(String id) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.get('/api/v1/drivers/trips/$id');

      if (response.statusCode == 200) {
        return TripDetail.fromJson(response.data['data']);
      } else if (response.statusCode == 404) {
        throw ApiMessageException('Trip not found, or not assigned to you');
      } else {
        throw ApiMessageException(
          'Failed to load trip: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw ApiMessageException('Trip not found, or not assigned to you');
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Accept a trip
  Future<AcceptTripResponse> acceptTrip(String id) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.put('/api/v1/drivers/trips/$id/accept');

      if (response.statusCode == 200) {
        return AcceptTripResponse.fromJson(response.data);
      } else if (response.statusCode == 422) {
        final data = response.data;
        final message = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Ride is not in "assigned" status';
        throw ApiMessageException(message);
      } else {
        throw ApiMessageException(
          'Failed to accept ride: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        final message = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Ride is no longer available to accept';
        throw ApiMessageException(message);
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Reject a trip
  Future<RejectTripResponse> rejectTrip(String id, {String? reason}) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) {
        _apiClient.setAuthToken(token);
      }

      final response = await _apiClient.put(
        '/api/v1/drivers/trips/$id/reject',
        data: RejectTripRequest(reason: reason).toJson(),
      );
      print("rejectTrip response ${response.data}");
      if (response.statusCode == 200) {
        return RejectTripResponse.fromJson(response.data);
      } else if (response.statusCode == 404) {
        throw ApiMessageException(
          'Trip not found — already rejected, or reassigned',
        );
      } else if (response.statusCode == 422) {
        final data = response.data;
        final message = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Only a newly assigned ride can be rejected';
        throw ApiMessageException(message);
      } else {
        throw ApiMessageException(
          'Failed to reject ride: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 404) {
        throw ApiMessageException(
          'Trip not found — already rejected, or reassigned',
        );
      }
      if (code == 422) {
        final data = e.response?.data;
        final message = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Only a newly assigned ride can be rejected';
        throw ApiMessageException(message);
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Mark arrived at pickup (Slide to Arrive)
  Future<TripStatusResponse> markArrived(String id) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) _apiClient.setAuthToken(token);

      final response = await _apiClient.put(
        '/api/v1/drivers/trips/$id/arrived',
      );

      if (response.statusCode == 200) {
        return TripStatusResponse.fromJson(response.data);
      } else if (response.statusCode == 422) {
        final msg = response.data is Map && response.data['message'] != null
            ? response.data['message'].toString()
            : 'Trip is not in "en_route" status';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(
        'Failed to mark arrived: ${response.statusCode}',
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Trip is not in "en_route" status';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Start trip (Slide to Start Trip)
  Future<TripStatusResponse> startTrip(String id) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) _apiClient.setAuthToken(token);

      final response = await _apiClient.put('/api/v1/drivers/trips/$id/start');

      if (response.statusCode == 200) {
        return TripStatusResponse.fromJson(response.data);
      } else if (response.statusCode == 422) {
        final msg = response.data is Map && response.data['message'] != null
            ? response.data['message'].toString()
            : 'Trip is not in "arrived" status';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException('Failed to start trip: ${response.statusCode}');
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Trip is not in "arrived" status';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Complete trip (Slide to Complete Trip)
  Future<TripCompletionResponse> completeTrip(String id) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) _apiClient.setAuthToken(token);

      final response = await _apiClient.put(
        '/api/v1/drivers/trips/$id/complete',
      );

      if (response.statusCode == 200) {
        return TripCompletionResponse.fromJson(response.data['data']);
      } else if (response.statusCode == 422) {
        final msg = response.data is Map && response.data['message'] != null
            ? response.data['message'].toString()
            : 'Trip is not in started status to complete';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(
        'Failed to complete trip: ${response.statusCode}',
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Trip is not in started status to complete';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }

  // Mark "On the way" (Slide to On The Way)
  Future<TripStatusResponse> markOnTheWay(String id) async {
    try {
      final token = _prefs.getAccessToken();
      if (token.isNotEmpty) _apiClient.setAuthToken(token);

      final response = await _apiClient.put(
        '/api/v1/drivers/trips/$id/on-the-way',
      );

      if (response.statusCode == 200) {
        return TripStatusResponse.fromJson(response.data);
      } else if (response.statusCode == 422) {
        final msg = response.data is Map && response.data['message'] != null
            ? response.data['message'].toString()
            : 'Trip is not in "accepted" status';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(
        'Failed to mark on the way: ${response.statusCode}',
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        final msg = (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Trip is not in "accepted" status';
        throw ApiMessageException(msg);
      }
      throw ApiMessageException(e.getErrorMessage());
    } catch (e) {
      rethrow;
    }
  }
}
