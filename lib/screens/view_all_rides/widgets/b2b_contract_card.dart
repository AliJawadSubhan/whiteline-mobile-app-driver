import 'package:customerapp/models/b2b_contract.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/widgets/pickup_dropoff_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class B2BContractCard extends StatelessWidget {
  final B2BContract contract;
  final VoidCallback? onViewDetails;

  const B2BContractCard({
    super.key,
    required this.contract,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onViewDetails,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsetsDirectional.only(start: 3.5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.primary, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade100.withOpacity(0.5),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Company Header ───────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.business_center,
                      color: AppTheme.primaryDark,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contract.companyName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            fontFamily: "InterNew",
                            color: AppTheme.black,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: contract.isEnded
                                ? const Color(0xffFF383C)
                                : const Color(0xffF69B4A),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            contract.isEnded
                                ? 'contract_ended_upper'.tr()
                                : 'contract_status_active'.tr(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              fontFamily: "InterNew",
                              color: AppTheme.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_forward,
                      color: Colors.grey.shade900,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ─── Schedule Row ─────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.bgGrey,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Image.asset(
                        "assets/icons/calendar_filled.png",
                        width: 17,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'schedule_label'.tr(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.greyDark,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        contract.schedule,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Divider(),

              // ─── End Date Row ─────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      padding: const EdgeInsets.all(4),
                      child: Image.asset(
                        "assets/icons/calendar_filled.png",
                        width: 17,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'ends_on_label'.tr(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        contract.endDate,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              const SizedBox(height: 16),

              // ─── Route Info ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8.0),
                child: PickupDropoffWidget(
                  pickupLocation: contract.pickup,
                  dropoffLocation: contract.dropoff,
                ),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}
