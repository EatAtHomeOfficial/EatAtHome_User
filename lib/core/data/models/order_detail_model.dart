import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

part 'order_detail_model.g.dart';

@JsonSerializable()
class OrderDetail {
  OrderDetail({
    required this.success,
    required this.data,
    required this.message,
  });

  final bool? success;
  final Data? data;
  final String? message;

  factory OrderDetail.fromJson(Map<String, dynamic> json) =>
      _$OrderDetailFromJson(json);

  Map<String, dynamic> toJson() => _$OrderDetailToJson(this);
}

@JsonSerializable()
class Data {
  Data({
    required this.id,
    required this.restaurantId,
    required this.userId,
    required this.paymentStatus,
    required this.orderStatusId,
    required this.orderStatusTrack,
    required this.taxAmount,
    required this.kitchenChargeAmount,
    required this.baseTotal,
    required this.subTotal,
    required this.total,
    required this.couponId,
    required this.couponAmount,
    required this.couponCode,
    required this.deliveryFee,
    required this.active,
    required this.deliveryAddressText,
    required this.refundId,
    required this.cfRefundId,
    required this.cancelOrderConfirm,
    required this.deliverySlot,
    required this.foodOrders,
    required this.orderStatus,
    required this.deliveryAddress,
    required this.payment,
    required this.hint,
  });

  final int? id;

  @JsonKey(name: 'restaurant_id')
  final String? restaurantId;

  @JsonKey(name: 'user_id')
  final int? userId;

  @JsonKey(name: 'payment_status')
  final String? paymentStatus;

  @JsonKey(name: 'order_status_id')
  final int? orderStatusId;

  @JsonKey(
    name: 'order_status_track',
    fromJson: _decodeOrderStatusTrack,
    toJson: _encodeOrderStatusTrack,
  )
  final List<Map<String, dynamic>>? orderStatusTrack;

  @JsonKey(name: 'tax_amount')
  final int? taxAmount;

  @JsonKey(name: 'kitchen_charge_amount')
  final String? kitchenChargeAmount;

  @JsonKey(name: 'base_total')
  final int? baseTotal;

  @JsonKey(name: 'sub_total')
  final String? subTotal;
  final double? total;

  @JsonKey(name: 'coupon_id')
  final String? couponId;

  @JsonKey(name: 'coupon_amount')
  final String? couponAmount;

  @JsonKey(name: 'coupon_code')
  final String? couponCode;

  @JsonKey(name: 'delivery_fee')
  final int? deliveryFee;
  final bool? active;

  @JsonKey(name: 'delivery_address_text')
  final String? deliveryAddressText;

  @JsonKey(name: 'refund_id')
  final dynamic refundId;

  @JsonKey(name: 'cf_refund_id')
  final dynamic cfRefundId;

  @JsonKey(name: 'cancel_order_confirm')
  final String? cancelOrderConfirm;

  @JsonKey(name: 'delivery_slot')
  final String? deliverySlot;

  @JsonKey(name: 'food_orders')
  final List<FoodOrder>? foodOrders;

  @JsonKey(name: 'order_status')
  final OrderStatus? orderStatus;

  @JsonKey(name: 'delivery_address')
  final DeliveryAddress? deliveryAddress;
  final Payment? payment;
  @JsonKey(name: 'hint')
  final String? hint;

  factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

  Map<String, dynamic> toJson() => _$DataToJson(this);

