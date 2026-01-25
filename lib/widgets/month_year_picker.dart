import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';

class MonthYearPicker extends StatelessWidget {
  final String? month;
  final String? year;
  final ValueChanged<String?>? onMonthChanged;
  final ValueChanged<String?>? onYearChanged;
  final bool allowFuture;
  final bool allowPast;
  final String? startMonth; // For validation
  final String? startYear; // For validation
  final bool isEndDate; // To identify if this is end date picker

  const MonthYearPicker({
    this.month,
    this.year,
    this.onMonthChanged,
    this.onYearChanged,
    this.allowFuture = false,
    this.allowPast = true,
    this.startMonth,
    this.startYear,
    this.isEndDate = false,
  });

  @override
  Widget build(BuildContext context) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final currentYear = DateTime.now().year;
    final currentMonth = DateTime.now().month;

    // Generate years based on allowFuture and allowPast
    List<String> years;
    if (allowFuture && allowPast) {
      years = List.generate(90, (index) => (currentYear + 10 - index).toString());
    } else if (allowFuture && !allowPast) {
      years = List.generate(20, (index) => (currentYear + index).toString());
    } else if (!allowFuture && allowPast) {
      years = List.generate(80, (index) => (currentYear - index).toString());
    } else {
      years = [currentYear.toString()];
    }

    // Filter available months if this is end date picker
    List<String> availableMonths = [...months];
    if (isEndDate && startYear != null && year == startYear) {
      final startMonthIndex = startMonth != null ? months.indexOf(startMonth!) : -1;
      if (startMonthIndex != -1) {
        availableMonths = months.sublist(startMonthIndex);
      }
    }

    // Filter years for end date (must be >= start year)
    List<String> availableYears = [...years];
    if (isEndDate && startYear != null) {
      availableYears = years.where((y) => int.parse(y) >= int.parse(startYear!)).toList();
    }

