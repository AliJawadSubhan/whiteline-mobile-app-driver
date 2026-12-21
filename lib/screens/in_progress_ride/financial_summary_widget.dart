import 'package:customerapp/main.dart';
import 'package:customerapp/widgets/vertical_dotted_line.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:customerapp/utils/app_theme.dart';

class FinancialSummaryWidget extends StatelessWidget {
  final String earnings;
  final String completedDate;
  final String completedTime;
  final String tripType;
  final String pickupLocation;
  final String pickupAddress;
  final String dropoffLocation;
  final String dropoffAddress;
  final VoidCallback? onBackToDashboard;

  const FinancialSummaryWidget({
    super.key,
    required this.earnings,
    required this.completedDate,
    required this.completedTime,
    required this.tripType,
    required this.pickupLocation,
    required this.pickupAddress,
    required this.dropoffLocation,
    required this.dropoffAddress,
    this.onBackToDashboard,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'trip_summary'.tr(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFamily: "InterNew",
                color: Colors.grey.shade700,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),

            if (!isWhitelineChauffeur) ...[
              _buildEarningsCard(),
              const SizedBox(height: 12),
            ],

            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    icon: "assets/icons/calendar_3.png",
                    label: 'completed_upper'.tr(),
                    value: '$completedDate $completedTime',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoCard(
                    icon: "assets/icons/briefcase_3.png",
                    label: 'trip_type_upper'.tr(),
                    value: tripType,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            _buildRouteCard(),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: onBackToDashboard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.home, color: AppTheme.black, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'back_to_dashboard'.tr(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontFamily: "InterNew",
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsCard() {
    return Container(
      height: 85,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100.withOpacity(0.7),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'your_earnings'.tr(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xff6B7280),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            earnings,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              fontFamily: "InterNew",
              color: AppTheme.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required String icon,
    required String label,
    required String value,
  }) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffE5E7EB), width: 1),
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
            width: 35,
            height: 35,
            decoration: const BoxDecoration(
              color: Color(0xffECF9DB),
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(9.0),
              child: Image.asset(icon, color: AppTheme.primaryDarkText),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: "InterNew",
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.black,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xffE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                const SizedBox(height: 6),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primary, width: 4.5),
                  ),
                ),
                Expanded(
                  child: SizedBox(
                    width: 20,
                    child: const Align(
                      alignment: Alignment.center,
                      child: VerticalDottedLine(showCenterDot: false),
                    ),
                  ),
                ),
                const Icon(
                  Icons.location_on,
                  color: AppTheme.primary,
                  size: 22,
                ),
                const SizedBox(height: 8),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LocationTile(
                    title: 'pickup_upper'.tr(),
                    location: pickupLocation,
                  ),
                  const SizedBox(height: 20),
                  _LocationTile(
                    title: 'dropoff_upper'.tr(),
                    location: dropoffLocation,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  final String title;
  final String location;

  const _LocationTile({required this.title, required this.location});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            fontFamily: "InterNew",
            color: Colors.grey.shade700,
            letterSpacing: .5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          location,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: "InterNew",
            color: AppTheme.black,
          ),
        ),
      ],
    );
  }
}
