// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderDetail _$OrderDetailFromJson(Map<String, dynamic> json) => OrderDetail(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : Data.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$OrderDetailToJson(OrderDetail instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

Data _$DataFromJson(Map<String, dynamic> json) => Data(
      id: (json['id'] as num?)?.toInt(),
      restaurantId: json['restaurant_id'] as String?,
      userId: (json['user_id'] as num?)?.toInt(),
      paymentStatus: json['payment_status'] as String?,
      orderStatusId: (json['order_status_id'] as num?)?.toInt(),
      orderStatusTrack:
          Data._decodeOrderStatusTrack(json['order_status_track']),
      taxAmount: (json['tax_amount'] as num?)?.toInt(),
      kitchenChargeAmount: json['kitchen_charge_amount'] as String?,
      baseTotal: (json['base_total'] as num?)?.toInt(),
      subTotal: json['sub_total'] as String?,
      total: (json['total'] as num?)?.toDouble(),
      couponId: json['coupon_id'] as String?,
      couponAmount: json['coupon_amount'] as String?,
      couponCode: json['coupon_code'] as String?,
      deliveryFee: (json['delivery_fee'] as num?)?.toInt(),
      active: json['active'] as bool?,
      deliveryAddressText: json['delivery_address_text'] as String?,
      refundId: json['refund_id'],
      cfRefundId: json['cf_refund_id'],
      cancelOrderConfirm: json['cancel_order_confirm'] as String?,
      deliverySlot: json['delivery_slot'] as String?,
      foodOrders: (json['food_orders'] as List<dynamic>?)
          ?.map((e) => FoodOrder.fromJson(e as Map<String, dynamic>))
          .toList(),
      orderStatus: json['order_status'] == null
          ? null
          : OrderStatus.fromJson(json['order_status'] as Map<String, dynamic>),
      deliveryAddress: json['delivery_address'] == null
          ? null
          : DeliveryAddress.fromJson(
              json['delivery_address'] as Map<String, dynamic>),
      payment: json['payment'] == null
          ? null
          : Payment.fromJson(json['payment'] as Map<String, dynamic>),
      hint: json['hint'] as String?,
    );

Map<String, dynamic> _$DataToJson(Data instance) => <String, dynamic>{
      'id': instance.id,
      'restaurant_id': instance.restaurantId,
      'user_id': instance.userId,
      'payment_status': instance.paymentStatus,
      'order_status_id': instance.orderStatusId,
      'order_status_track':
          Data._encodeOrderStatusTrack(instance.orderStatusTrack),
      'tax_amount': instance.taxAmount,
      'kitchen_charge_amount': instance.kitchenChargeAmount,
      'base_total': instance.baseTotal,
      'sub_total': instance.subTotal,
      'total': instance.total,
      'coupon_id': instance.couponId,
      'coupon_amount': instance.couponAmount,
      'coupon_code': instance.couponCode,
      'delivery_fee': instance.deliveryFee,
      'active': instance.active,
      'delivery_address_text': instance.deliveryAddressText,
      'refund_id': instance.refundId,
      'cf_refund_id': instance.cfRefundId,
      'cancel_order_confirm': instance.cancelOrderConfirm,
      'delivery_slot': instance.deliverySlot,
      'food_orders': instance.foodOrders,
      'order_status': instance.orderStatus,
      'delivery_address': instance.deliveryAddress,
      'payment': instance.payment,
      'hint': instance.hint,
    };

DeliveryAddress _$DeliveryAddressFromJson(Map<String, dynamic> json) =>
    DeliveryAddress(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      addressConact: json['address_conact'] as String?,
      addressType: json['address_type'] as String?,
      flatNumber: json['flat_number'] as String?,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      isDefault: json['is_default'] as bool?,
      userId: (json['user_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DeliveryAddressToJson(DeliveryAddress instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address_conact': instance.addressConact,
      'address_type': instance.addressType,
      'flat_number': instance.flatNumber,
      'address': instance.address,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'is_default': instance.isDefault,
      'user_id': instance.userId,
    };

FoodOrder _$FoodOrderFromJson(Map<String, dynamic> json) => FoodOrder(
      id: (json['id'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt(),
      foodId: (json['food_id'] as num?)?.toInt(),
      orderId: (json['order_id'] as num?)?.toInt(),
      numberOfPersons: json['number_of_persons'] as String?,
      orderDate: json['order_date'] == null
          ? null
          : DateTime.parse(json['order_date'] as String),
      food: json['food'] == null
          ? null
          : Food.fromJson(json['food'] as Map<String, dynamic>),
      extras: json['extras'] as List<dynamic>?,
    );

Map<String, dynamic> _$FoodOrderToJson(FoodOrder instance) => <String, dynamic>{
      'id': instance.id,
      'price': instance.price,
      'quantity': instance.quantity,
      'food_id': instance.foodId,
      'order_id': instance.orderId,
      'number_of_persons': instance.numberOfPersons,
      'order_date': instance.orderDate?.toIso8601String(),
      'food': instance.food,
      'extras': instance.extras,
    };

Food _$FoodFromJson(Map<String, dynamic> json) => Food(
      id: (json['id'] as num?)?.toInt(),
      type: json['type'] as String?,
      name: json['name'] as String?,
      price: (json['price'] as num?)?.toInt(),
      discountPrice: json['discount_price'] as String?,
      description: json['description'] as String?,
      categoryId: json['category_id'] as String?,
      foodPreparationTime: json['food_preparation_time'] as String?,
      preorderPreprationTime: json['preorder_prepration_time'] as String?,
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
      'type': instance.type,
      'name': instance.name,
      'price': instance.price,
      'discount_price': instance.discountPrice,
      'description': instance.description,
      'category_id': instance.categoryId,
      'food_preparation_time': instance.foodPreparationTime,
      'preorder_prepration_time': instance.preorderPreprationTime,
      'is_signature_food': instance.isSignatureFood,
      'is_veg': instance.isVeg,
      'is_available': instance.isAvailable,
      'restaurant': instance.restaurant,
      'media': instance.media,
    };

Restaurant _$RestaurantFromJson(Map<String, dynamic> json) => Restaurant(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      deliveryFee: (json['delivery_fee'] as num?)?.toInt(),
      defaultTax: (json['default_tax'] as num?)?.toInt(),
      isOpen: json['is_open'] as String?,
      closed: json['closed'] as String?,
      preprationTime: json['prepration_time'] as String?,
      rate: json['rate'],
      media: (json['media'] as List<dynamic>?)
          ?.map((e) => Media.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RestaurantToJson(Restaurant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'delivery_fee': instance.deliveryFee,
      'default_tax': instance.defaultTax,
      'is_open': instance.isOpen,
      'closed': instance.closed,
      'prepration_time': instance.preprationTime,
      'rate': instance.rate,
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
    );

Map<String, dynamic> _$OrderStatusToJson(OrderStatus instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'priority': instance.priority,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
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
    };
