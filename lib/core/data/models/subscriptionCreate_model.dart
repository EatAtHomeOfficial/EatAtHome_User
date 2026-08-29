class SubscriptionCreateResponse {
  final bool success;
  final String message;
  // final SubscriptionCreateData? data;

  SubscriptionCreateResponse({
    required this.success,
    required this.message,
    // required this.data,
  });

  factory SubscriptionCreateResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionCreateResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      // data: json['data'] != null
      //     ? SubscriptionCreateData.fromJson(
      //         json['data'] as Map<String, dynamic>)
      //     : null,
    );
  }
}

class SubscriptionCreateData {
  final int? id;
  final String? userId;
  final int? planId;
  final int? addressId;
  final double? latitude;
  final double? longitude;
  final int? breakfastQuantity;
  final int? lunchQuantity;
  final int? dinnerQuantity;
  final int? durationOptionId;
  final String? startDate;
  final String? endDate;
  final num? totalAmount;
  final num? deliveryFee;
  final num? taxes;
  final String? paymentStatus;
  final String? createdAt;
  final String? updatedAt;

  SubscriptionCreateData({
    this.id,
    this.userId,
    this.planId,
    this.addressId,
    this.latitude,
    this.longitude,
    this.breakfastQuantity,
    this.lunchQuantity,
    this.dinnerQuantity,
    this.durationOptionId,
    this.startDate,
    this.endDate,
    this.totalAmount,
    this.deliveryFee,
    this.taxes,
    this.paymentStatus,
    this.createdAt,
    this.updatedAt,
  });

  factory SubscriptionCreateData.fromJson(Map<String, dynamic> json) {
    return SubscriptionCreateData(
      id: json['id'] as int?,
      userId: json['user_id'] as String?,
      planId: json['plan_id'] as int?,
      addressId: json['address_id'] as int?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      breakfastQuantity: json['breakfast_quantity'] as int?,
      lunchQuantity: json['lunch_quantity'] as int?,
      dinnerQuantity: json['dinner_quantity'] as int?,
      durationOptionId: json['duration_option_id'] as int?,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      totalAmount: json['total_amount'] as num?,
      deliveryFee: json['delivery_fee'] as num?,
      taxes: json['taxes'] as num?,
      paymentStatus: json['payment_status'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}
