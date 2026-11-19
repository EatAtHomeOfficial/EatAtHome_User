// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'couponList_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Coupon _$CouponFromJson(Map<String, dynamic> json) => Coupon(
      success: json['success'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => Datum.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$CouponToJson(Coupon instance) => <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

Datum _$DatumFromJson(Map<String, dynamic> json) => Datum(
      id: (json['id'] as num?)?.toInt(),
      code: json['code'] as String?,
      discount: (json['discount'] as num?)?.toInt(),
      discountType: json['discount_type'] as String?,
      description: json['description'] as String?,
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
      enabled: json['enabled'] as bool?,
      maxDiscount: (json['max_discount'] as num?)?.toInt(),
      minOrder: (json['min_order'] as num?)?.toInt(),
      couponFrom: json['coupon_from'] as String?,
      restaurantId: (json['restaurant_id'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      customFields: json['custom_fields'] as List<dynamic>?,
      isApplied: json['is_applied'] as bool? ?? false,
    );

Map<String, dynamic> _$DatumToJson(Datum instance) => <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'discount': instance.discount,
      'discount_type': instance.discountType,
      'description': instance.description,
      'expires_at': instance.expiresAt?.toIso8601String(),
      'enabled': instance.enabled,
      'max_discount': instance.maxDiscount,
      'min_order': instance.minOrder,
      'coupon_from': instance.couponFrom,
      'restaurant_id': instance.restaurantId,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'custom_fields': instance.customFields,
      'is_applied': instance.isApplied,
    };
