import 'dart:async';
import 'dart:ui' as ui;

import 'package:customerapp/bottomsheets/reject_ride_bottom_sheet.dart';
import 'package:customerapp/core/providers/rides_provider.dart';
import 'package:customerapp/main.dart';
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:customerapp/screens/view_all_rides/accepted_ride_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/route_map_helper.dart';
import 'package:customerapp/widgets/appbar_back_button.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:customerapp/widgets/pickup_dropoff_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class NewRideDetailScreen extends StatefulWidget {
  final String rideId;

  const NewRideDetailScreen({super.key, required this.rideId});

  @override
  State<NewRideDetailScreen> createState() => _NewRideDetailScreenState();
}

class _NewRideDetailScreenState extends State<NewRideDetailScreen> {
  bool _isAccepting = false;
  bool _isRejecting = false;

  List<LatLng> _routePoints = const [];
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final Completer<GoogleMapController> _mapController = Completer();
  bool _isLoadingRoute = true;
  String? _routeError;
  BitmapDescriptor? _pickupIcon;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<RidesProvider>().loadTripDetail(widget.rideId);
      await _initIconsAndRoute();
    });
  }

  @override
  void dispose() {
    _mapController.future.then((c) => c.dispose()).catchError((_) {});
    super.dispose();
  }

  Future<BitmapDescriptor> _circleMarker({
    required Color fill,
    double size = 78,
    double holeRatio = 0.42,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = Offset(size / 2, size / 2);
    final radius = size / 2 - 8;
    final holeRadius = radius * holeRatio;

    final shadowPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: center.translate(0, 3), radius: radius))
      ..addOval(
        Rect.fromCircle(center: center.translate(0, 3), radius: holeRadius),
      );
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = Colors.black.withOpacity(0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    final haloPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..addOval(Rect.fromCircle(center: center, radius: radius - 4));
    canvas.drawPath(haloPath, Paint()..color = Colors.white);

    final ringPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: center, radius: radius - 4))
      ..addOval(Rect.fromCircle(center: center, radius: holeRadius));
    canvas.drawPath(ringPath, Paint()..color = fill);

    final image = await recorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  Future<void> _initIconsAndRoute() async {
    final icon = await _circleMarker(fill: AppTheme.primaryDarkText);
    if (!mounted) return;
    setState(() => _pickupIcon = icon);
    await _loadRoute();
  }

  Future<void> _loadRoute() async {
    final provider = context.read<RidesProvider>();
    final ride = provider.tripDetail;
    if (ride == null || !mounted) return;

    final pLat = double.tryParse(ride.pickupLat ?? '');
    final pLng = double.tryParse(ride.pickupLng ?? '');
    final dLat = double.tryParse(ride.dropoffLat ?? '');
    final dLng = double.tryParse(ride.dropoffLng ?? '');
    if (pLat == null || pLng == null || dLat == null || dLng == null) {
      if (!mounted) return;
      setState(() {
        _isLoadingRoute = false;
        _routeError = 'missing_coordinates'.tr();
      });
      return;
    }

    final pickup = LatLng(pLat, pLng);
    final dropoff = LatLng(dLat, dLng);

    final points = await RoutesApiHelper.computeRoutePoints(
      origin: pickup,
      destination: dropoff,
    );

    if (!mounted) return;

    setState(() {
      _isLoadingRoute = false;
      _routePoints = points;

      _markers
        ..clear()
        ..addAll({
          Marker(
            markerId: const MarkerId('pickup'),
            position: pickup,
            infoWindow: InfoWindow(title: 'pickup'.tr()),
            icon:
                _pickupIcon ??
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            anchor: const Offset(0.5, 1.0),
          ),
          Marker(
            markerId: const MarkerId('dropoff'),
            position: dropoff,
            infoWindow: InfoWindow(title: 'dropoff'.tr()),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
            anchor: const Offset(0.5, 1.0),
          ),
        });

      _polylines
        ..clear()
        ..add(
          Polyline(
            polylineId: const PolylineId('route'),
            points: points,
            color: AppTheme.primaryDarkText,
            width: 5,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap,
            jointType: JointType.round,
          ),
        );

      if (points.isEmpty) {
        _routeError = 'could_not_fetch_route'.tr();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _fitBounds(pickup, dropoff),
    );
  }

  Future<void> _fitBounds(LatLng fallbackA, LatLng fallbackB) async {
    if (!_mapController.isCompleted) return;

    final controller = await _mapController.future;
    final points = _routePoints.isNotEmpty
        ? _routePoints
        : [fallbackA, fallbackB];

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final p in points) {
      minLat = minLat < p.latitude ? minLat : p.latitude;
      maxLat = maxLat > p.latitude ? maxLat : p.latitude;
      minLng = minLng < p.longitude ? minLng : p.longitude;
      maxLng = maxLng > p.longitude ? maxLng : p.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 40));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: const AppbarBackButton(),
        title: Text('view_detail'.tr()),
        actions: const [NotificationButton()],
        centerTitle: true,
        backgroundColor: AppTheme.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Consumer<RidesProvider>(
        builder: (context, provider, child) {
          if (provider.isTripDetailLoading && provider.tripDetail == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.isTripDetailError && provider.tripDetail == null) {
            return _buildErrorState(
              provider.tripDetailError ?? 'failed_load_ride'.tr(),
              () => provider.loadTripDetail(widget.rideId, refresh: true),
            );
          }

          final ride = provider.tripDetail;
          if (ride == null) {
            return _buildErrorState(
              'ride_not_found'.tr(),
              () => provider.loadTripDetail(widget.rideId, refresh: true),
            );
          }

          return SafeArea(
            bottom: true,
            child: RefreshIndicator(
              onRefresh: () async {
                await provider.loadTripDetail(widget.rideId, refresh: true);
              },
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          _buildIncomingBanner(),
                          const SizedBox(height: 16),
                          _buildMapPreview(ride),
                          const SizedBox(height: 16),
                          _buildRideDetailsCard(ride),
                          const SizedBox(height: 16),
                          _buildPassengerCard(ride),
                          const SizedBox(height: 16),
                          // const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: _buildActionButtons(ride, provider),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildIncomingBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xdb3dd7c),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.black.withOpacity(0.1), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primary, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.1),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(11.0),
              child: Image.asset(
                "assets/icons/incoming.png",
                color: AppTheme.primaryDarkText,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'incoming_upper'.tr(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: "InterNew",
                    color: AppTheme.primaryDarkText,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'new_ride_request'.tr(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontFamily: "InterNew",
                    fontWeight: FontWeight.w600,
                    color: AppTheme.black,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.black.withOpacity(0.02),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: const HeroIcon(
                  HeroIcons.bell,
                  style: HeroIconStyle.solid,
                  color: Color(0xffFFE522),
                  size: 20,
                ),
              ),
              const SizedBox(height: 2),
              Image.asset("assets/images/mercedes.png", width: 60),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapPreview(TripDetail ride) {
    final pLat = double.tryParse(ride.pickupLat ?? '');
    final pLng = double.tryParse(ride.pickupLng ?? '');
    final dLat = double.tryParse(ride.dropoffLat ?? '');
    final dLng = double.tryParse(ride.dropoffLng ?? '');

    if (pLat == null || pLng == null || dLat == null || dLng == null) {
      return Container(
        height: 160,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(15),
          image: const DecorationImage(
            image: AssetImage('assets/images/map_image.png'),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    final pickup = LatLng(pLat, pLng);
    final dropoff = LatLng(dLat, dLng);

    return Container(
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey.shade100,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(target: pickup, zoom: 12),
            markers: _markers,
            polylines: _polylines,
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
            scrollGesturesEnabled: false,
            zoomGesturesEnabled: false,
            onMapCreated: (controller) {
              if (!_mapController.isCompleted) {
                _mapController.complete(controller);
              }
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _fitBounds(pickup, dropoff),
              );
            },
          ),
          if (_isLoadingRoute)
            Container(
              color: Colors.white.withOpacity(0.3),
              alignment: Alignment.center,
              child: const CircularProgressIndicator(),
            ),
          PositionedDirectional(
            bottom: 12,
            end: 12,
            child: GestureDetector(
              onTap: () => _openRoutePreview(ride),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'route_preview'.tr(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: "InterNew",
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      color: AppTheme.primaryDarkText,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openRoutePreview(TripDetail ride) async {
    final pickupLat = ride.pickupLat;
    final pickupLng = ride.pickupLng;
    final dropoffLat = ride.dropoffLat;
    final dropoffLng = ride.dropoffLng;

    Uri uri;
    if (pickupLat != null &&
        pickupLng != null &&
        dropoffLat != null &&
        dropoffLng != null) {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1'
        '&origin=$pickupLat,$pickupLng'
        '&destination=$dropoffLat,$dropoffLng'
        '&travelmode=driving',
      );
    } else {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1'
        '&origin=${Uri.encodeComponent(ride.pickupAddress)}'
        '&destination=${Uri.encodeComponent(ride.dropoffAddress)}'
        '&travelmode=driving',
      );
    }

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch maps';
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('could_not_open_route_preview'.tr()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildRideDetailsCard(TripDetail ride) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          PickupDropoffWidget(
            pickupLocation: ride.pickupAddress,
            dropoffLocation: ride.dropoffAddress,
          ),
          const SizedBox(height: 20),
          Row(
            spacing: isWhitelineChauffeur ? 6 : 10,
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: "assets/icons/calendar_filled.png",
                  label: 'date_label'.tr(),
                  value: ride.formattedDate,
                  enforceLtr: true, // ← date: force LTR
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  icon: "assets/icons/duration.png",
                  label: 'estimate_time'.tr(),
                  value: ride.durationMinutes != null
                      ? '${ride.durationMinutes} ${'minutes_short'.tr()}'
                      : 'not_available'.tr(),
                  // enforceLtr: true, // ← time/duration: force LTR
                ),
              ),
              if (isWhitelineChauffeur)
                Expanded(
                  child: _buildInfoItem(
                    icon: "assets/icons/trip.png",
                    label: 'estimate_distance'.tr(),
                    value: ride.distanceKm != null
                        ? '${ride.distanceKm} km'
                        : 'not_available'.tr(),
                    enforceLtr: true, // ← distance: force LTR
                  ),
                ),
            ],
          ),
          if (!isWhitelineChauffeur) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    icon: "assets/icons/trip.png",
                    label: 'estimate_distance'.tr(),
                    value: ride.distanceKm != null
                        ? '${ride.distanceKm} km'
                        : 'not_available'.tr(),
                    enforceLtr: true, // ← distance: force LTR
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoItem(
                    icon: "assets/icons/wallet.png",
                    label: 'earning'.tr(),
                    value: ride.driverPayout != null
                        ? '${ride.driverPayout} ${'sar'.tr()}'
                        : 'not_available'.tr(),
                    isDark: true,
                    // earning: no enforceLtr → follows ambient
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required String icon,
    required String label,
    required String value,
    bool isDark = false,
    bool enforceLtr = false, // ← new flag
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isDark || isWhitelineChauffeur ? 8 : 10,
        horizontal: isWhitelineChauffeur ? 5 : 9,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.black : AppTheme.bgGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Image.asset(
                icon,
                color: AppTheme.primaryDarkText,
                width: 15,
              ),
            ),
          ),
          SizedBox(width: isWhitelineChauffeur ? 3 : 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isWhitelineChauffeur ? 9 : 10,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : Colors.grey.shade500,
                  ),
                ),
                enforceLtr
                    ? Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isDark
                                ? 14
                                : isWhitelineChauffeur
                                ? 11
                                : 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppTheme.primary : AppTheme.black,
                          ),
                        ),
                      )
                    : Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isDark
                              ? 14
                              : isWhitelineChauffeur
                              ? 11
                              : 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppTheme.primary : AppTheme.black,
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerCard(TripDetail ride) {
    final passenger = ride.passenger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xffF8F8F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade200,
              image:
                  passenger?.profilePhotoUrl != null &&
                      passenger!.profilePhotoUrl!.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(passenger.profilePhotoUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child:
                passenger?.profilePhotoUrl == null ||
                    passenger!.profilePhotoUrl!.isEmpty
                ? const Icon(Icons.person, color: Colors.grey)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'passenger_upper'.tr(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.greyText,
                  ),
                ),
                Text(
                  (passenger?.fullName == null || passenger!.fullName!.isEmpty)
                      ? 'passenger_fallback'.tr()
                      : passenger.fullName!,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: "InterNew",
                    color: AppTheme.black,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: passenger == null
                  ? null
                  : () => _callPassenger(passenger.phone),
              icon: const Icon(
                Icons.phone,
                color: AppTheme.primaryDarkText,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _callPassenger(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        await Clipboard.setData(ClipboardData(text: phone));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('phone_copied', namedArgs: {'phone': phone})),
          ),
        );
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: phone));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('phone_copied', namedArgs: {'phone': phone})),
        ),
      );
    }
  }

  Widget _buildActionButtons(TripDetail ride, RidesProvider provider) {
    final isLoading = _isAccepting || _isRejecting;

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: isLoading ? null : () => _handleReject(ride, provider),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.red,
                side: BorderSide(color: Colors.grey.shade500, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isRejecting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,

                      child: Text(
                        'reject_ride'.tr(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: "InterNew",
                        ),
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _handleAccept(ride, provider),
              child: _isAccepting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,

                      child: Text(
                        'accept_ride'.tr(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: "InterNew",
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleAccept(TripDetail ride, RidesProvider provider) async {
    setState(() => _isAccepting = true);

    try {
      await provider.acceptTrip(ride.id);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AcceptedRideDetailScreen(rideId: ride.id),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isAccepting = false);
      _showErrorSnack(e);
    }
  }

  Future<void> _handleReject(TripDetail ride, RidesProvider provider) async {
    final confirmed = await RejectRideBottomSheet.show(context);

    if (confirmed != true || !mounted) return;

    setState(() => _isRejecting = true);

    try {
      await provider.rejectTrip(ride.id);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRejecting = false);
      _showErrorSnack(e);
    }
  }

  void _showErrorSnack(dynamic error) {
    final msg = error.toString().replaceFirst('Exception: ', '');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildErrorState(String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.black,
              ),
              child: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
