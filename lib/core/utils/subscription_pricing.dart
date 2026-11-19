import '../data/models/subscriptionDetail_model.dart';
import '../data/models/subscriptionPending_model.dart';

/// Delivery fees are charged per portion, per service day.
class SubscriptionPricing {
  static int days(
      {DurationOption? option,
      DateTime? start,
      DateTime? end,
      bool excludeWeekends = false}) {
    final cycle = '${option?.label ?? ''} ${option?.value ?? ''}'.toLowerCase();
    if (cycle.contains('month')) return 30;
    if (cycle.contains('week')) return 7;
    if (option?.maxDays != null && option!.maxDays! > 0) return option.maxDays!;
    if (cycle.contains('day')) {
      final numbers =
          RegExp(r'\d+').allMatches(cycle).map((m) => int.parse(m.group(0)!));
      final positive = numbers.where((n) => n > 0).toList();
      if (positive.isNotEmpty) return positive.first;
    }
    if (start == null || end == null || end.isBefore(start)) return 0;
    var count = 0;
    for (var date = DateTime.utc(start.year, start.month, start.day);
        !date.isAfter(DateTime.utc(end.year, end.month, end.day));
        date = date.add(const Duration(days: 1))) {
      if (!excludeWeekends || date.weekday <= DateTime.friday) count++;
    }
    return count;
  }

  static double deliveryFee(
      {required int days,
      required int breakfast,
      required int lunch,
      required int dinner}) {
    final deliveriesPerDay = breakfast + lunch + dinner;
    return days * deliveriesPerDay * 10.0;
  }

  static double forSubscription(
      SubscriptionPendingData sub, List<DurationOption> options) {
    DurationOption? option;
    for (final candidate in options) {
      if (candidate.id?.toString() == sub.durationOptionId) {
        option = candidate;
        break;
      }
    }
    return deliveryFee(
      days: days(
          option: option,
          start: DateTime.tryParse(sub.startDate ?? ''),
          end: DateTime.tryParse(sub.endDate ?? ''),
          excludeWeekends: sub.isExcludeSaturdaySunday == '1'),
      breakfast: int.tryParse(sub.breakfastQuantity ?? '') ?? 0,
      lunch: int.tryParse(sub.lunchQuantity ?? '') ?? 0,
      dinner: int.tryParse(sub.dinnerQuantity ?? '') ?? 0,
    );
  }
}
