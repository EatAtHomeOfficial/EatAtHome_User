import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../core/controllers/subscription_controller.dart';
import '../../core/utils/constants/app_color_constants.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/widgets/animation_helpers.dart';

class SubscriptionMyorders extends StatefulWidget {
  const SubscriptionMyorders({Key? key}) : super(key: key);

  @override
  State<SubscriptionMyorders> createState() => _SubscriptionMyordersState();
}

class _SubscriptionMyordersState extends State<SubscriptionMyorders> {
  late final SubscriptionController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<SubscriptionController>(tag: 'subscription')
        ? Get.find<SubscriptionController>(tag: 'subscription')
        : Get.put(SubscriptionController(),
            tag: 'subscription', permanent: true);

    // Fetch orders when screen loads
    controller.fetchMySubscriptionOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: FadeInAnimation(
          delay: const Duration(milliseconds: 50),
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.primary),
            onPressed: () => Get.back(),
          ),
        ),
        title: FadeInAnimation(
          delay: const Duration(milliseconds: 100),
          duration: const Duration(milliseconds: 500),
          child: Text(
            '${'My Subscription Orders'.tr}',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoadingMyOrders.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Filter out pending orders
        final filteredOrders = controller.mySubscriptionOrders
            .where((order) => order.paymentStatus?.toLowerCase() != 'pending')
            .toList();

        if (filteredOrders.isEmpty) {
          return FadeInAnimation(
            delay: const Duration(milliseconds: 200),
            duration: const Duration(milliseconds: 600),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleInAnimation(
                    delay: const Duration(milliseconds: 300),
                    beginScale: 0.8,
                    child: Icon(
                      Icons.calendar_month,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                  ),
                  const Gap(16),
                  SlideInAnimation(
                    delay: const Duration(milliseconds: 400),
                    beginOffset: const Offset(0.0, 0.1),
                    child: Text(
                      '${'No Subscription Orders'.tr}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  const Gap(8),
                  FadeInAnimation(
                    delay: const Duration(milliseconds: 500),
                    child: Text(
                      '${'Your subscription orders will appear here'.tr}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchMySubscriptionOrders(),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            itemCount: filteredOrders.length,
            separatorBuilder: (context, index) => const Gap(10),
            itemBuilder: (context, index) {
              final order = filteredOrders[index];
              return StaggeredAnimation(
                index: index,
                baseDuration: const Duration(milliseconds: 400),
                staggerDelay: const Duration(milliseconds: 50),
                child: HoverAnimation(
                    scaleAmount: 0.98, child: _buildOrderCard(context, order)),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildOrderCard(BuildContext context, order) {
    final breakfastQty = int.tryParse(order.breakfastQuantity ?? '0') ?? 0;
    final lunchQty = int.tryParse(order.lunchQuantity ?? '0') ?? 0;
    final dinnerQty = int.tryParse(order.dinnerQuantity ?? '0') ?? 0;

    DateTime? startDate;
    DateTime? endDate;
    DateTime? createdAt;

    if (order.startDate != null && order.startDate!.isNotEmpty) {
      try {
        startDate = DateFormat('yyyy-MM-dd').parse(order.startDate!);
      } catch (e) {
        startDate = null;
      }
    }

    if (order.endDate != null && order.endDate!.isNotEmpty) {
      try {
        endDate = DateFormat('yyyy-MM-dd').parse(order.endDate!);
      } catch (e) {
        endDate = null;
      }
    }

    if (order.createdAt != null && order.createdAt!.isNotEmpty) {
      try {
        createdAt = DateFormat('yyyy-MM-dd HH:mm:ss').parse(order.createdAt!);
      } catch (e) {
        createdAt = null;
      }
    }

    final paymentStatus = order.paymentStatus?.toLowerCase() ?? 'pending';
    final statusColor = paymentStatus == 'success' || paymentStatus == 'paid'
        ? AppColors.green2
        : paymentStatus == 'pending'
            ? Colors.orange
            : Colors.red;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: AppColors.splashBackground,
        collapsedBackgroundColor: AppColors.splashBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        collapsedShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      '${'Order #'.tr}${order.orderId ?? 'N/A'}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const Gap(10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        order.paymentStatus?.toUpperCase() ?? 'PENDING',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    CurrencyHelper.getCurrencySymbol(
                      height: 12,
                      width: 12,
                      color: AppColors.primaryColororange,
                    ),
                    Text(
                      '${order.grandTotal.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryColororange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Gap(8),
            if (createdAt != null)
              Text(
                DateFormat('dd MMM yyyy, hh:mm a').format(createdAt),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
          ],
        ),
        children: [
          // Meal Quantities
          if (breakfastQty > 0 || lunchQty > 0 || dinnerQty > 0) ...[
            _buildSectionTitle('${'Meal Details'.tr}'),
            const Gap(8),
            if (breakfastQty > 0)
              _buildMealRow('${'Breakfast'.tr}', breakfastQty),
            if (lunchQty > 0) _buildMealRow('${'Lunch'.tr}', lunchQty),
            if (dinnerQty > 0) _buildMealRow('${'Dinner'.tr}', dinnerQty),
            const Gap(12),
          ],

          // Subscription Period
          _buildSectionTitle('${'Subscription Period'.tr}'),
          const Gap(8),
          _buildDetailRow(
            icon: Icons.calendar_today,
            label: '${'Start Date'.tr}',
            value: startDate != null
                ? DateFormat('dd MMM yyyy').format(startDate)
                : 'N/A',
          ),
          const Gap(8),
          _buildDetailRow(
            icon: Icons.event,
            label: '${'End Date'.tr}',
            value: endDate != null
                ? DateFormat('dd MMM yyyy').format(endDate)
                : 'N/A',
          ),
          if (order.durationOptionId != null) ...[
            const Gap(8),
            _buildDetailRow(
              icon: Icons.access_time,
              label: '${'Duration'.tr}',
              value: _getDurationLabel(order.durationOptionId),
            ),
          ],
          if (order.isExcludeSaturdaySunday == '1') ...[
            const Gap(8),
            _buildDetailRow(
              icon: Icons.weekend,
              label: '${'Exclude Weekends'.tr}',
              value: 'Yes',
            ),
          ],
          const Gap(12),

          // Payment Details
          _buildSectionTitle('${'Payment Details'.tr}'),
          const Gap(8),
          _buildSummaryRow(
            '${'Subtotal'.tr}',
            '${(double.tryParse(order.totalAmount ?? '0') ?? 0.0).toStringAsFixed(2)}',
          ),
          const Gap(6),
          _buildSummaryRow(
            '${'Delivery Fees'.tr}',
            '${(double.tryParse(order.deliveryFee ?? '0') ?? 0.0).toStringAsFixed(2)}',
          ),
          const Gap(6),
          _buildSummaryRow(
            '${'Taxes'.tr}',
            '${(double.tryParse(order.taxes ?? '0') ?? 0.0).toStringAsFixed(2)}',
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${'Total'.tr}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: [
                  CurrencyHelper.getCurrencySymbol(
                    height: 12,
                    width: 12,
                    color: AppColors.primaryColororange,
                  ),
                  Text(
                    '${order.grandTotal.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryColororange,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (order.addedInstruction != null &&
              order.addedInstruction!.isNotEmpty) ...[
            const Gap(12),
            _buildSectionTitle('${'Delivery Instructions'.tr}'),
            const Gap(8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                order.addedInstruction!,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
            ),
          ],
          const Gap(12),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildMealRow(String mealType, int quantity) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Image.asset(
            "assets/img/veg_icon.png",
            height: 20,
            width: 25,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.restaurant,
              size: 20,
              color: AppColors.primaryColororange,
            ),
          ),
          const Gap(8),
          Text(
            mealType,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            '${'Qty'.tr}: $quantity',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryColororange),
        const Gap(12),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
        Row(
          children: [
            CurrencyHelper.getCurrencySymbol(
              height: 12,
              width: 12,
              color: Colors.grey[700],
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getDurationLabel(String? durationOptionId) {
    switch (durationOptionId) {
      case '1':
        return '3 days';
      case '2':
        return 'Weekly';
      case '3':
        return 'Monthly';
      default:
        return 'N/A';
    }
  }
}
