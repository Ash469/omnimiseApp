import 'package:flutter/material.dart';

import '../utils/colors.dart';
import '../utils/text_styles.dart';

class MonthYearPicker extends StatelessWidget {
  final String? month;
  final String? year;
  final ValueChanged<String?>? onMonthChanged;
  final ValueChanged<String?>? onYearChanged;

  const MonthYearPicker({
    this.month,
    this.year,
    this.onMonthChanged,
    this.onYearChanged,
  });

  @override
  Widget build(BuildContext context) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final currentYear = DateTime.now().year;
    final years =
        List.generate(80, (index) => (currentYear + 10 - index).toString());

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: months.contains(month) ? month : null,
                hint: Text('Month', style: AppTextStyles.bodySmall),
                isExpanded: true,
                items: months.map((m) {
                  return DropdownMenuItem(
                    value: m,
                    child: Text(m),
                  );
                }).toList(),
                onChanged: onMonthChanged,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: years.contains(year) ? year : null,
                hint: Text('Year', style: AppTextStyles.bodySmall),
                isExpanded: true,
                items: years.map((y) {
                  return DropdownMenuItem(value: y, child: Text(y));
                }).toList(),
                onChanged: onYearChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Deprecated: getMonthName is no longer needed as months are stored as Strings
// String getMonthName(int? month) { ... }

class YearDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?>? onChanged;

  const YearDropdown({this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final years =
        List.generate(80, (index) => (currentYear + 10 - index).toString());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: years.contains(value) ? value : null,
          hint: Text('YYYY',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textTertiary)),
          isExpanded: true,
          items: years.map((year) {
            return DropdownMenuItem(value: year, child: Text(year));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
