// lib/providers/rides_provider.dart
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/services/location_service.dart';
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:customerapp/models/ride/trip_status.dart';
import 'package:flutter/material.dart';
import 'package:customerapp/core/api/rides_api_service.dart';
import 'package:customerapp/models/ride/ride_models.dart';

enum RidesStatus { initial, loading, loaded, loadingMore, error }

class RidesProvider extends ChangeNotifier {
  final RidesApiService _apiService = RidesApiService();
  final LocationService _locationService = LocationService();

  // ─── Location state ──────────────────────────────────────────────
  LocationResult? _lastLocationResult;
  LocationResult? get lastLocationResult => _lastLocationResult;

  // ─── View All Rides State ────────────────────────────────────────
  RidesStatus _newB2CStatus = RidesStatus.initial;
  RidesStatus _acceptedB2CStatus = RidesStatus.initial;
  RidesStatus _b2bStatus = RidesStatus.initial;

  // ─── Trip Detail State ───────────────────────────────────────────
  RidesStatus _tripDetailStatus = RidesStatus.initial;
  TripDetail? _tripDetail;
  String? _tripDetailError;

  // Action state
  bool _isAcceptingTrip = false;
  bool _isRejectingTrip = false;

  List<RideItem> _newB2CRides = [];
  List<RideItem> _acceptedB2CRides = [];
  List<RideItem> _b2bRides = [];

  int _newB2CPage = 1;
  int _acceptedB2CPage = 1;
  int _b2bPage = 1;

  bool _newB2CHasMore = true;
  bool _acceptedB2CHasMore = true;
  bool _b2bHasMore = true;

  String? _errorMessage;

  // ─── Ride History State ──────────────────────────────────────────
  RidesStatus _completedStatus = RidesStatus.initial;
  RidesStatus _cancelledStatus = RidesStatus.initial;
  RidesStatus _historyB2BStatus = RidesStatus.initial;

  List<RideItem> _completedRides = [];
  List<RideItem> _cancelledRides = [];
  List<RideItem> _historyB2BRides = [];

  int _completedPage = 1;
  int _cancelledPage = 1;
  int _historyB2BPage = 1;

  bool _completedHasMore = true;
  bool _cancelledHasMore = true;
  bool _historyB2BHasMore = true;

  // ─── Trip Action State ───────────────────────────────────────────
  bool _isMarkingOnTheWay = false;
  bool _isMarkingArrived = false;
  bool _isStartingTrip = false;
  bool _isCompletingTrip = false;
  TripCompletionResponse? _completionSummary;

  // ─── Getters ─────────────────────────────────────────────────────
  // View All Rides
  RidesStatus get newB2CStatus => _newB2CStatus;
  RidesStatus get acceptedB2CStatus => _acceptedB2CStatus;
  RidesStatus get b2bStatus => _b2bStatus;

  List<RideItem> get newB2CRides => _newB2CRides;
  List<RideItem> get acceptedB2CRides => _acceptedB2CRides;
  List<RideItem> get b2bRides => _b2bRides;

  bool get newB2CHasMore => _newB2CHasMore;
  bool get acceptedB2CHasMore => _acceptedB2CHasMore;
  bool get b2bHasMore => _b2bHasMore;

  String? get errorMessage => _errorMessage;

  bool get isNewB2CLoading => _newB2CStatus == RidesStatus.loading;
  bool get isAcceptedB2CLoading => _acceptedB2CStatus == RidesStatus.loading;
  bool get isB2BLoading => _b2bStatus == RidesStatus.loading;

  bool get isNewB2CEmpty =>
      _newB2CStatus == RidesStatus.loaded && _newB2CRides.isEmpty;
  bool get isAcceptedB2CEmpty =>
      _acceptedB2CStatus == RidesStatus.loaded && _acceptedB2CRides.isEmpty;
  bool get isB2BEmpty => _b2bStatus == RidesStatus.loaded && _b2bRides.isEmpty;

  // Ride History
  RidesStatus get completedStatus => _completedStatus;
  RidesStatus get cancelledStatus => _cancelledStatus;
  RidesStatus get historyB2BStatus => _historyB2BStatus;

  List<RideItem> get completedRides => _completedRides;
  List<RideItem> get cancelledRides => _cancelledRides;
  List<RideItem> get historyB2BRides => _historyB2BRides;

  bool get completedHasMore => _completedHasMore;
  bool get cancelledHasMore => _cancelledHasMore;
  bool get historyB2BHasMore => _historyB2BHasMore;

  bool get isCompletedLoading => _completedStatus == RidesStatus.loading;
  bool get isCancelledLoading => _cancelledStatus == RidesStatus.loading;
  bool get isHistoryB2BLoading => _historyB2BStatus == RidesStatus.loading;

