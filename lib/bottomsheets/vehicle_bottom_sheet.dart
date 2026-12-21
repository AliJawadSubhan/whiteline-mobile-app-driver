import 'package:customerapp/models/driver/profile_models.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class VehicleDetailsBottomSheet {
  static void show(BuildContext context, {required CurrentVehicle vehicle}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _VehicleDetailsSheet(vehicle: vehicle),
    );
  }
}

class _VehicleDetailsSheet extends StatelessWidget {
  final CurrentVehicle vehicle;

  const _VehicleDetailsSheet({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(24),
          topEnd: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ─── Drag Handle ────────────────────────────────────────────
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 84,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade600,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // ─── Section Header ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                Text(
                  'current_vehicle_upper'.tr(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: "InterNew",
                    color: Colors.grey.shade700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // ─── Vehicle Image ──────────────────────────────────────────
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 175,
            width: double.maxFinite,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Stack(
              alignment: AlignmentGeometry.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Image.asset(
                    "assets/images/logo-bg.png",
                    width: double.maxFinite,
                    color: Colors.grey.shade300,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: _buildVehicleImage(vehicle),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // ─── Vehicle Details List ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              spacing: 14,
              children: [
                _buildDetailRow(
                  icon: "assets/icons/car_icon.png",
                  label: 'vehicle_model_upper'.tr(),
                  value: vehicle.model,
                ),
                _buildDetailRow(
                  icon: "assets/icons/calendar_filled.png",
                  label: 'vehicle_year_upper'.tr(),
                  value: vehicle.year.toString(),
                ),
                _buildDetailRow(
                  icon: "assets/icons/id_icon.png",
                  label: 'plate_number_upper'.tr(),
                  value: vehicle.plateNumber,
                ),
                _buildDetailRow(
                  icon: "assets/icons/star.png",
                  label: 'vehicle_type_upper'.tr(),
                  value:
                      vehicle.vehicleType ??
                      vehicle.category ??
                      'not_available'.tr(),
                ),
                _buildDetailRow(
                  icon: "assets/icons/color.png",
                  label: 'vehicle_color_upper'.tr(),
                  value: vehicle.color?.isNotEmpty == true
                      ? vehicle.color!
                      : 'Black',
                ),
                if (vehicle.registrationNumber != null &&
                    vehicle.registrationNumber!.isNotEmpty)
                  _buildDetailRow(
                    icon: "assets/icons/id_icon.png",
                    label: 'vehicle_registration_upper'.tr(),
                    value: vehicle.registrationNumber!,
                  ),
                _buildDetailRow(
                  icon: "assets/icons/car_icon.png",
                  label: 'vehicle_insurance_upper'.tr(),
                  value: vehicle.insuranceNumber?.isNotEmpty == true
                      ? vehicle.insuranceNumber!
                      : 'not_available'.tr(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // ─── Support Message ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    'change_vehicle_message'.tr(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.black,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }

  Widget _buildVehicleImage(CurrentVehicle vehicle) {
    final imageUrl = vehicle.image;

    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _vehicleAssetImage(),
      );
    }

    return _vehicleAssetImage();
  }

  Widget _vehicleAssetImage() {
    return Image.asset(
      'assets/images/mercedes.png',
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Center(
          child: Icon(
            Icons.directions_car,
            color: Colors.grey.shade400,
            size: 64,
          ),
        );
      },
    );
  }

  Widget _buildDetailRow({
    required String icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: const Color(0xffF8F8F6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Image.asset(icon, color: AppTheme.primaryDarkText),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 1,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade800,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 1,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              fontFamily: "Montserrat",
              color: AppTheme.black,
            ),
            textAlign: TextAlign.start,
          ),
        ),
      ],
    );
  }
}
