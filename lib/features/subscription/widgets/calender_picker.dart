// import 'package:flutter/material.dart';
// import 'package:table_calendar/table_calendar.dart';
// import 'package:get/get.dart';

// import '../../../core/controllers/subscription_controller.dart';

// class CustomCalendarPicker extends StatefulWidget {
//   final SubscriptionController controller;

//   const CustomCalendarPicker({required this.controller, Key? key}) : super(key: key);

//   @override
//   State<CustomCalendarPicker> createState() => _CustomCalendarPickerState();
// }

// class _CustomCalendarPickerState extends State<CustomCalendarPicker> {
//   DateTime? selectedStart;
//   DateTime? selectedEnd;
//   DateTime focusedDay = DateTime.now();

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 50,
//             height: 5,
//             decoration: BoxDecoration(
//                 color: Colors.grey[400],
//                 borderRadius: BorderRadius.circular(10)),
//           ),
//           const SizedBox(height: 20),

//           Text("Select Start Date",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

//           const SizedBox(height: 10),

//           TableCalendar(
//             firstDay: DateTime.now().add(const Duration(days: 1)),
//             lastDay: DateTime.now().add(const Duration(days: 365)),
//             focusedDay: focusedDay,
//             headerStyle:
//                 const HeaderStyle(formatButtonVisible: false, titleCentered: true),

//             // 🟧 Highlights start → end date
//             rangeStartDay: selectedStart,
//             rangeEndDay: selectedEnd,
//             rangeSelectionMode: RangeSelectionMode.enforced,

//             selectedDayPredicate: (day) => selectedStart != null && isSameDay(selectedStart, day),

//             onDaySelected: (selectedDay, _) {
//               final ctrl = widget.controller;

//               setState(() {
//                 selectedStart = selectedDay;

//                 // Auto calculate end date based on plan
//                 selectedEnd = ctrl.calculateEndDate(selectedDay);
//               });
//             },
//           ),

//           const SizedBox(height: 20),

//           ElevatedButton(
//             onPressed: selectedStart == null
//                 ? null
//                 : () {
//                     widget.controller.selectedDateRange.value = DateTimeRange(
//                       start: selectedStart!,
//                       end: selectedEnd!,
//                     );
//                     Navigator.pop(context);
//                   },
//             child: const Text("OK"),
//           ),

//           const SizedBox(height: 20),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/controllers/subscription_controller.dart';

class CustomCalendarPicker extends StatefulWidget {
  final SubscriptionController controller;

  const CustomCalendarPicker({required this.controller, Key? key})
      : super(key: key);

  @override
  State<CustomCalendarPicker> createState() => _CustomCalendarPickerState();
}

class _CustomCalendarPickerState extends State<CustomCalendarPicker> {
  DateTime? selectedStart;
  DateTime? selectedEnd;

  // ⭐ FIX: focus day MUST be inside range (avoid assertion failure)
  DateTime focusedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Initialize with existing date range from controller if available
    final existingRange = widget.controller.selectedDateRange.value;
    if (existingRange != null) {
      selectedStart = existingRange.start;
      selectedEnd = existingRange.end;
      focusedDay = existingRange.start;
    } else {
      // If no range exists, start from tomorrow
      final today = DateTime.now();
      final tomorrow = today.add(const Duration(days: 1));
      final tomorrowDate =
          DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
      selectedStart = tomorrowDate;
      selectedEnd =
          widget.controller.calculateEndDateForCustomCalendar(tomorrowDate);
      focusedDay = tomorrowDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    final tomorrowDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.50,
      builder: (_, scrollController) {
        return SingleChildScrollView(
          controller: scrollController, // ⭐ FIX: prevents overflow
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  "Select Subscription Dates",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                // ⭐ FIX: TableCalendar safe range
                TableCalendar(
                  firstDay:
                      tomorrowDate, // Only allow future dates (from tomorrow)
                  lastDay: DateTime.utc(today.year + 5, 12, 31), // ⭐ FIX
                  focusedDay: focusedDay, // ⭐ FIX

                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),

                  rangeStartDay: selectedStart,
                  rangeEndDay: selectedEnd,
                  rangeSelectionMode: RangeSelectionMode.enforced,

                  // Only allow future dates (from tomorrow onwards)
                  enabledDayPredicate: (day) {
                    final dayOnly = DateTime(day.year, day.month, day.day);
                    return dayOnly.isAtSameMomentAs(tomorrowDate) ||
                        dayOnly.isAfter(tomorrowDate);
                  },

                  selectedDayPredicate: (day) =>
                      selectedStart != null && isSameDay(selectedStart, day),

                  onDaySelected: (selectedDay, _) {
                    final ctrl = widget.controller;

                    // Ensure only future dates can be selected
                    final dayOnly = DateTime(
                        selectedDay.year, selectedDay.month, selectedDay.day);

                    if (dayOnly.isBefore(tomorrowDate)) {
                      return; // Don't allow past dates
                    }

                    setState(() {
                      selectedStart = selectedDay;

                      // ⭐ FIX: uses controller method
                      selectedEnd =
                          ctrl.calculateEndDateForCustomCalendar(selectedDay);

                      focusedDay = selectedDay;
                    });
                  },
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: selectedStart == null
                      ? null
                      : () {
                          widget.controller.selectedDateRange.value =
                              DateTimeRange(
                            start: selectedStart!,
                            end: selectedEnd!,
                          );
                          Navigator.pop(context);
                        },
                  child: const Text("Confirm"),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
