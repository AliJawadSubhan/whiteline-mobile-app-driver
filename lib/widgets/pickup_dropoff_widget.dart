import 'package:customerapp/widgets/vertical_dotted_line.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:customerapp/utils/app_theme.dart';

class PickupDropoffWidget extends StatelessWidget {
  final String pickupLocation;
  final String pickupSubLocation;
  final String dropoffLocation;
  final String dropoffSubLocation;
  final bool isBold;
  final Color color;

  const PickupDropoffWidget({
    super.key,
    this.pickupLocation = "",
    this.pickupSubLocation = "",
    this.dropoffLocation = "",
    this.dropoffSubLocation = "",
    this.color = AppTheme.primary,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline
          Column(
            children: [
              const SizedBox(height: 12),

              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 4.5),
                ),
              ),

              // Automatically fills remaining space
              Expanded(
                child: Container(
                  width: 20,
                  alignment: Alignment.center,
                  child: const VerticalDottedLine(showCenterDot: false),
                ),
              ),

              Icon(Icons.location_on, color: color, size: 22),
              SizedBox(height: 15),
            ],
          ),

          const SizedBox(width: 12),

          // Locations
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LocationTile(
                  title: 'pickup_upper'.tr(),
                  location: pickupLocation,
                  subLocation: pickupSubLocation,
                  isBold: isBold,
                ),

                SizedBox(height: 12),

                _LocationTile(
                  title: 'dropoff_upper'.tr(),
                  location: dropoffLocation,
                  subLocation: dropoffSubLocation,
                  isBold: isBold,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  final String title;
  final String location;
  final String subLocation;
  final bool isBold;

  const _LocationTile({
    required this.title,
    required this.location,
    this.subLocation = "",
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
            letterSpacing: .5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          location,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            fontFamily: "InterNew",
            color: AppTheme.black,
          ),
        ),
        if (!subLocation.isEmpty)
          Text(
            subLocation,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              fontFamily: "InterNew",
              color: Color(0xff6C665B),
            ),
          ),
      ],
    );
  }
}
