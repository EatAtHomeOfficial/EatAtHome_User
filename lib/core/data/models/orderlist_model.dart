import 'package:json_annotation/json_annotation.dart';

part 'orderlist_model.g.dart';

@JsonSerializable()
class Orderlist {
    Orderlist({
        required this.success,
        required this.data,
        required this.message,
    });

    final bool? success;
    final List<Datum>? data;
    final String? message;

    factory Orderlist.fromJson(Map<String, dynamic> json) => _$OrderlistFromJson(json);

    Map<String, dynamic> toJson() => _$OrderlistToJson(this);

}

@JsonSerializable()
class Datum {
    Datum({
        required this.id,
        required this.restaurantId,
        required this.userId,
        required this.foodCategoryType,
        required this.orderStatusId,
        required this.total,
        required this.refundId,
        required this.cfRefundId,
        required this.createdAt,
        required this.payment,
        required this.foodOrders,
        required this.orderStatus,
        required this.latitude,
        required this.longitude,
    });

    final int? id;

    @JsonKey(name: 'restaurant_id') 
    final String? restaurantId;

    @JsonKey(name: 'user_id') 
    final int? userId;

    @JsonKey(name: 'food_category_type') 
    final String? foodCategoryType;

    @JsonKey(name: 'order_status_id') 
    final int? orderStatusId;
    final double? total;

    @JsonKey(name: 'refund_id') 
    final dynamic refundId;

    @JsonKey(name: 'cf_refund_id') 
    final dynamic cfRefundId;

    @JsonKey(name: 'created_at') 
    final DateTime? createdAt;
    final Payment? payment;

    @JsonKey(name: 'food_orders') 
    final List<FoodOrder>? foodOrders;

    @JsonKey(name: 'order_status') 
    final OrderStatus? orderStatus;
    final String? latitude;
    final String? longitude;

    factory Datum.fromJson(Map<String, dynamic> json) => _$DatumFromJson(json);

    Map<String, dynamic> toJson() => _$DatumToJson(this);

}

@JsonSerializable()
class FoodOrder {
    FoodOrder({
        required this.id,
        required this.price,
        required this.quantity,
        required this.foodId,
        required this.food,
    });

    final int? id;
    final int? price;
    final int? quantity;

    @JsonKey(name: 'food_id') 
    final int? foodId;
    final Food? food;

    factory FoodOrder.fromJson(Map<String, dynamic> json) => _$FoodOrderFromJson(json);

    Map<String, dynamic> toJson() => _$FoodOrderToJson(this);

}

@JsonSerializable()
class Food {
    Food({
        required this.id,
        required this.name,
        required this.description,
         required this.price,
        required this.isSignatureFood,
        required this.isVeg,
        required this.isAvailable,
        required this.restaurant,
        required this.media,
    });

    final int? id;
    final String? name;
    final String? description;
     final int? price;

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
class Restaurant {
    Restaurant({
        required this.id,
        required this.name,
        required this.defaultTax,
        required this.latitude,
        required this.longitude,
        required this.closed,
    });

    final int? id;
    final String? name;

    @JsonKey(name: 'default_tax') 
    final int? defaultTax;
    final String? latitude;
    final String? longitude;
    final String? closed;

    factory Restaurant.fromJson(Map<String, dynamic> json) => _$RestaurantFromJson(json);

    Map<String, dynamic> toJson() => _$RestaurantToJson(this);

}

@JsonSerializable()
class OrderStatus {
    OrderStatus({
        required this.id,
        required this.status,
        required this.priority,
        required this.createdAt,
        required this.updatedAt,
        required this.customFields,
    });

    final int? id;
    final String? status;
    final String? priority;

    @JsonKey(name: 'created_at') 
    final DateTime? createdAt;

    @JsonKey(name: 'updated_at') 
    final DateTime? updatedAt;

    @JsonKey(name: 'custom_fields') 
    final List<dynamic>? customFields;

    factory OrderStatus.fromJson(Map<String, dynamic> json) => _$OrderStatusFromJson(json);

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
        required this.createdAt,
        required this.updatedAt,
        required this.customFields,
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

    @JsonKey(name: 'created_at') 
    final DateTime? createdAt;

    @JsonKey(name: 'updated_at') 
    final DateTime? updatedAt;

    @JsonKey(name: 'custom_fields') 
    final List<dynamic>? customFields;

    factory Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);

    Map<String, dynamic> toJson() => _$PaymentToJson(this);

}