  bool get isCompletedEmpty =>
      _completedStatus == RidesStatus.loaded && _completedRides.isEmpty;
  bool get isCancelledEmpty =>
      _cancelledStatus == RidesStatus.loaded && _cancelledRides.isEmpty;
  bool get isHistoryB2BEmpty =>
      _historyB2BStatus == RidesStatus.loaded && _historyB2BRides.isEmpty;

  RidesStatus get tripDetailStatus => _tripDetailStatus;
  TripDetail? get tripDetail => _tripDetail;
  String? get tripDetailError => _tripDetailError;
  bool get isTripDetailLoading => _tripDetailStatus == RidesStatus.loading;
  bool get isTripDetailError => _tripDetailStatus == RidesStatus.error;
  bool get isTripDetailLoaded => _tripDetailStatus == RidesStatus.loaded;
  bool get isAcceptingTrip => _isAcceptingTrip;
  bool get isRejectingTrip => _isRejectingTrip;

  bool get isMarkingOnTheWay => _isMarkingOnTheWay;
  bool get isMarkingArrived => _isMarkingArrived;
  bool get isStartingTrip => _isStartingTrip;
  bool get isCompletingTrip => _isCompletingTrip;
  TripCompletionResponse? get completionSummary => _completionSummary;

  // ─── Load Methods ────────────────────────────────────────────────
  // Load new B2C rides
  Future<void> loadNewB2CRides({bool refresh = false}) async {
    if (refresh) {
      _newB2CPage = 1;
      _newB2CHasMore = true;
      _newB2CStatus = RidesStatus.loading;
      notifyListeners();
    } else if (_newB2CStatus == RidesStatus.loadingMore || !_newB2CHasMore) {
      return;
    } else {
      _newB2CStatus = RidesStatus.loadingMore;
      notifyListeners();
    }

    try {
      final response = await _apiService.getB2CRides(
        tab: RidesTab.newRides,
        page: _newB2CPage,
      );

      if (_newB2CPage == 1) {
        _newB2CRides = response.items;
      } else {
        _newB2CRides.addAll(response.items);
      }

      _newB2CHasMore = response.hasMore;
      _newB2CPage++;
      _newB2CStatus = RidesStatus.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _newB2CStatus = RidesStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load accepted B2C rides
  Future<void> loadAcceptedB2CRides({bool refresh = false}) async {
    if (refresh) {
      _acceptedB2CPage = 1;
      _acceptedB2CHasMore = true;
      _acceptedB2CStatus = RidesStatus.loading;
      notifyListeners();
    } else if (_acceptedB2CStatus == RidesStatus.loadingMore ||
        !_acceptedB2CHasMore) {
      return;
    } else {
      _acceptedB2CStatus = RidesStatus.loadingMore;
      notifyListeners();
    }

    try {
      final response = await _apiService.getB2CRides(
        tab: RidesTab.accepted,
        page: _acceptedB2CPage,
      );

      if (_acceptedB2CPage == 1) {
        _acceptedB2CRides = response.items;
      } else {
        _acceptedB2CRides.addAll(response.items);
      }

      _acceptedB2CHasMore = response.hasMore;
      _acceptedB2CPage++;
      _acceptedB2CStatus = RidesStatus.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _acceptedB2CStatus = RidesStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load B2B rides (view all)
  Future<void> loadB2BRides({bool refresh = false}) async {
    if (refresh) {
      _b2bPage = 1;
      _b2bHasMore = true;
      _b2bStatus = RidesStatus.loading;
      notifyListeners();
    } else if (_b2bStatus == RidesStatus.loadingMore || !_b2bHasMore) {
      return;
    } else {
      _b2bStatus = RidesStatus.loadingMore;
      notifyListeners();
    }

    try {
      final response = await _apiService.getB2BRides(
        page: _b2bPage,
        tab: RidesTab.newRides,
      );

      if (_b2bPage == 1) {
        _b2bRides = response.items;
      } else {
        _b2bRides.addAll(response.items);
      }

      _b2bHasMore = response.hasMore;
      _b2bPage++;
      _b2bStatus = RidesStatus.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _b2bStatus = RidesStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load completed rides
  Future<void> loadCompletedRides({bool refresh = false}) async {
    if (refresh) {
      _completedPage = 1;
      _completedHasMore = true;
      _completedStatus = RidesStatus.loading;
      notifyListeners();
    } else if (_completedStatus == RidesStatus.loadingMore ||
        !_completedHasMore) {
      return;
    } else {
      _completedStatus = RidesStatus.loadingMore;
      notifyListeners();
    }

    try {
      final response = await _apiService.getB2CRides(
        tab: RidesTab.completed,
        page: _completedPage,
      );

      if (_completedPage == 1) {
        _completedRides = response.items;
      } else {
        _completedRides.addAll(response.items);
      }

      _completedHasMore = response.hasMore;
      _completedPage++;
      _completedStatus = RidesStatus.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _completedStatus = RidesStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load cancelled rides
  Future<void> loadCancelledRides({bool refresh = false}) async {
    if (refresh) {
      _cancelledPage = 1;
      _cancelledHasMore = true;
      _cancelledStatus = RidesStatus.loading;
      notifyListeners();
    } else if (_cancelledStatus == RidesStatus.loadingMore ||
        !_cancelledHasMore) {
      return;
    } else {
      _cancelledStatus = RidesStatus.loadingMore;
      notifyListeners();
    }

    try {
      final response = await _apiService.getB2CRides(
        tab: RidesTab.cancelled,
        page: _cancelledPage,
      );

      if (_cancelledPage == 1) {
        _cancelledRides = response.items;
      } else {
        _cancelledRides.addAll(response.items);
      }

      _cancelledHasMore = response.hasMore;
      _cancelledPage++;
      _cancelledStatus = RidesStatus.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _cancelledStatus = RidesStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load B2B history rides
  Future<void> loadHistoryB2BRides({bool refresh = false}) async {
    if (refresh) {
      _historyB2BPage = 1;
      _historyB2BHasMore = true;
      _historyB2BStatus = RidesStatus.loading;
      notifyListeners();
    } else if (_historyB2BStatus == RidesStatus.loadingMore ||
        !_historyB2BHasMore) {
      return;
    } else {
      _historyB2BStatus = RidesStatus.loadingMore;
      notifyListeners();
    }

    try {
      final response = await _apiService.getB2BRides(
        tab: RidesTab.completed,
        page: _historyB2BPage,
      );

      if (_historyB2BPage == 1) {
        _historyB2BRides = response.items;
      } else {
        _historyB2BRides.addAll(response.items);
      }

      _historyB2BHasMore = response.hasMore;
      _historyB2BPage++;
      _historyB2BStatus = RidesStatus.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _historyB2BStatus = RidesStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ─── Load Trip Detail ────────────────────────────────────────────
  Future<bool> loadTripDetail(String id, {bool refresh = false}) async {
    // If same trip and already loaded, skip
    // if (!refresh &&
    //     _tripDetail?.id == id &&
    //     _tripDetailStatus == RidesStatus.loaded) {
    //   return true;
    // }

    try {
      _tripDetailStatus = RidesStatus.loading;
      _tripDetailError = null;
      if (_tripDetail?.id != id) {
        _tripDetail = null;
      }
      notifyListeners();

      final detail = await _apiService.getTripDetail(id);
      _tripDetail = detail;
      _tripDetailStatus = RidesStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _tripDetailStatus = RidesStatus.error;
      _tripDetailError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Call this after the UI has consumed the result so it isn't shown again.
  void clearLocationResult() {
    _lastLocationResult = null;
  }

  /// Fire-and-forget location push. Called after any trip status change.
  void pushLocationAfterStatusChange() async {
    final result = await _locationService.pushCurrentLocation();
    _lastLocationResult = result;
    notifyListeners();
  }

  // ─── Accept Trip ─────────────────────────────────────────────────
  Future<bool> acceptTrip(String id) async {
    if (_isAcceptingTrip) return false;

    try {
      _isAcceptingTrip = true;
      notifyListeners();

      final result = await _apiService.acceptTrip(id);

      // Update local trip detail with new status
      if (_tripDetail != null && _tripDetail!.id == id) {
        _tripDetail = _copyTripWithStatus(_tripDetail!, result.status);
      }

      // Remove from "new" list
      _newB2CRides.removeWhere((r) => r.id == id);

      _isAcceptingTrip = false;
      notifyListeners();
      pushLocationAfterStatusChange();

      return true;
    } catch (e) {
      _isAcceptingTrip = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // ─── Reject Trip ─────────────────────────────────────────────────
  Future<bool> rejectTrip(String id, {String? reason}) async {
    if (_isRejectingTrip) return false;

    try {
      _isRejectingTrip = true;
      notifyListeners();

      await _apiService.rejectTrip(id, reason: reason);

      // Remove from "new" list
      _newB2CRides.removeWhere((r) => r.id == id);

      _isRejectingTrip = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isRejectingTrip = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // Helper to copy TripDetail with updated status
  TripDetail _copyTripWithStatus(TripDetail trip, String newStatus) {
    return TripDetail(
      id: trip.id,
      bookingNumber: trip.bookingNumber,
      bookingType: trip.bookingType,
      serviceType: trip.serviceType,
      status: newStatus,
      scheduledDatetime: trip.scheduledDatetime,
      pickupAddress: trip.pickupAddress,
      pickupLat: trip.pickupLat,
      pickupLng: trip.pickupLng,
      dropoffAddress: trip.dropoffAddress,
      dropoffLat: trip.dropoffLat,
      dropoffLng: trip.dropoffLng,
      terminal: trip.terminal,
      flightNumber: trip.flightNumber,
      distanceKm: trip.distanceKm,
      durationMinutes: trip.durationMinutes,
      driverAcceptedAt: trip.driverAcceptedAt,
      driverArrivedAt: trip.driverArrivedAt,
      tripStartedAt: trip.tripStartedAt,
      tripCompletedAt: trip.tripCompletedAt,
      passenger: trip.passenger,
      passengerNote: trip.passengerNote,
      companyName: trip.companyName,
      driverPayout: trip.driverPayout,
    );
  }

  // ─── Mark On The Way ─────────────────────────────────────────────
  Future<bool> markOnTheWay(String id) async {
    if (_isMarkingOnTheWay) return false;

    try {
      _isMarkingOnTheWay = true;
      notifyListeners();

      final res = await _apiService.markOnTheWay(id);

      // Update cached trip detail status
      if (_tripDetail != null && _tripDetail!.id == id) {
        _tripDetail = _copyTripWithStatus(_tripDetail!, res.status);
      }

      _isMarkingOnTheWay = false;
      notifyListeners();
      pushLocationAfterStatusChange();

      return true;
    } catch (e) {
      _isMarkingOnTheWay = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // ─── Mark Arrived ────────────────────────────────────────────────
  Future<bool> markArrived(String id) async {
    if (_isMarkingArrived) return false;

    try {
      _isMarkingArrived = true;
      notifyListeners();

      final res = await _apiService.markArrived(id);

      // Update cached trip detail status
      if (_tripDetail != null && _tripDetail!.id == id) {
        _tripDetail = _copyTripWithStatus(_tripDetail!, res.status);
      }

      _isMarkingArrived = false;
      notifyListeners();
      pushLocationAfterStatusChange();

      return true;
    } catch (e) {
      _isMarkingArrived = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // ─── Start Trip ──────────────────────────────────────────────────
  Future<bool> startTrip(String id) async {
    if (_isStartingTrip) return false;

    try {
      _isStartingTrip = true;
      notifyListeners();

      final res = await _apiService.startTrip(id);

      if (_tripDetail != null && _tripDetail!.id == id) {
        _tripDetail = _copyTripWithStatus(_tripDetail!, res.status);
      }

      _isStartingTrip = false;
      notifyListeners();
      pushLocationAfterStatusChange();

      return true;
    } catch (e) {
      _isStartingTrip = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // ─── Complete Trip ───────────────────────────────────────────────
  Future<TripCompletionResponse> completeTrip(String id) async {
    if (_isCompletingTrip) {
      throw ApiMessageException('Already completing trip');
    }

    try {
      _isCompletingTrip = true;
      _completionSummary = null;
      notifyListeners();

      final summary = await _apiService.completeTrip(id);
      _completionSummary = summary;

      if (_tripDetail != null && _tripDetail!.id == id) {
        _tripDetail = _copyTripWithStatus(_tripDetail!, 'completed');
      }

      _isCompletingTrip = false;
      notifyListeners();
      pushLocationAfterStatusChange();

      return summary;
    } catch (e) {
      _isCompletingTrip = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // ─── Clear Methods ───────────────────────────────────────────────
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearCurrentRide() {
    _tripDetail = null;
  }

  void reset() {
    _newB2CStatus = RidesStatus.initial;
    _acceptedB2CStatus = RidesStatus.initial;
    _b2bStatus = RidesStatus.initial;
    _completedStatus = RidesStatus.initial;
    _cancelledStatus = RidesStatus.initial;
    _historyB2BStatus = RidesStatus.initial;

    _newB2CRides = [];
    _acceptedB2CRides = [];
    _b2bRides = [];
    _completedRides = [];
    _cancelledRides = [];
    _historyB2BRides = [];

    _newB2CPage = 1;
    _acceptedB2CPage = 1;
    _b2bPage = 1;
    _completedPage = 1;
    _cancelledPage = 1;
    _historyB2BPage = 1;

    _newB2CHasMore = true;
    _acceptedB2CHasMore = true;
    _b2bHasMore = true;
    _completedHasMore = true;
    _cancelledHasMore = true;
    _historyB2BHasMore = true;

    _tripDetailStatus = RidesStatus.initial;
    _tripDetail = null;
    _tripDetailError = null;
    _isAcceptingTrip = false;
    _isRejectingTrip = false;

    _isMarkingOnTheWay = false;
    _isMarkingArrived = false;
    _isStartingTrip = false;
    _isCompletingTrip = false;
    _completionSummary = null;

    _errorMessage = null;
    notifyListeners();
  }
}