  // 👇 Custom decoding function
  static List<Map<String, dynamic>>? _decodeOrderStatusTrack(dynamic value) {
    if (value == null) return null;
    try {
      final decoded = jsonDecode(value);
      if (decoded is List) {
        return decoded.cast<Map<String, dynamic>>();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // 👇 Custom encoding function
  static dynamic _encodeOrderStatusTrack(List<Map<String, dynamic>>? value) {
    if (value == null) return null;
    return jsonEncode(value);
  }
}

@JsonSerializable()
class DeliveryAddress {
  DeliveryAddress({
    required this.id,
    required this.name,
    required this.addressConact,
    required this.addressType,
    required this.flatNumber,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    required this.userId,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'address_conact')
  final String? addressConact;

  @JsonKey(name: 'address_type')
  final String? addressType;

  @JsonKey(name: 'flat_number')
  final String? flatNumber;
  final String? address;
  final double? latitude;
  final double? longitude;

  @JsonKey(name: 'is_default')
  final bool? isDefault;

  @JsonKey(name: 'user_id')
  final int? userId;

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) =>
      _$DeliveryAddressFromJson(json);

  Map<String, dynamic> toJson() => _$DeliveryAddressToJson(this);
}

@JsonSerializable()
class FoodOrder {
  FoodOrder({
    required this.id,
    required this.price,
    required this.quantity,
    required this.foodId,
    required this.orderId,
    required this.numberOfPersons,
    required this.orderDate,
    required this.food,
    required this.extras,
  });

  final int? id;
  final int? price;
  final int? quantity;

  @JsonKey(name: 'food_id')
  final int? foodId;

  @JsonKey(name: 'order_id')
  final int? orderId;

  @JsonKey(name: 'number_of_persons')
  final String? numberOfPersons;

  @JsonKey(name: 'order_date')
  final DateTime? orderDate;
  final Food? food;
  final List<dynamic>? extras;

  factory FoodOrder.fromJson(Map<String, dynamic> json) =>
      _$FoodOrderFromJson(json);

  Map<String, dynamic> toJson() => _$FoodOrderToJson(this);
}

@JsonSerializable()
class Food {
  Food({
    required this.id,
    required this.type,
    required this.name,
    required this.price,
    required this.discountPrice,
    required this.description,
    required this.categoryId,
    required this.foodPreparationTime,
    required this.preorderPreprationTime,
    required this.isSignatureFood,
    required this.isVeg,
    required this.isAvailable,
    required this.restaurant,
    required this.media,
  });

  final int? id;
  final String? type;
  final String? name;
  final int? price;

  @JsonKey(name: 'discount_price')
  final String? discountPrice;
  final String? description;

  @JsonKey(name: 'category_id')
  final String? categoryId;

  @JsonKey(name: 'food_preparation_time')
  final String? foodPreparationTime;

  @JsonKey(name: 'preorder_prepration_time')
  final String? preorderPreprationTime;

  @JsonKey(name: 'is_signature_food')
  final String? isSignatureFood;

  @JsonKey(name: 'is_veg')
  final String? isVeg;

  @JsonKey(name: 'is_available')
  final String? isAvailable;
  final Restaurant? restaurant;
  final List<Media>? media;

  factory Food.fromJson(Map<String, dynamic> json) => _$FoodFromJson(json);

  Map<String, dynamic> toJson() => _$FoodToJson(this);
}

@JsonSerializable()
class Restaurant {
  Restaurant({
    required this.id,
    required this.name,
    required this.deliveryFee,
    required this.defaultTax,
    required this.isOpen,
    required this.closed,
    required this.preprationTime,
    required this.rate,
    required this.media,
  });

  final int? id;
  final String? name;

  @JsonKey(name: 'delivery_fee')
  final int? deliveryFee;

  @JsonKey(name: 'default_tax')
  final int? defaultTax;

  @JsonKey(name: 'is_open')
  final String? isOpen;
  final String? closed;

  @JsonKey(name: 'prepration_time')
  final String? preprationTime;
  final dynamic rate;
  final List<Media>? media;

  factory Restaurant.fromJson(Map<String, dynamic> json) =>
      _$RestaurantFromJson(json);

  Map<String, dynamic> toJson() => _$RestaurantToJson(this);
}

@JsonSerializable()
class Media {
  Media({
    required this.id,
    required this.url,
  });

  final int? id;
  final String? url;

  factory Media.fromJson(Map<String, dynamic> json) => _$MediaFromJson(json);

  Map<String, dynamic> toJson() => _$MediaToJson(this);
}

@JsonSerializable()
class OrderStatus {
  OrderStatus({
    required this.id,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String? status;
  final String? priority;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  factory OrderStatus.fromJson(Map<String, dynamic> json) =>
      _$OrderStatusFromJson(json);

  Map<String, dynamic> toJson() => _$OrderStatusToJson(this);
}

@JsonSerializable()
class Payment {
  Payment({
    required this.id,
    required this.price,
    required this.description,
    required this.userId,
    required this.status,
    required this.method,
    required this.payUsing,
    required this.transactionId,
  });

  final int? id;
  final double? price;
  final String? description;

  @JsonKey(name: 'user_id')
  final int? userId;
  final String? status;
  final String? method;

  @JsonKey(name: 'pay_using')
  final String? payUsing;

  @JsonKey(name: 'transaction_id')
  final String? transactionId;

  factory Payment.fromJson(Map<String, dynamic> json) =>
      _$PaymentFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentToJson(this);
}