    // Validate selected month is still available
    final validMonth = availableMonths.contains(month) ? month : null;

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border.all(color: AppColors.textPrimary),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                dropdownColor: AppColors.background, // 👈 MENU BACKGROUND
                style: const TextStyle(
                  color: AppColors.textPrimary, // 👈 SELECTED TEXT
                  fontSize: 14,
                ),
                value: validMonth,
                hint: Text('Month', style: AppTextStyles.bodySmall),
                isExpanded: true,
                items: availableMonths.map((m) {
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
              color: AppColors.background,
              border: Border.all(color: AppColors.textPrimary),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                dropdownColor: AppColors.background, // 👈 MENU BACKGROUND
                style: const TextStyle(
                  color: AppColors.textPrimary, // 👈 SELECTED TEXT
                  fontSize: 14,
                ),
                value: availableYears.contains(year) ? year : null,
                hint: Text('Year', style: AppTextStyles.bodySmall),
                isExpanded: true,
                items: availableYears.map((y) {
                  return DropdownMenuItem(value: y, child: Text(y));
                }).toList(),
                onChanged: (val) {
                  if (onYearChanged != null) {
                    onYearChanged!(val);

                    // Reset month if year changes and month is no longer valid
                    if (isEndDate && startYear != null && val == startYear) {
                      if (onMonthChanged != null && month != null) {
                        final months = [
                          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
                        ];
                        final startMonthIndex = startMonth != null ? months.indexOf(startMonth!) : -1;
                        final currentMonthIndex = months.indexOf(month!);

                        if (startMonthIndex != -1 && currentMonthIndex < startMonthIndex) {
                          onMonthChanged!(null);
                        }
                      }
                    }
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class YearDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?>? onChanged;
  final bool allowFuture;
  final bool allowPast;
  final String? startYear; // For validation
  final bool isEndYear; // To identify if this is end year picker

  const YearDropdown({
    this.value,
    this.onChanged,
    this.allowFuture = false,
    this.allowPast = true,
    this.startYear,
    this.isEndYear = false,
  });

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;

    // Generate years based on allowFuture and allowPast
    List<String> years;
    if (allowFuture && allowPast) {
      years = List.generate(90, (index) => (currentYear + 10 - index).toString());
    } else if (allowFuture && !allowPast) {
      years = List.generate(20, (index) => (currentYear + index).toString());
    } else if (!allowFuture && allowPast) {
      years = List.generate(80, (index) => (currentYear - index).toString());
    } else {
      years = [currentYear.toString()];
    }

    // Filter years for end year (must be >= start year)
    List<String> availableYears = [...years];
    if (isEndYear && startYear != null) {
      availableYears = years.where((y) => int.parse(y) >= int.parse(startYear!)).toList();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: availableYears.contains(value) ? value : null,
          dropdownColor: AppColors.background, // 👈 MENU BACKGROUND
          style: const TextStyle(
            color: AppColors.textPrimary, // 👈 SELECTED TEXT
            fontSize: 14,
          ),
          hint: Text(
            'YYYY',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
          ),
          isExpanded: true,
          items: availableYears.map((year) {
            return DropdownMenuItem(value: year, child: Text(year));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}






// import 'package:flutter/material.dart';
//
// import '../utils/colors.dart';
// import '../utils/text_styles.dart';
//
// class MonthYearPicker extends StatelessWidget {
//   final String? month;
//   final String? year;
//   final ValueChanged<String?>? onMonthChanged;
//   final ValueChanged<String?>? onYearChanged;
//   final bool allowFuture; // New parameter
//   final bool allowPast; // New parameter
//
//   const MonthYearPicker({
//     this.month,
//     this.year,
//     this.onMonthChanged,
//     this.onYearChanged,
//     this.allowFuture = false,
//     this.allowPast = true,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final months = [
//       'Jan',
//       'Feb',
//       'Mar',
//       'Apr',
//       'May',
//       'Jun',
//       'Jul',
//       'Aug',
//       'Sep',
//       'Oct',
//       'Nov',
//       'Dec'
//     ];
//     final currentYear = DateTime.now().year;
//
//     // Generate years based on allowFuture and allowPast
//     List<String> years;
//     if (allowFuture && allowPast) {
//       // Allow both past and future (e.g., education)
//       years = List.generate(90, (index) => (currentYear + 10 - index).toString());
//     } else if (allowFuture && !allowPast) {
//       // Only future (unlikely use case)
//       years = List.generate(20, (index) => (currentYear + index).toString());
//     } else if (!allowFuture && allowPast) {
//       // Only past (e.g., experience start/end dates)
//       years = List.generate(80, (index) => (currentYear - index).toString());
//     } else {
//       // Current year only
//       years = [currentYear.toString()];
//     }
//
//     return Row(
//       children: [
//         Expanded(
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               border: Border.all(color: AppColors.border),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: DropdownButtonHideUnderline(
//               child: DropdownButton<String>(
//                 value: months.contains(month) ? month : null,
//                 hint: Text('Month', style: AppTextStyles.bodySmall),
//                 isExpanded: true,
//                 items: months.map((m) {
//                   return DropdownMenuItem(
//                     value: m,
//                     child: Text(m),
//                   );
//                 }).toList(),
//                 onChanged: onMonthChanged,
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               border: Border.all(color: AppColors.border),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: DropdownButtonHideUnderline(
//               child: DropdownButton<String>(
//                 value: years.contains(year) ? year : null,
//                 hint: Text('Year', style: AppTextStyles.bodySmall),
//                 isExpanded: true,
//                 items: years.map((y) {
//                   return DropdownMenuItem(value: y, child: Text(y));
//                 }).toList(),
//                 onChanged: onYearChanged,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// // Deprecated: getMonthName is no longer needed as months are stored as Strings
// // String getMonthName(int? month) { ... }
//
// class YearDropdown extends StatelessWidget {
//   final String? value;
//   final ValueChanged<String?>? onChanged;
//   final bool allowFuture;
//   final bool allowPast;
//
//   const YearDropdown({
//     this.value,
//     this.onChanged,
//     this.allowFuture = false,
//     this.allowPast = true,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final currentYear = DateTime.now().year;
//
//     // Generate years based on allowFuture and allowPast
//     List<String> years;
//     if (allowFuture && allowPast) {
//       years = List.generate(90, (index) => (currentYear + 10 - index).toString());
//     } else if (allowFuture && !allowPast) {
//       years = List.generate(20, (index) => (currentYear + index).toString());
//     } else if (!allowFuture && allowPast) {
//       years = List.generate(80, (index) => (currentYear - index).toString());
//     } else {
//       years = [currentYear.toString()];
//     }
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border.all(color: AppColors.border),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: years.contains(value) ? value : null,
//           hint: Text('YYYY',
//               style: AppTextStyles.bodyMedium
//                   .copyWith(color: AppColors.textTertiary)),
//           isExpanded: true,
//           items: years.map((year) {
//             return DropdownMenuItem(value: year, child: Text(year));
//           }).toList(),
//           onChanged: onChanged,
//         ),
//       ),
//     );
//   }
// }
