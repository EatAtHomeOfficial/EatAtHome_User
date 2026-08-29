import 'package:json_annotation/json_annotation.dart';

part 'currentOrders_model.g.dart';

@JsonSerializable()
class CurrentOrderStatus {
  CurrentOrderStatus({
    required this.success,
    required this.data,
    required this.message,
  });

  final bool? success;
  final List<Datum>? data;
  final String? message;

  factory CurrentOrderStatus.fromJson(Map<String, dynamic> json) =>
      _$CurrentOrderStatusFromJson(json);

  Map<String, dynamic> toJson() => _$CurrentOrderStatusToJson(this);
}

@JsonSerializable()
class Datum {
  Datum({
    required this.id,
    required this.restaurantId,
    required this.userId,
    required this.foodCategoryType,
    required this.paymentStatus,
    required this.orderStatusId,
    required this.orderStatusTrack,
    required this.total,
    required this.deliveryAddressId,
    required this.deliveryAddressText,
    required this.deliveryLatitude,
    required this.deliveryLongitude,
    required this.paymentId,
    required this.deliveryDinein,
    required this.customPaymentId,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;

  @JsonKey(name: 'restaurant_id')
  final String? restaurantId;

  @JsonKey(name: 'user_id')
  final int? userId;

  @JsonKey(name: 'food_category_type')
  final String? foodCategoryType;

  @JsonKey(name: 'payment_status')
  final String? paymentStatus;

  @JsonKey(name: 'order_status_id')
  final int? orderStatusId;

  @JsonKey(name: 'order_status_track')
  final String? orderStatusTrack;
  final double? total;

  @JsonKey(name: 'delivery_address_id')
  final int? deliveryAddressId;

  @JsonKey(name: 'delivery_address_text')
  final String? deliveryAddressText;

  @JsonKey(name: 'delivery_latitude')
  final String? deliveryLatitude;

  @JsonKey(name: 'delivery_longitude')
  final String? deliveryLongitude;

  @JsonKey(name: 'payment_id')
  final int? paymentId;

  @JsonKey(name: 'delivery_dinein')
  final int? deliveryDinein;

  @JsonKey(name: 'custom_payment_id')
  final String? customPaymentId;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  factory Datum.fromJson(Map<String, dynamic> json) => _$DatumFromJson(json);

  Map<String, dynamic> toJson() => _$DatumToJson(this);
}
