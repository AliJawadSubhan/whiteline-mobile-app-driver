// lib/providers/b2b_provider.dart
import 'package:customerapp/core/api/b2b_api_service.dart';
import 'package:customerapp/core/services/location_service.dart';
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:flutter/material.dart';

enum B2BStatus { initial, loading, loaded, error }

class B2BProvider extends ChangeNotifier {
  final B2BApiService _api = B2BApiService();
  final LocationService _locationService = LocationService();

  B2BStatus _status = B2BStatus.initial;
  TripDetail? _trip;
  String? _error;

  bool _isStarting = false;
  bool _isStopping = false;

  // ── Getters ─────────────────────────────────────────────────────
  B2BStatus get status => _status;
  TripDetail? get trip => _trip;
  String? get error => _error;

  bool get isLoading => _status == B2BStatus.loading;
  bool get isLoaded => _status == B2BStatus.loaded;
  bool get isError => _status == B2BStatus.error;

  bool get isStarting => _isStarting;
  bool get isStopping => _isStopping;
  bool get isBusy => _isStarting || _isStopping;

  /// True when the backend says the ride is currently running.
  bool get isOngoing => _trip?.isOngoing ?? false;

  // ── Load ────────────────────────────────────────────────────────
  Future<bool> loadTrip(String id, {bool refresh = false}) async {
    if (!refresh && _trip?.id == id && _status == B2BStatus.loaded) {
      return true;
    }

    try {
      _status = B2BStatus.loading;
      _error = null;
      if (_trip?.id != id) _trip = null;
      notifyListeners();

      final detail = await _api.getTripDetail(id);
      _trip = detail;
      _status = B2BStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = B2BStatus.error;
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void pushLocationAfterStatusChange() async {
    final result = await _locationService.pushCurrentLocation();
    // notifyListeners();
  }

  // ── Start / Stop ────────────────────────────────────────────────
  Future<bool> startRide() async {
    final id = _trip?.id;
    if (id == null || _isStarting) return false;

    try {
      _isStarting = true;
      notifyListeners();

      final res = await _api.startB2BRide(id);

      // Optimistically flip isOngoing; then refetch to get the canonical state.
      _trip = _copyWithOngoing(_trip!, res.isOngoing ?? true);
      notifyListeners();

      await loadTrip(id, refresh: true);
      pushLocationAfterStatusChange();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    } finally {
      _isStarting = false;
      notifyListeners();
    }
  }

  Future<bool> stopRide() async {
    final id = _trip?.id;
    if (id == null || _isStopping) return false;

    try {
      _isStopping = true;
      notifyListeners();

      final res = await _api.stopB2BRide(id);

      _trip = _copyWithOngoing(_trip!, res.isOngoing ?? false);
      notifyListeners();

      await loadTrip(id, refresh: true);
      pushLocationAfterStatusChange();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    } finally {
      _isStopping = false;
      notifyListeners();
    }
  }

  void clear() {
    _trip = null;
    _status = B2BStatus.initial;
    _error = null;
    _isStarting = false;
    _isStopping = false;
    notifyListeners();
  }

  // ── Internals ───────────────────────────────────────────────────
  TripDetail _copyWithOngoing(TripDetail t, bool ongoing) {
    // Assuming TripDetail is immutable with a named constructor
    return TripDetail(
      id: t.id,
      bookingNumber: t.bookingNumber,
      bookingType: t.bookingType,
      serviceType: t.serviceType,
      status: t.status,
      scheduledDatetime: t.scheduledDatetime,
      pickupAddress: t.pickupAddress,
      pickupLat: t.pickupLat,
      pickupLng: t.pickupLng,
      dropoffAddress: t.dropoffAddress,
      dropoffLat: t.dropoffLat,
      dropoffLng: t.dropoffLng,
      terminal: t.terminal,
      flightNumber: t.flightNumber,
      distanceKm: t.distanceKm,
      durationMinutes: t.durationMinutes,
      driverAcceptedAt: t.driverAcceptedAt,
      driverArrivedAt: t.driverArrivedAt,
      tripStartedAt: t.tripStartedAt,
      tripCompletedAt: t.tripCompletedAt,
      passenger: t.passenger,
      passengerNote: t.passengerNote,
      companyName: t.companyName,
      driverPayout: t.driverPayout,
      isOngoing: ongoing,
    );
  }
}
