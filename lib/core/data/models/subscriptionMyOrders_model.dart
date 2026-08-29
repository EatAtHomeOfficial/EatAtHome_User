class SubscriptionMyOrdersResponse {
  final bool success;
  final List<SubscriptionMyOrderData>? data;

  SubscriptionMyOrdersResponse({
    required this.success,
    required this.data,
  });

  factory SubscriptionMyOrdersResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionMyOrdersResponse(
      success: json['success'] as bool? ?? false,
      data: json['data'] != null
          ? (json['data'] as List)
              .map((item) => SubscriptionMyOrderData.fromJson(
                  item as Map<String, dynamic>))
              .toList()
          : null,
    );
  }
}

class SubscriptionMyOrderData {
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

  SubscriptionMyOrderData({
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
  });

  factory SubscriptionMyOrderData.fromJson(Map<String, dynamic> json) {
    return SubscriptionMyOrderData(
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
    );
  }

  // Helper method to get grand total
  double get grandTotal {
    final total = double.tryParse(totalAmount ?? '0') ?? 0.0;
    final delivery = double.tryParse(deliveryFee ?? '0') ?? 0.0;
    final tax = double.tryParse(taxes ?? '0') ?? 0.0;
    return total + delivery + tax;
  }
}
