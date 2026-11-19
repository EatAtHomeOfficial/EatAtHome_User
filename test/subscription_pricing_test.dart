import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_app/core/utils/subscription_pricing.dart';
import 'package:food_delivery_app/core/data/models/subscriptionDetail_model.dart';

DurationOption cycle(String label, {int? maxDays}) => DurationOption(
    id: 1,
    value: label,
    label: label,
    minDays: null,
    maxDays: maxDays,
    requiredWeekdays: null);

void main() {
  test('three day breakfast costs 30', () {
    final days = SubscriptionPricing.days(option: cycle('3 Days'));
    expect(
        SubscriptionPricing.deliveryFee(
            days: days, breakfast: 1, lunch: 0, dinner: 0),
        30);
  });
  test('weekly breakfast and lunch cost 140', () {
    final days = SubscriptionPricing.days(option: cycle('Weekly'));
    expect(
        SubscriptionPricing.deliveryFee(
            days: days, breakfast: 1, lunch: 1, dinner: 0),
        140);
  });
  test('monthly uses 30 days even if metadata says 31', () {
    final days =
        SubscriptionPricing.days(option: cycle('Monthly', maxDays: 31));
    expect(
        SubscriptionPricing.deliveryFee(
            days: days, breakfast: 1, lunch: 1, dinner: 1),
        900);
  });
  test('delivery fee includes every meal quantity', () {
    expect(
        SubscriptionPricing.deliveryFee(
            days: 3, breakfast: 2, lunch: 1, dinner: 0),
        90);
    expect(
        SubscriptionPricing.deliveryFee(
            days: 7, breakfast: 1, lunch: 1, dinner: 1),
        210);
    expect(
        SubscriptionPricing.deliveryFee(
            days: 7, breakfast: 0, lunch: 0, dinner: 0),
        0);
  });
  test('fallback date range counts service days only', () {
    expect(
        SubscriptionPricing.days(
            start: DateTime(2026, 9, 25),
            end: DateTime(2026, 9, 28),
            excludeWeekends: true),
        2);
  });
}
