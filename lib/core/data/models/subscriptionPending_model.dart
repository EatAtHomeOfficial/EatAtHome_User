class SubscriptionPendingResponse {
  final bool success;
  final SubscriptionPendingData? data;

  SubscriptionPendingResponse({
    required this.success,
    required this.data,
  });

  factory SubscriptionPendingResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionPendingResponse(
      success: json['success'] as bool? ?? false,
      data: json['data'] != null
          ? SubscriptionPendingData.fromJson(
              json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class SubscriptionPendingData {
  final int? id;
  final String? userId;
  final String? planId;
  final String? orderId;
  final String? addedInstruction;
  final String? paymentStatus;
  final String? paymentId;
  final String? addressId;
  final String? latitude;
  final String? longitude;
  final String? mealType;
  final String? mealQuantity;
  final String? durationOptionId;
  final String? isExcludeSaturdaySunday;
  final String? startDate;
  final String? endDate;
  final String? totalAmount;
  final String? deliveryFee;
  final String? taxes;
  final String? createdAt;
  final String? updatedAt;
  final String? breakfastQuantity;
  final String? lunchQuantity;
  final String? dinnerQuantity;
  final bool? isBreakfastVegNonVeg;
  final bool? isLunchVegNonVeg;
  final bool? isDinnerVegNonVeg;

  SubscriptionPendingData({
    this.id,
    this.userId,
    this.planId,
    this.orderId,
    this.addedInstruction,
    this.paymentStatus,
    this.paymentId,
    this.addressId,
    this.latitude,
    this.longitude,
    this.mealType,
    this.mealQuantity,
    this.durationOptionId,
    this.isExcludeSaturdaySunday,
    this.startDate,
    this.endDate,
    this.totalAmount,
    this.deliveryFee,
    this.taxes,
    this.createdAt,
    this.updatedAt,
    this.breakfastQuantity,
    this.lunchQuantity,
    this.dinnerQuantity,
    required this.isBreakfastVegNonVeg,
    required this.isLunchVegNonVeg,
    required this.isDinnerVegNonVeg,
  });

  factory SubscriptionPendingData.fromJson(Map<String, dynamic> json) {
    return SubscriptionPendingData(
      id: json['id'] as int?,
      userId: json['user_id']?.toString(),
      planId: json['plan_id']?.toString(),
      orderId: json['order_id']?.toString(),
      addedInstruction: json['added_instruction']?.toString(),
      paymentStatus: json['payment_status']?.toString(),
      paymentId: json['payment_id']?.toString(),
      addressId: json['address_id']?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      mealType: json['meal_type']?.toString(),
      mealQuantity: json['meal_quantity']?.toString(),
      durationOptionId: json['duration_option_id']?.toString(),
      isExcludeSaturdaySunday: json['is_exclude_saturday_sunday']?.toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      totalAmount: json['total_amount']?.toString(),
      deliveryFee: json['delivery_fee']?.toString(),
      taxes: json['taxes']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      breakfastQuantity: json['breakfast_quantity']?.toString(),
      lunchQuantity: json['lunch_quantity']?.toString(),
      dinnerQuantity: json['dinner_quantity']?.toString(),
      isBreakfastVegNonVeg: json["is_breakfast_veg_non_veg"],
      isLunchVegNonVeg: json["is_lunch_veg_non_veg"],
      isDinnerVegNonVeg: json["is_dinner_veg_non_veg"],
    );
  }
}
