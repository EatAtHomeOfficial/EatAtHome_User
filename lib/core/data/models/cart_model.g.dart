// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Cart _$CartFromJson(Map<String, dynamic> json) => Cart(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : Data.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$CartToJson(Cart instance) => <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

Data _$DataFromJson(Map<String, dynamic> json) => Data(
      rewardSummary: json['reward_summary'] == null
          ? null
          : RewardSummary.fromJson(
              json['reward_summary'] as Map<String, dynamic>),
      items: (json['items'] as List<dynamic>)
          .map((e) => Item.fromJson(e as Map<String, dynamic>))
          .toList(),
      deliveryAddressText: json['delivery_address_text'] as String?,
      deliveryDistance: json['delivery_distance'] as String?,
      addressType: json['address_type'] as String?,
      deliveryAddressId: json['delivery_address_id'] as String? ?? '0',
      porterDeliveryCharge:
          (json['porter_delivery_charge'] as num?)?.toDouble(),
      deliveryCharge: (json['delivery_charge'] as num?)?.toDouble(),
      coupon: json['coupon'] == null
          ? null
          : Coupon.fromJson(json['coupon'] as Map<String, dynamic>),
      deliverySlots: (json['delivery_slots'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      averagePreparationTime: json['average_preparation_time'],
      isHrs: (json['is_hrs'] as num?)?.toInt(),
      actualDeliveryCharge: (json['actual_delivery_charge'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DataToJson(Data instance) => <String, dynamic>{
      'items': instance.items,
      'delivery_address_text': instance.deliveryAddressText,
      'delivery_distance': instance.deliveryDistance,
      'address_type': instance.addressType,
      'delivery_address_id': instance.deliveryAddressId,
      'actual_delivery_charge': instance.actualDeliveryCharge,
      'porter_delivery_charge': instance.porterDeliveryCharge,
      'delivery_charge': instance.deliveryCharge,
      'coupon': instance.coupon,
      'delivery_slots': instance.deliverySlots,
      'average_preparation_time': instance.averagePreparationTime,
      'is_hrs': instance.isHrs,
      'reward_summary': instance.rewardSummary,
    };

Coupon _$CouponFromJson(Map<String, dynamic> json) => Coupon(
      couponId: (json['coupon_id'] as num?)?.toInt(),
      couponAmount: (json['coupon_amount'] as num?)?.toDouble(),
      couponCode: json['coupon_code'] as String?,
    );

Map<String, dynamic> _$CouponToJson(Coupon instance) => <String, dynamic>{
      'coupon_id': instance.couponId,
      'coupon_amount': instance.couponAmount,
      'coupon_code': instance.couponCode,
    };

Item _$ItemFromJson(Map<String, dynamic> json) => Item(
      id: (json['id'] as num?)?.toInt(),
      foodId: (json['food_id'] as num?)?.toInt(),
      userId: (json['user_id'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt(),
      foodCategoryType: json['food_category_type'] as String?,
      dayDuration: json['day_duration'] as String?,
      enjoy: json['enjoy'] as String?,
      categoryId: json['category_id'] as String?,
      createdAt: _dateTimeFromJson(json['created_at'] as String?),
      updatedAt: _dateTimeFromJson(json['updated_at'] as String?),
      customFields: json['custom_fields'] as List<dynamic>? ?? [],
      food: json['food'] == null
          ? null
          : Food.fromJson(json['food'] as Map<String, dynamic>),
      extras: json['extras'] as List<dynamic>? ?? [],
    );

Map<String, dynamic> _$ItemToJson(Item instance) => <String, dynamic>{
      'id': instance.id,
      'food_id': instance.foodId,
      'user_id': instance.userId,
      'quantity': instance.quantity,
      'food_category_type': instance.foodCategoryType,
      'day_duration': instance.dayDuration,
      'enjoy': instance.enjoy,
      'category_id': instance.categoryId,
      'created_at': _dateTimeToJson(instance.createdAt),
      'updated_at': _dateTimeToJson(instance.updatedAt),
      'custom_fields': instance.customFields,
      'food': instance.food,
      'extras': instance.extras,
    };

Food _$FoodFromJson(Map<String, dynamic> json) => Food(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      restaurant: json['restaurant'] == null
          ? null
          : Restaurant.fromJson(json['restaurant'] as Map<String, dynamic>),
      media: (json['media'] as List<dynamic>)
          .map((e) => Media.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FoodToJson(Food instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'price': instance.price,
      'restaurant': instance.restaurant,
      'media': instance.media,
    };

Media _$MediaFromJson(Map<String, dynamic> json) => Media(
      id: (json['id'] as num?)?.toInt(),
      url: json['url'] as String?,
      thumb: json['thumb'] as String?,
      icon: json['icon'] as String?,
    );

Map<String, dynamic> _$MediaToJson(Media instance) => <String, dynamic>{
      'id': instance.id,
      'url': instance.url,
      'thumb': instance.thumb,
      'icon': instance.icon,
    };

Restaurant _$RestaurantFromJson(Map<String, dynamic> json) => Restaurant(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      adminCommission: (json['admin_commission'] as num?)?.toDouble(),
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble(),
      deliveryRange: (json['delivery_range'] as num?)?.toDouble(),
      defaultTax: (json['default_tax'] as num?)?.toDouble(),
      closed: json['closed'] as String?,
      kitchenCharge: (json['kitchen_charge'] as num?)?.toDouble(),
      isOpen: json['is_open'] as String?,
      isVeg: json['is_veg'] as String?,
      customRate: json['custom_rate'] as String?,
      rate: json['rate'] as String?,
      customFields: json['custom_fields'] as List<dynamic>? ?? [],
      media: (json['media'] as List<dynamic>)
          .map((e) => Media.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RestaurantToJson(Restaurant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'admin_commission': instance.adminCommission,
      'delivery_fee': instance.deliveryFee,
      'delivery_range': instance.deliveryRange,
      'default_tax': instance.defaultTax,
      'closed': instance.closed,
      'kitchen_charge': instance.kitchenCharge,
      'is_open': instance.isOpen,
      'is_veg': instance.isVeg,
      'custom_rate': instance.customRate,
      'rate': instance.rate,
      'custom_fields': instance.customFields,
      'media': instance.media,
    };

RewardSummary _$RewardSummaryFromJson(Map<String, dynamic> json) =>
    RewardSummary(
      isSystemEnabled: json['is_system_enabled'] as bool?,
      availablePoints: (json['available_points'] as num?)?.toInt(),
      appliedPoints: (json['applied_points'] as num?)?.toInt(),
      rewardDiscountAmount:
          (json['reward_discount_amount'] as num?)?.toDouble(),
      canRedeem: json['can_redeem'] as bool?,
      minOrderRequired: (json['min_order_required'] as num?)?.toDouble(),
      pointToInrRate: (json['point_to_inr_rate'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$RewardSummaryToJson(RewardSummary instance) =>
    <String, dynamic>{
      'is_system_enabled': instance.isSystemEnabled,
      'available_points': instance.availablePoints,
      'applied_points': instance.appliedPoints,
      'reward_discount_amount': instance.rewardDiscountAmount,
      'can_redeem': instance.canRedeem,
      'min_order_required': instance.minOrderRequired,
      'point_to_inr_rate': instance.pointToInrRate,
    };
