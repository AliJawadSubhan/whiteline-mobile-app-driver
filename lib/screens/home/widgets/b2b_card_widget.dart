import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class B2BCorporateCard extends StatelessWidget {
  final String companyName;
  final String serviceType;
  final String schedule;
  final String pickupTime;
  final String contractDuration;
  final VoidCallback? onViewDetails;

  const B2BCorporateCard({
    super.key,
    required this.companyName,
    required this.serviceType,
    required this.schedule,
    required this.pickupTime,
    required this.contractDuration,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onViewDetails,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade100.withOpacity(0.9),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.business_center,
                    color: Color(0xffB3DD7C),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'active_contract'.tr(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          fontFamily: "Geist",
                          color: AppTheme.primaryDarkText,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        companyName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey.shade900,
                    size: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  flex: 2,
                  child: _buildInfoBlock('schedule'.tr(), schedule),
                ),
                Expanded(
                  flex: 3,
                  child: _buildInfoBlock(
                    'contract_duration'.tr(),
                    contractDuration,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: _buildInfoBlock('pickup_time_label'.tr(), pickupTime),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBlock(String label, String value) {
    return Container(
      height: 67,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xffF8F8F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontFamily: "Geist",
              color: AppTheme.greyText,
              fontWeight: FontWeight.w500,
            ),
          ),
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.black,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
