// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'orderlist_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Orderlist _$OrderlistFromJson(Map<String, dynamic> json) => Orderlist(
      success: json['success'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => Datum.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$OrderlistToJson(Orderlist instance) => <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

Datum _$DatumFromJson(Map<String, dynamic> json) => Datum(
      id: (json['id'] as num?)?.toInt(),
      restaurantId: json['restaurant_id'] as String?,
      userId: (json['user_id'] as num?)?.toInt(),
      foodCategoryType: json['food_category_type'] as String?,
      orderStatusId: (json['order_status_id'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toDouble(),
      refundId: json['refund_id'],
      cfRefundId: json['cf_refund_id'],
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      payment: json['payment'] == null
          ? null
          : Payment.fromJson(json['payment'] as Map<String, dynamic>),
      foodOrders: (json['food_orders'] as List<dynamic>?)
          ?.map((e) => FoodOrder.fromJson(e as Map<String, dynamic>))
          .toList(),
      orderStatus: json['order_status'] == null
          ? null
          : OrderStatus.fromJson(json['order_status'] as Map<String, dynamic>),
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
    );

Map<String, dynamic> _$DatumToJson(Datum instance) => <String, dynamic>{
      'id': instance.id,
      'restaurant_id': instance.restaurantId,
      'user_id': instance.userId,
      'food_category_type': instance.foodCategoryType,
      'order_status_id': instance.orderStatusId,
      'total': instance.total,
      'refund_id': instance.refundId,
      'cf_refund_id': instance.cfRefundId,
      'created_at': instance.createdAt?.toIso8601String(),
      'payment': instance.payment,
      'food_orders': instance.foodOrders,
      'order_status': instance.orderStatus,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };

FoodOrder _$FoodOrderFromJson(Map<String, dynamic> json) => FoodOrder(
      id: (json['id'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt(),
      foodId: (json['food_id'] as num?)?.toInt(),
      food: json['food'] == null
          ? null
          : Food.fromJson(json['food'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FoodOrderToJson(FoodOrder instance) => <String, dynamic>{
      'id': instance.id,
      'price': instance.price,
      'quantity': instance.quantity,
      'food_id': instance.foodId,
      'food': instance.food,
    };

Food _$FoodFromJson(Map<String, dynamic> json) => Food(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toInt(),
      isSignatureFood: json['is_signature_food'] as String?,
      isVeg: json['is_veg'] as String?,
      isAvailable: json['is_available'] as String?,
      restaurant: json['restaurant'] == null
          ? null
          : Restaurant.fromJson(json['restaurant'] as Map<String, dynamic>),
      media: (json['media'] as List<dynamic>?)
          ?.map((e) => Media.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FoodToJson(Food instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'price': instance.price,
      'is_signature_food': instance.isSignatureFood,
      'is_veg': instance.isVeg,
      'is_available': instance.isAvailable,
      'restaurant': instance.restaurant,
      'media': instance.media,
    };

Media _$MediaFromJson(Map<String, dynamic> json) => Media(
      id: (json['id'] as num?)?.toInt(),
      url: json['url'] as String?,
    );

Map<String, dynamic> _$MediaToJson(Media instance) => <String, dynamic>{
      'id': instance.id,
      'url': instance.url,
    };

Restaurant _$RestaurantFromJson(Map<String, dynamic> json) => Restaurant(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      defaultTax: (json['default_tax'] as num?)?.toInt(),
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
      closed: json['closed'] as String?,
    );

Map<String, dynamic> _$RestaurantToJson(Restaurant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'default_tax': instance.defaultTax,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'closed': instance.closed,
    };

OrderStatus _$OrderStatusFromJson(Map<String, dynamic> json) => OrderStatus(
      id: (json['id'] as num?)?.toInt(),
      status: json['status'] as String?,
      priority: json['priority'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      customFields: json['custom_fields'] as List<dynamic>?,
    );

Map<String, dynamic> _$OrderStatusToJson(OrderStatus instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'priority': instance.priority,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'custom_fields': instance.customFields,
    };

Payment _$PaymentFromJson(Map<String, dynamic> json) => Payment(
      id: (json['id'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toDouble(),
      description: json['description'] as String?,
      userId: (json['user_id'] as num?)?.toInt(),
      status: json['status'] as String?,
      method: json['method'] as String?,
      payUsing: json['pay_using'] as String?,
      transactionId: json['transaction_id'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      customFields: json['custom_fields'] as List<dynamic>?,
    );

Map<String, dynamic> _$PaymentToJson(Payment instance) => <String, dynamic>{
      'id': instance.id,
      'price': instance.price,
      'description': instance.description,
      'user_id': instance.userId,
      'status': instance.status,
      'method': instance.method,
      'pay_using': instance.payUsing,
      'transaction_id': instance.transactionId,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'custom_fields': instance.customFields,
    };
