// lib/providers/earnings_provider.dart
import 'package:customerapp/core/api/profile_api_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:customerapp/models/driver/earnings_models.dart';

enum EarningsStatus { initial, loading, loaded, error }

class EarningsProvider extends ChangeNotifier {
  final ProfileApiService _apiService = ProfileApiService();

  EarningsStatus _status = EarningsStatus.initial;
  String? _errorMessage;
  EarningsResponse? _earnings;

  EarningsStatus get status => _status;
  String? get errorMessage => _errorMessage;
  EarningsResponse? get earnings => _earnings;

  bool get isLoading => _status == EarningsStatus.loading;
  bool get hasData => _earnings != null;
  bool get isError => _status == EarningsStatus.error;

  // Derived getters
  double get totalEarnings => _earnings?.totalEarnings ?? 0;
  int get totalTrips => _earnings?.totalTrips ?? 0;
  List<EarningChartPoint> get chart => _earnings?.chart ?? [];
  List<EarningTransaction> get transactions => _earnings?.transactions ?? [];

  // Per-period stats
  PeriodStat? get today => _earnings?.today;
  PeriodStat? get week => _earnings?.week;
  PeriodStat? get month => _earnings?.month;
  PeriodStat? get year => _earnings?.year;

  String get formattedTotalEarnings =>
      _earnings?.formattedTotalEarnings ?? '0 ${'sar'.tr()}';

  // Overall acceptance / completion (top-level from API)
  double get overallAcceptanceRate => _earnings?.acceptanceRate ?? 0;
  double get overallCompletionRate => _earnings?.completionRate ?? 0;

  Future<void> loadEarnings({bool refresh = false}) async {
    try {
      _status = EarningsStatus.loading;
      _errorMessage = null;
      notifyListeners();

      final data = await _apiService.getEarnings();
      _earnings = data;
      _status = EarningsStatus.loaded;
      notifyListeners();
    } catch (e) {
      _status = EarningsStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> refresh() => loadEarnings(refresh: true);

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void reset() {
    _status = EarningsStatus.initial;
    _errorMessage = null;
    _earnings = null;
    notifyListeners();
  }
}
