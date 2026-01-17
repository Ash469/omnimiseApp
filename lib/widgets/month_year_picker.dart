import 'package:flutter/material.dart';

import '../utils/colors.dart';
import '../utils/text_styles.dart';


class MonthYearPicker extends StatelessWidget {
  final int? month;
  final int? year;
  final ValueChanged<int?>? onMonthChanged;
  final ValueChanged<int?>? onYearChanged;

  const MonthYearPicker({
    this.month,
    this.year,
    this.onMonthChanged,
    this.onYearChanged,
  });

  @override
  Widget build(BuildContext context) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final currentYear = DateTime.now().year;
    final years = List.generate(80, (index) => currentYear + 10 - index);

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
              child: DropdownButton<int>(
                value: month,
                hint: Text('Month', style: AppTextStyles.bodySmall),
                isExpanded: true,
                items: List.generate(12, (index) {
                  return DropdownMenuItem(
                    value: index + 1,
                    child: Text(months[index]),
                  );
                }),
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
              child: DropdownButton<int>(
                value: year,
                hint: Text('Year', style: AppTextStyles.bodySmall),
                isExpanded: true,
                items: years.map((y) {
                  return DropdownMenuItem(value: y, child: Text(y.toString()));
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


String getMonthName(int? month) {
  if (month == null) return '';
  const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return months[month];
}

class YearDropdown extends StatelessWidget {
  final int? value;
  final ValueChanged<int?>? onChanged;

  const YearDropdown({this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final years = List.generate(80, (index) => currentYear + 10 - index);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          hint: Text('YYYY',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textTertiary)),
          isExpanded: true,
          items: years.map((year) {
            return DropdownMenuItem(value: year, child: Text(year.toString()));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}