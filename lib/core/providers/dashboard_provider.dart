// lib/providers/dashboard_provider.dart
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:flutter/material.dart';
import 'package:customerapp/core/api/dashboard_api_service.dart';
import 'package:customerapp/models/driver/dashboard_models.dart';

enum DashboardStatus { loading, loaded, error, offline }

class DashboardProvider extends ChangeNotifier {
  final DashboardApiService _apiService = DashboardApiService();

  DashboardStatus _status = DashboardStatus.loading;
  String? _errorMessage;
  DriverDashboardResponse? _dashboardData;
  bool _isOnline = true;
  bool _isTogglingAvailability = false;

  DashboardStatus get status => _status;
  String? get errorMessage => _errorMessage;
  DriverDashboardResponse? get dashboard => _dashboardData;
  bool get isOnline => _isOnline;
  bool get isLoading => _status == DashboardStatus.loading;
  bool get hasData => _dashboardData != null;
  bool get isTogglingAvailability => _isTogglingAvailability;

  // ─── Active Trip State ──────────────────────────────────────────
  TripDetail? _activeTrip;
  bool _isActiveTripLoading = false;
  String? _activeTripError;

  // Derived getters for UI
  DriverInfo? get driver => _dashboardData?.driver;
  DashboardStats? get stats => _dashboardData?.stats;
  LatestRide? get latestB2cRide => _dashboardData?.latestB2cRide;
  LatestRide? get latestB2bRide => _dashboardData?.latestB2bRide;
  AssignedVehicle? get assignedVehicle => _dashboardData?.assignedVehicle;
  EarningsSummary? get earnings => _dashboardData?.earnings;
  int get unreadNotifications => _dashboardData?.unreadNotifications ?? 0;
  bool get isMarketplaceDriver => _dashboardData?.isMarketplaceDriver ?? false;
  bool get isEmployeeDriver => _dashboardData?.isEmployeeDriver ?? false;
  bool get hasAssignedVehicle => _dashboardData?.hasAssignedVehicle ?? false;

  PeriodStat? get todayStats => _dashboardData?.today;
  PeriodStat? get weekStats => _dashboardData?.week;
  PeriodStat? get monthStats => _dashboardData?.month;
  PeriodStat? get yearStats => _dashboardData?.year;

  TripDetail? get activeTrip => _activeTrip;
  bool get isActiveTripLoading => _isActiveTripLoading;
  String? get activeTripError => _activeTripError;
  bool get hasActiveTrip => _activeTrip != null;

  /// Only these statuses count as "in progress" for the banner.
  static const _ongoingStatuses = {
    'driver_arrived',
    'arrived',
    'en_route',
    'trip_started',
    'started',
    'in_progress',
  };

  void refreshActiveTripAfterStatusChange({bool wasCompleted = false}) {
    if (wasCompleted) {
      _activeTrip = null;
      _activeTripError = null;
      notifyListeners();
    }
    // Silent refetch so we don't flash a spinner if the banner is already shown.
    loadActiveTrip(silent: true);
  }

  Future<void> loadActiveTrip({bool silent = false}) async {
    if (_isActiveTripLoading) return;

    _isActiveTripLoading = true;
    if (!silent) notifyListeners();

    try {
      final trip = await _apiService.getActiveTrip();

      if (trip != null && _ongoingStatuses.contains(trip.status)) {
        _activeTrip = trip;
        _activeTripError = null;
      } else {
        // Trip exists but in a status we don't want to banner (e.g. assigned),
        // or no trip at all → clear it.
        _activeTrip = null;
        _activeTripError = null;
      }
    } catch (e) {
      _activeTripError = e.toString().replaceFirst('Exception: ', '');
      // Don't clear an existing banner on transient errors — leave the
      // cached one in place so the driver can still tap it.
    } finally {
      _isActiveTripLoading = false;
      notifyListeners();
    }
  }

  void clearActiveTrip() {
    _activeTrip = null;
    _activeTripError = null;
    notifyListeners();
  }

  // Load dashboard data
  Future<bool> loadDashboard({bool silent = false}) async {
    try {
      if (!silent) {
        _status = DashboardStatus.loading;
        _errorMessage = null;
        notifyListeners();
      }

      final data = await _apiService.getDashboard();
      _dashboardData = data;

      // Sync online status from driver data
      _isOnline = data.driver.isOnline;

      _status = DashboardStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      // On silent refresh failure, keep existing data and status
      if (!silent || _dashboardData == null) {
        _status = DashboardStatus.error;
        _errorMessage = e.toString();
      }
      notifyListeners();
      return false;
    }
  }

  // Toggle online/offline status
  Future<bool> toggleAvailability() async {
    if (_isTogglingAvailability) return false;

    try {
      _isTogglingAvailability = true;
      _errorMessage = null;
      notifyListeners();

      final newStatus = !_isOnline;
      final statusText = newStatus ? 'online' : 'offline';

      final success = await _apiService.updateAvailability(statusText);

      if (success) {
        _isOnline = newStatus;

        // Update local driver data via copyWith — no constructor rebuild
        if (_dashboardData != null) {
          _dashboardData = _dashboardData!.copyWith(
            driver: _dashboardData!.driver.copyWith(
              availabilityStatus: statusText,
            ),
          );
        }

        _isTogglingAvailability = false;
        notifyListeners();
        return true;
      } else {
        _isTogglingAvailability = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isTogglingAvailability = false;
      notifyListeners();

      rethrow;
    }
  }

  // Go online
  Future<bool> goOnline() async {
    if (_isOnline) return true;
    return toggleAvailability();
  }

  // Go offline
  Future<bool> goOffline() async {
    if (!_isOnline) return true;
    return toggleAvailability();
  }

  // Refresh dashboard (pull to refresh)
  Future<void> refreshDashboard() async {
    await loadDashboard(silent: true);
    await loadActiveTrip();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Reset provider state
  void reset() {
    _status = DashboardStatus.loading;
    _errorMessage = null;
    _dashboardData = null;
    _isOnline = true;
    _isTogglingAvailability = false;
    notifyListeners();
  }
}
