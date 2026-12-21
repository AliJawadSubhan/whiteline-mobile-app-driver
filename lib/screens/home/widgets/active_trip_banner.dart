import 'package:customerapp/core/providers/dashboard_provider.dart';
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:customerapp/screens/in_progress_ride/ride_inprogress_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ActiveTripBanner extends StatelessWidget {
  const ActiveTripBanner({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Consumer<DashboardProvider>(
      builder: (context, provider, _) {
        final trip = provider.activeTrip;
        if (trip == null) return const SizedBox.shrink();
        return _buildBanner(context, trip);
      },
    );
  }

  Widget _buildBanner(BuildContext context, TripDetail trip) {
    final headline = _headlineFor(trip.status);
    final subtitle = _subtitleFor(trip);
    final dropoff = trip.dropoffAddress;

    return GestureDetector(
      onTap: () => _resume(context, trip),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.black,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              height: 30,
              child: Image.asset("assets/icons/steering.png"),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    headline,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'InterNew',
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'InterNew',
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 36,
              color: Colors.white.withOpacity(0.15),
              margin: const EdgeInsets.symmetric(horizontal: 8),
            ),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'dropoff'.tr(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'InterNew',
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dropoff,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'InterNew',
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () => _resume(context, trip),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                minimumSize: const Size(0, 36),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'resume'.tr(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'InterNew',
                  color: AppTheme.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _headlineFor(String status) {
    switch (status) {
      case 'arrived':
      case 'driver_arrived':
        return 'arrived_at_pickup'.tr();
      case 'en_route':
      case 'started':
      case 'trip_started':
      case 'in_progress':
        return 'trip_in_progress_short'.tr();
      default:
        return 'active_trip'.tr();
    }
  }

  String _subtitleFor(TripDetail trip) {
    final parts = <String>[];
    if (trip.companyName != null && trip.companyName!.isNotEmpty) {
      parts.add(trip.companyName!);
    } else {
      parts.add(trip.bookingType.toUpperCase());
    }
    final vehicle = trip.vehicleClassName;
    if (vehicle != null && vehicle.isNotEmpty) {
      parts.add(vehicle);
    }
    return parts.join(' · ');
  }

  void _resume(BuildContext context, TripDetail trip) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            RideInProgressScreen(rideId: trip.id, status: trip.status),
      ),
    );
  }
}
