import 'package:json_annotation/json_annotation.dart';

part 'couponList_model.g.dart';

@JsonSerializable()
class Coupon {
    Coupon({
        required this.success,
        required this.data,
        required this.message,
    });

    final bool? success;
    final List<Datum>? data;
    final String? message;

    factory Coupon.fromJson(Map<String, dynamic> json) => _$CouponFromJson(json);

    Map<String, dynamic> toJson() => _$CouponToJson(this);

}

@JsonSerializable()
class Datum {
    Datum({
        required this.id,
        required this.code,
        required this.discount,
        required this.discountType,
        required this.description,
        required this.expiresAt,
        required this.enabled,
        required this.maxDiscount,
        required this.minOrder,
        required this.couponFrom,
        required this.restaurantId,
        required this.createdAt,
        required this.updatedAt,
        required this.customFields,
        this.isApplied = false,
    });

    final int? id;
    final String? code;
    final int? discount;

    @JsonKey(name: 'discount_type') 
    final String? discountType;
    final String? description;

    @JsonKey(name: 'expires_at') 
    final DateTime? expiresAt;
    final bool? enabled;

    @JsonKey(name: 'max_discount') 
    final int? maxDiscount;

    @JsonKey(name: 'min_order') 
    final int? minOrder;

    @JsonKey(name: 'coupon_from') 
    final String? couponFrom;

    @JsonKey(name: 'restaurant_id') 
    final List<String>? restaurantId;

    @JsonKey(name: 'created_at') 
    final DateTime? createdAt;

    @JsonKey(name: 'updated_at') 
    final DateTime? updatedAt;

    @JsonKey(name: 'custom_fields') 
    final List<dynamic>? customFields;

    @JsonKey(name: 'is_applied', defaultValue: false)
    final bool isApplied;

    factory Datum.fromJson(Map<String, dynamic> json) => _$DatumFromJson(json);

    Map<String, dynamic> toJson() => _$DatumToJson(this);

}
