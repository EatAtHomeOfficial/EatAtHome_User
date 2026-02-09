import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timelines_plus/timelines_plus.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../../core/controllers/myorder_detail_controller.dart';
import '../../../core/data/models/order_detail_model.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';

class OrderDetailsScreen extends GetView<OrderDetailsController> {
  const OrderDetailsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final orderId = int.parse(Get.parameters['orderId'] ?? '0');
    controller.fetchOrderDetails(orderId);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Order Details".tr,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final order = controller.orderDetail.value;
        if (order == null || order.data == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('No order data available'.tr),
                Obx(() => controller.isLoading.value
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: () => controller.fetchOrderDetails(orderId),
                        child: Text(
                          'Retry'.tr,
                          style: GoogleFonts.poppins(
                              fontSize: 14, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColororange,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      )),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildTabBar(),
            Gap(10),
            Expanded(
              child: Obx(() => controller.selectedTabIndex.value == 0
                  ? _buildOrderDetailsTab(order)
                  : _buildTrackOrderTab(order)),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildTabItem('Order Details'.tr, 0),
          const SizedBox(width: 16),
          _buildTabItem('Track Order'.tr, 1),
        ],
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    return Obx(() {
      final isSelected = controller.selectedTabIndex.value == index;
      return GestureDetector(
        onTap: () => controller.selectedTabIndex.value = index,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          decoration: BoxDecoration(
            color:
                isSelected ? AppColors.primaryColororange : Colors.transparent,
            gradient: isSelected
                ? LinearGradient(
                    colors: [
                      AppColors.primaryColororange,
                      AppColors.primaryColorLiteorange,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildOrderDetailsTab(OrderDetail order) {
    final isRefundRequested = order.data!.refundId != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ExpansionTile(
            initiallyExpanded: true,
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
            childrenPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            backgroundColor: AppColors.splashBackground,
            collapsedBackgroundColor: AppColors.splashBackground,
            title: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Order Id: #${order.data!.id ?? 'N/A'}',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const Gap(10),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.green2,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            order.data!.payment!.status ?? 'Unknown',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.splashBackground,
                            ),
                          ),
                        ),
                        const Gap(8),
                        if (isRefundRequested)
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.text_color2,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Refund Requested'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.text_color1,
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
                          color: AppColors.text_color,
                        ),
                        Text(
                          '${order.data!.total?.toStringAsFixed(2) ?? '0.00'}',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text_color,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.data!.orderStatus?.createdAt != null
                          ? DateFormat('dd-MM-yyyy')
                              .format(order.data!.orderStatus!.createdAt!)
                          : 'N/A',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text_color1,
                      ),
                    ),
                    Text(
                      order.data!.payment?.method ?? 'N/A',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text_color1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.data!.foodOrders?.isNotEmpty == true
                        ? order.data!.foodOrders!.first.food?.restaurant
                                ?.name ??
                            'Unknown Kitchen'
                        : 'Unknown Kitchen',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const Gap(8),
                  if (order.data!.foodOrders?.isNotEmpty == true)
                    ...order.data!.foodOrders!.asMap().entries.map((entry) {
                      final foodOrder = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl:
                                    foodOrder.food?.media?.isNotEmpty == true
                                        ? foodOrder.food!.media!.first.url ?? ''
                                        : 'https://via.placeholder.com/80',
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  width: 80,
                                  height: 80,
                                  color: AppColors.greyColor,
                                  child: const Center(
                                      child: CircularProgressIndicator()),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(
                                        Icons.image_not_supported_outlined),
                              ),
                            ),
                            const Gap(12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    foodOrder.food?.name ?? 'N/A',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.text_color,
                                    ),
                                  ),
                                  Text(
                                    foodOrder.food?.description ??
                                        'No description',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.text_color1,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const Gap(4),
                                  Row(
                                    children: [
                                      CurrencyHelper.getCurrencySymbol(
                                        height: 12,
                                        width: 12,
                                        color: AppColors.text_color,
                                      ),
                                      Text(
                                        '${foodOrder.food?.price?.toStringAsFixed(2) ?? '0.00'}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.text_color,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    'x${foodOrder.quantity ?? 1}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.text_color1,
                                    ),
                                  ),
                                  if (foodOrder.extras?.isNotEmpty == true)
                                    Text(
                                      'Extras: ${foodOrder.extras!.map((e) => e.name).join(", ")}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.text_color1,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList()
                  else
                    Text(
                      'No food items available',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.text_color1,
                      ),
                    ),
                  const Gap(16),
                  _buildPriceBreakdown(order),
                  const Gap(16),
                  _buildDeliveryAddress(order),
                  if (order.data!.hint != null &&
                      order.data!.hint!.isNotEmpty) ...[
                    const Gap(16),
                    _buildDeliveryInstructions(order),
                  ],
                ],
              ),
            ],
          ),
          Positioned(
            top: -15,
            left: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryColororange,
                    AppColors.primaryColorLiteorange,
                  ],
                ),
              ),
              child: Text(
                order.data!.orderStatus?.status ?? 'Unknown',
                style: GoogleFonts.poppins(
                  color: AppColors.splashBackground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown(OrderDetail order) {
    final subTotal = double.tryParse(order.data!.subTotal ?? '0') ?? 0;
    final tax = order.data!.taxAmount?.toDouble() ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   'Price Breakdown',
        //   style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        // ),
        // const Gap(8),
        _buildPriceRow('Delivery Time'.tr, order.data!.deliverySlot ?? 'N/A'),
        _buildPriceRow('Delivery Fees'.tr,
            '${order.data!.deliveryFee?.toStringAsFixed(2) ?? "0.00"}'),
        _buildPriceRow('Kitchen Charges'.tr,
            '${order.data!.kitchenChargeAmount ?? "0.00"}'),
        if (order.data!.couponId != '0' && order.data!.couponCode != null)
          _buildPriceRow('Coupon (${order.data!.couponCode})'.tr,
              '${order.data!.couponAmount ?? "0.00"}'),
        _buildPriceRow('GST'.tr, '${tax.toStringAsFixed(2)}'),
        _buildPriceRow(
            'Total'.tr, '${order.data!.total?.toStringAsFixed(2) ?? "0.00"}',
            isBold: true),
      ],
    );
  }

  Widget _buildPriceRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          Row(
            children: [
              if (title != "Delivery Time".tr)
                CurrencyHelper.getCurrencySymbol(
                  height: 12,
                  width: 12,
                  color: AppColors.text_color,
                ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryAddress(OrderDetail order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Delivery Address'.tr,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const Gap(8),
        Row(
          children: [
            Icon(Icons.location_on, color: AppColors.primaryColororange),
            const Gap(8),
            Expanded(
              child: Text(
                order.data!.deliveryAddress?.address ??
                    order.data!.deliveryAddressText ??
                    'N/A',
                style: GoogleFonts.poppins(
                    fontSize: 14, color: AppColors.text_color1),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeliveryInstructions(OrderDetail order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Delivery Instructions'.tr,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const Gap(8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.note_outlined, color: AppColors.primaryColororange),
            const Gap(8),
            Expanded(
              child: Text(
                order.data!.hint ?? 'N/A',
                style: GoogleFonts.poppins(
                    fontSize: 14, color: AppColors.text_color1),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTrackOrderTab(OrderDetail order) {
    final statusList = [
      'Received',
      'Accepted',
      'Preparing',
      'Ready for Pickup',
      'Delivery Partner Assigned',
      'On the Way',
      'Delivered',
      'Declined',
      'Cancelled',
    ];
    final currentStatus = order.data!.orderStatus?.status ?? 'Received';
    final orderStatusTrack = order.data!.orderStatusTrack;
    final completedStatuses =
        orderStatusTrack!.map((e) => e['status'].toString()).toList();
    final currentStatusIndex = statusList.indexOf(currentStatus);
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemHeight = constraints.maxHeight / statusList.length;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 30,
          ),
          child: SizedBox(
            height: constraints.maxHeight,
            child: FixedTimeline.tileBuilder(
              theme: TimelineThemeData(
                nodePosition: 0,
                connectorTheme: ConnectorThemeData(
                  thickness: 5, // Increased thickness
                  color: AppColors.greyColor,
                ),
                indicatorTheme:
                    const IndicatorThemeData(size: 24), // Larger indicator
              ),
              builder: TimelineTileBuilder.connected(
                connectionDirection: ConnectionDirection.before,
                itemCount: statusList.length,
                itemExtent: itemHeight, // Fixed height for each item
                contentsBuilder: (context, index) {
                  final isCompleted = index <= currentStatusIndex ||
                      completedStatuses.contains((index + 1).toString());
                  final statusTime = orderStatusTrack.firstWhereOrNull(
                    (e) => e['status'] == (index + 1).toString(),
                  )?['status_time'] as String?;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          statusList[index],
                          style: GoogleFonts.poppins(
                            fontSize: 18, // Larger text
                            fontWeight:
                                isCompleted ? FontWeight.w600 : FontWeight.w400,
                            color: isCompleted
                                ? AppColors.primaryColororange
                                : AppColors.text_color1,
                          ),
                        ),
                        if (statusTime != null)
                          Text(
                            statusTime,
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                color:
                                    AppColors.text_color1), // Larger timestamp
                          ),
                      ],
                    ),
                  );
                },
                indicatorBuilder: (context, index) {
                  final isCompleted = index <= currentStatusIndex ||
                      completedStatuses.contains((index + 1).toString());
                  return DotIndicator(
                    color: isCompleted
                        ? AppColors.primaryColororange
                        : AppColors.greyColor,
                    size: 24, // Larger indicator
                    child: Icon(
                      // _getStatusIcon(index),
                      Icons.check,
                      size: 16, // Larger icon
                      color: isCompleted ? Colors.white : AppColors.greyColor,
                    ),
                  );
                },
                connectorBuilder: (context, index, type) {
                  final isCompleted = index < currentStatusIndex ||
                      completedStatuses.contains((index + 1).toString());
                  return SolidLineConnector(
                    color: isCompleted
                        ? AppColors.primaryColororange
                        : AppColors.greyColor,
                    thickness: 5, // Larger connector
                  );
                },
              ),
            ),
          ),
        );
      },
    );

    // return SingleChildScrollView(
    //   padding: const EdgeInsets.all(16),
    //   child: FixedTimeline.tileBuilder(
    //     theme: TimelineThemeData(
    //       nodePosition: 0,
    //       connectorTheme:  ConnectorThemeData(
    //         thickness: 3,
    //         color: AppColors.greyColor,
    //       ),
    //       indicatorTheme: const IndicatorThemeData(size: 15),
    //     ),
    //     builder: TimelineTileBuilder.connected(
    //       connectionDirection: ConnectionDirection.before,
    //       itemCount: statusList.length,
    //       contentsBuilder: (context, index) {
    //         final isCompleted = index <= currentStatusIndex ||
    //             completedStatuses.contains((index + 1).toString());
    //         final statusTime = orderStatusTrack.firstWhereOrNull(
    //           (e) => e['status'] == (index + 1).toString(),
    //         )?['status_time'] as String?;
    //         return Padding(
    //           padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
    //           child: Column(
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             children: [
    //               Text(
    //                 statusList[index],
    //                 style: GoogleFonts.poppins(
    //                   fontSize: 16,
    //                   fontWeight: isCompleted ? FontWeight.w600 : FontWeight.w400,
    //                   color: isCompleted ? AppColors.primaryColororange : AppColors.text_color1,
    //                 ),
    //               ),
    //               if (statusTime != null)
    //                 Text(
    //                   statusTime,
    //                   style: GoogleFonts.poppins(fontSize: 12, color: AppColors.text_color1),
    //                 ),
    //             ],
    //           ),
    //         );
    //       },
    //       indicatorBuilder: (context, index) {
    //         final isCompleted = index <= currentStatusIndex ||
    //             completedStatuses.contains((index + 1).toString());
    //         return DotIndicator(
    //           color: isCompleted ? AppColors.primaryColororange : AppColors.greyColor,
    //           size: 15,
    //           child: Icon(
    //             // _getStatusIcon(index),
    //             Icons.check,
    //             size: 12,
    //             color: isCompleted ? Colors.white : AppColors.greyColor,
    //           ),
    //         );
    //       },
    //       connectorBuilder: (context, index, type) {
    //         final isCompleted = index < currentStatusIndex ||
    //             completedStatuses.contains((index + 1).toString());
    //         return SolidLineConnector(
    //           color: isCompleted ? AppColors.primaryColororange : AppColors.greyColor,
    //           thickness: 3,
    //         );
    //       },
    //     ),
    //   ),
    // );
  }

  IconData _getStatusIcon(int index) {
    const icons = [
      Icons.receipt, // Received
      Icons.check_circle, // Accepted
      Icons.kitchen, // Preparing
      Icons.backpack, // Ready for Pickup
      Icons.delivery_dining, // Delivery Partner Assigned
      Icons.local_shipping, // On the Way
      Icons.done_all, // Delivered
      Icons.cancel, // Declined
      Icons.close, // Cancelled
    ];
    return icons[index];
  }
}
