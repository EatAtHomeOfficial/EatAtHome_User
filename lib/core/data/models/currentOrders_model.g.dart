// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currentOrders_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CurrentOrderStatus _$CurrentOrderStatusFromJson(Map<String, dynamic> json) =>
    CurrentOrderStatus(
      success: json['success'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => Datum.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$CurrentOrderStatusToJson(CurrentOrderStatus instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

Datum _$DatumFromJson(Map<String, dynamic> json) => Datum(
      id: (json['id'] as num?)?.toInt(),
      restaurantId: json['restaurant_id'] as String?,
      userId: (json['user_id'] as num?)?.toInt(),
      foodCategoryType: json['food_category_type'] as String?,
      paymentStatus: json['payment_status'] as String?,
      orderStatusId: (json['order_status_id'] as num?)?.toInt(),
      orderStatusTrack: json['order_status_track'] as String?,
      total: (json['total'] as num?)?.toDouble(),
      deliveryAddressId: (json['delivery_address_id'] as num?)?.toInt(),
      deliveryAddressText: json['delivery_address_text'] as String?,
      deliveryLatitude: json['delivery_latitude'] as String?,
      deliveryLongitude: json['delivery_longitude'] as String?,
      paymentId: (json['payment_id'] as num?)?.toInt(),
      deliveryDinein: (json['delivery_dinein'] as num?)?.toInt(),
      customPaymentId: json['custom_payment_id'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$DatumToJson(Datum instance) => <String, dynamic>{
      'id': instance.id,
      'restaurant_id': instance.restaurantId,
      'user_id': instance.userId,
      'food_category_type': instance.foodCategoryType,
      'payment_status': instance.paymentStatus,
      'order_status_id': instance.orderStatusId,
      'order_status_track': instance.orderStatusTrack,
      'total': instance.total,
      'delivery_address_id': instance.deliveryAddressId,
      'delivery_address_text': instance.deliveryAddressText,
      'delivery_latitude': instance.deliveryLatitude,
      'delivery_longitude': instance.deliveryLongitude,
      'payment_id': instance.paymentId,
      'delivery_dinein': instance.deliveryDinein,
      'custom_payment_id': instance.customPaymentId,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
