import 'package:json_annotation/json_annotation.dart';

part 'cart_model.g.dart';

// Cart model representing the API response for cart data
@JsonSerializable()
class Cart {
  final bool? success;
  final Data? data;
  final String? message;

  Cart({
    required this.success,
    required this.data,
    required this.message,
  });

  factory Cart.fromJson(Map<String, dynamic> json) => _$CartFromJson(json);
  Map<String, dynamic> toJson() => _$CartToJson(this);
}

// Data model containing cart items and delivery details
@JsonSerializable()
class Data {
  final List<Item> items;
  @JsonKey(name: 'delivery_address_text')
  final String? deliveryAddressText;
  @JsonKey(name: 'delivery_distance')
  final String? deliveryDistance;
  @JsonKey(name: 'address_type')
  final String? addressType;
  @JsonKey(name: 'delivery_address_id', defaultValue: "0")
  final String? deliveryAddressId;
  @JsonKey(name: 'actual_delivery_charge')
  final int? actualDeliveryCharge;
  @JsonKey(name: 'porter_delivery_charge')
  final double? porterDeliveryCharge;
  @JsonKey(name: 'delivery_charge')
  final double? deliveryCharge;
  final Coupon? coupon;
  @JsonKey(name: 'delivery_slots', defaultValue: [])
  final List<String> deliverySlots;
  @JsonKey(name: 'average_preparation_time')
  final dynamic averagePreparationTime;
  @JsonKey(name: 'is_hrs')
  final int? isHrs;

  @JsonKey(name: 'reward_summary')
  final RewardSummary? rewardSummary;

  Data(
      {this.rewardSummary,
      required this.items,
      required this.deliveryAddressText,
      required this.deliveryDistance,
      required this.addressType,
      required this.deliveryAddressId,
      required this.porterDeliveryCharge,
      required this.deliveryCharge,
      required this.coupon,
      required this.deliverySlots,
      required this.averagePreparationTime,
      required this.isHrs,
      required this.actualDeliveryCharge});

  factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);
  Map<String, dynamic> toJson() => _$DataToJson(this);
}

// Coupon model for discounts
@JsonSerializable()
class Coupon {
  @JsonKey(name: 'coupon_id')
  final int? couponId;
  @JsonKey(name: 'coupon_amount')
  final double? couponAmount;
  @JsonKey(name: 'coupon_code')
  final String? couponCode;

  Coupon({
    required this.couponId,
    required this.couponAmount,
    required this.couponCode,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) => _$CouponFromJson(json);
  Map<String, dynamic> toJson() => _$CouponToJson(this);
}

// Item model representing a single cart item
@JsonSerializable()
class Item {
  final int? id;
  @JsonKey(name: 'food_id')
  final int? foodId;
  @JsonKey(name: 'user_id')
  final int? userId;
  int? quantity; // Non-final to allow updates
  @JsonKey(name: 'food_category_type')
  final String? foodCategoryType;
  @JsonKey(name: 'day_duration')
  final String? dayDuration;
  final String? enjoy;
  @JsonKey(name: 'category_id')
  final String? categoryId;
  @JsonKey(
      name: 'created_at', fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? createdAt;
  @JsonKey(
      name: 'updated_at', fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? updatedAt;
  @JsonKey(name: 'custom_fields', defaultValue: [])
  final List<dynamic> customFields;
  final Food? food;
  @JsonKey(defaultValue: [])
  final List<dynamic> extras;

  Item({
    required this.id,
    required this.foodId,
    required this.userId,
    required this.quantity,
    required this.foodCategoryType,
    required this.dayDuration,
    required this.enjoy,
    required this.categoryId,
    required this.createdAt,
    required this.updatedAt,
    required this.customFields,
    required this.food,
    required this.extras,
  });

  factory Item.fromJson(Map<String, dynamic> json) => _$ItemFromJson(json);
  Map<String, dynamic> toJson() => _$ItemToJson(this);
}

// Food model containing food details
@JsonSerializable()
class Food {
  final int? id;
  final String? name;
  final double? price;
  final Restaurant? restaurant;
  final List<Media> media;

  Food({
    required this.id,
    required this.name,
    required this.price,
    required this.restaurant,
    required this.media,
  });

  factory Food.fromJson(Map<String, dynamic> json) => _$FoodFromJson(json);
  Map<String, dynamic> toJson() => _$FoodToJson(this);
}

// Media model for images
@JsonSerializable()
class Media {
  final int? id;
  final String? url;
  final String? thumb;
  final String? icon;

  Media({
    required this.id,
    required this.url,
    required this.thumb,
    required this.icon,
  });

  factory Media.fromJson(Map<String, dynamic> json) => _$MediaFromJson(json);
  Map<String, dynamic> toJson() => _$MediaToJson(this);
}

// Restaurant model for restaurant details
@JsonSerializable()
class Restaurant {
  final int? id;
  final String? name;
  @JsonKey(name: 'admin_commission')
  final double? adminCommission;
  @JsonKey(name: 'delivery_fee')
  final double? deliveryFee;
  @JsonKey(name: 'delivery_range')
  final double? deliveryRange;
  @JsonKey(name: 'default_tax')
  final double? defaultTax;
  final String? closed;
  @JsonKey(name: 'kitchen_charge')
  final double? kitchenCharge;
  @JsonKey(name: 'is_open')
  final String? isOpen;
  @JsonKey(name: 'is_veg')
  final String? isVeg;
  @JsonKey(name: 'custom_rate')
  final String? customRate;
  final String? rate;
  @JsonKey(name: 'custom_fields', defaultValue: [])
  final List<dynamic> customFields;
  final List<Media> media;

  Restaurant({
    required this.id,
    required this.name,
    required this.adminCommission,
    required this.deliveryFee,
    required this.deliveryRange,
    required this.defaultTax,
    required this.closed,
    required this.kitchenCharge,
    required this.isOpen,
    required this.isVeg,
    required this.customRate,
    required this.rate,
    required this.customFields,
    required this.media,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) =>
      _$RestaurantFromJson(json);
  Map<String, dynamic> toJson() => _$RestaurantToJson(this);
}

// Helper functions for DateTime serialization
DateTime? _dateTimeFromJson(String? date) => DateTime.tryParse(date ?? '');
String? _dateTimeToJson(DateTime? date) => date?.toIso8601String();

@JsonSerializable()
class RewardSummary {
  const RewardSummary(
      {this.isSystemEnabled,
      this.availablePoints,
      this.appliedPoints,
      this.rewardDiscountAmount,
      this.canRedeem,
      this.minOrderRequired,
      this.pointToInrRate});

  @JsonKey(name: 'is_system_enabled')
  final bool? isSystemEnabled;
  @JsonKey(name: 'available_points')
  final int? availablePoints;
  @JsonKey(name: 'applied_points')
  final int? appliedPoints;
  @JsonKey(name: 'reward_discount_amount')
  final double? rewardDiscountAmount;
  @JsonKey(name: 'can_redeem')
  final bool? canRedeem;
  @JsonKey(name: 'min_order_required')
  final double? minOrderRequired;
  @JsonKey(name: 'point_to_inr_rate')
  final double? pointToInrRate;

  factory RewardSummary.fromJson(Map<String, dynamic> json) =>
      _$RewardSummaryFromJson(json);
  Map<String, dynamic> toJson() => _$RewardSummaryToJson(this);
}
