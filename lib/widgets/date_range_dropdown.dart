import 'package:customerapp/utils/app_theme.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class DateRangeDropdown extends StatelessWidget {
  final DateRangeFilter value;
  final ValueChanged<DateRangeFilter> onChanged;

  const DateRangeDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<DateRangeFilter>(
          // value: value,
          isExpanded: false,
          onChanged: (val) {
            if (val != null) onChanged(val);
          },

          items: DateRangeFilter.values.map((filter) {
            return DropdownItem<DateRangeFilter>(
              value: filter,
              child: Text(filter.label),
            );
          }).toList(),

          customButton: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppTheme.greyStart,
              ),
              const SizedBox(width: 8),
              Text(
                'Date Range',
                style: TextStyle(fontSize: 13, color: AppTheme.greyStart),
              ),
              const SizedBox(width: 6),
              Text(
                value.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 6),

              const Icon(Icons.keyboard_arrow_down),
              const SizedBox(width: 6),
            ],
          ),

          dropdownStyleData: DropdownStyleData(
            maxHeight: 300,
            offset: const Offset(0, 8),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}

enum DateRangeFilter {
  today,
  // yesterday,
  last7Days,
  thisMonth,
  thisYear,
  allTime,
}

extension DateRangeFilterExtension on DateRangeFilter {
  String get label {
    switch (this) {
      case DateRangeFilter.today:
        return 'Today';
      // case DateRangeFilter.yesterday:
      //   return 'Yesterday';
      case DateRangeFilter.last7Days:
        return 'Last 7 Days';
      case DateRangeFilter.thisMonth:
        return 'This Month';
      case DateRangeFilter.thisYear:
        return 'This Year';
      case DateRangeFilter.allTime:
        return 'All Time';
    }
  }
}
