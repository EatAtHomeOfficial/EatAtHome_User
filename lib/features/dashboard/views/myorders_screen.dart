import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/controllers/myorders_controller.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/widgets/animation_helpers.dart';

class MyOrderScreen extends StatefulWidget {
  const MyOrderScreen({Key? key}) : super(key: key);

  @override
  State<MyOrderScreen> createState() => _MyOrderScreenState();
}

class _MyOrderScreenState extends State<MyOrderScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize controller if not already registered
    if (!Get.isRegistered<MyOrdersController>(tag: 'my_order')) {
      Get.put(MyOrdersController(), tag: 'my_order');
    }
    // Fetch orders when screen is shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Get.find<MyOrdersController>(tag: 'my_order');
      controller.fetchOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MyOrdersController>(
      tag: 'my_order',
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            centerTitle: true,
            backgroundColor: AppColors.background,
            title: Text(
              "my_orders".tr,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
          body: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.orders.isEmpty) {
              return Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        "assets/img/no-order-found.png",
                      ),
                      Text(
                        'Couldn\'t find any orders',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: AppColors.text_color,
                        ),
                      ),
                    ]),

                // child: Text(
                //   'No orders found',
                //   style: GoogleFonts.poppins(
                //     fontSize: 16,
                //     color: AppColors.text_color,
                //   ),
                // ),
              );
            }
            return ListView.separated(
              controller: controller.scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              itemBuilder: (BuildContext context, int index) {
                if (index < controller.orders.length) {
                  final order = controller.orders[index];
                  final foodOrders = order.foodOrders ?? [];
                  final isRefundRequested =
                      order.refundId != null || order.cfRefundId != null;
                  return StaggeredAnimation(
                    index: index,
                    baseDuration: const Duration(milliseconds: 400),
                    staggerDelay: const Duration(milliseconds: 50),
                    child: HoverAnimation(
                      scaleAmount: 0.98,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              ExpansionTile(
                                tilePadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 0),
                                childrenPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 12),
                                backgroundColor: AppColors.splashBackground,
                                collapsedBackgroundColor:
                                    AppColors.splashBackground,
                                title: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  'Order Id: #${order.id ?? 'N/A'}',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                                Gap(10),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(4),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.green2,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    order.payment?.status ??
                                                        'Unknown',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors
                                                          .splashBackground,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const Gap(8),
                                            if (isRefundRequested)
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  color: AppColors.text_color2,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  'Refund Requested',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        AppColors.text_color1,
                                                  ),
                                                ),
                                              )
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
                                              '${order.total?.toStringAsFixed(2) ?? '0.00'}',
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          order.createdAt != null
                                              ? DateFormat('dd-MM-yyyy')
                                                  .format(order.createdAt!)
                                              : 'N/A',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.text_color1,
                                          ),
                                        ),
                                        Text(
                                          order.payment?.method ?? 'N/A',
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        foodOrders.isNotEmpty
                                            ? foodOrders.first.food?.restaurant
                                                    ?.name ??
                                                'Unknown Kitchen'
                                            : 'Unknown Kitchen',
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      // Text(
                                      //   order.foodOrders?.isNotEmpty == true
                                      //       ? order.foodOrders!.first.food
                                      //               ?.restaurant?.name ??
                                      //           'Unknown Kitchen'
                                      //       : 'Unknown Kitchen',
                                      //   style: GoogleFonts.poppins(
                                      //     fontSize: 16,
                                      //     fontWeight: FontWeight.w600,
                                      //     color: AppColors.primary,
                                      //   ),
                                      // ),
                                      const Gap(8),
                                      if (foodOrders.isNotEmpty)
                                        ...foodOrders
                                            .asMap()
                                            .entries
                                            .map((entry) {
                                          final foodOrder = entry.value;
                                          final food = foodOrder.food;

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  child: CachedNetworkImage(
                                                    imageUrl: food?.media
                                                                ?.isNotEmpty ==
                                                            true
                                                        ? food!.media!.first
                                                                .url ??
                                                            ''
                                                        : 'https://via.placeholder.com/80',
                                                    width: 80,
                                                    height: 80,
                                                    fit: BoxFit.cover,
                                                    placeholder: (_, __) =>
                                                        Container(
                                                      width: 80,
                                                      height: 80,
                                                      color:
                                                          AppColors.greyColor,
                                                      child: const Center(
                                                          child:
                                                              CircularProgressIndicator()),
                                                    ),
                                                    errorWidget: (_, __, ___) =>
                                                        const Icon(Icons
                                                            .image_not_supported_outlined),
                                                  ),
                                                ),
                                                const Gap(12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        food?.name ?? 'N/A',
                                                        style:
                                                            GoogleFonts.poppins(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: AppColors
                                                                    .text_color),
                                                      ),
                                                      Text(
                                                        food?.description ??
                                                            'No description',
                                                        style:
                                                            GoogleFonts.poppins(
                                                                fontSize: 12,
                                                                color: AppColors
                                                                    .text_color1),
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      const Gap(4),
                                                      Row(
                                                        children: [
                                                          CurrencyHelper
                                                              .getCurrencySymbol(
                                                            height: 12,
                                                            width: 12,
                                                            color: AppColors
                                                                .text_color,
                                                          ),
                                                          Text(
                                                            '${food?.price?.toStringAsFixed(2) ?? '0.00'}',
                                                            style: GoogleFonts.poppins(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: AppColors
                                                                    .text_color),
                                                          ),
                                                        ],
                                                      ),
                                                      Text(
                                                        'x${foodOrder.quantity ?? 1}',
                                                        style:
                                                            GoogleFonts.poppins(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: AppColors
                                                                    .text_color1),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList()
                                      else
                                        Text('No food items available',
                                            style: TextStyle(
                                                fontSize: 14,
                                                color: AppColors.text_color1)),
                                      // if (order.foodOrders?.isNotEmpty == true)
                                      //   ...order.foodOrders!
                                      //       .asMap()
                                      //       .entries
                                      //       .map((entry) {
                                      //     final foodOrder = entry.value;

                                      //     return Padding(
                                      //       padding:
                                      //           const EdgeInsets.only(bottom: 8),
                                      //       child: Row(
                                      //         crossAxisAlignment:
                                      //             CrossAxisAlignment.start,
                                      //         children: [
                                      //           ClipRRect(
                                      //             borderRadius:
                                      //                 BorderRadius.circular(8),
                                      //             child: CachedNetworkImage(
                                      //               imageUrl: foodOrder.food?.media
                                      //                           ?.isNotEmpty ==
                                      //                       true
                                      //                   ? foodOrder.food!.media!
                                      //                           .first.url ??
                                      //                       ''
                                      //                   : 'https://via.placeholder.com/80',
                                      //               width: 80,
                                      //               height: 80,
                                      //               fit: BoxFit.cover,
                                      //               placeholder: (context, url) =>
                                      //                   Container(
                                      //                 width: 80,
                                      //                 height: 80,
                                      //                 color: AppColors.greyColor,
                                      //                 child: const Center(
                                      //                     child:
                                      //                         CircularProgressIndicator()),
                                      //               ),
                                      //               errorWidget: (context, url,
                                      //                       error) =>
                                      //                   Icon(Icons
                                      //                       .image_not_supported_outlined),
                                      //             ),
                                      //           ),
                                      //           const Gap(12),
                                      //           Expanded(
                                      //             child: Column(
                                      //               crossAxisAlignment:
                                      //                   CrossAxisAlignment.start,
                                      //               children: [
                                      //                 Text(
                                      //                   foodOrder.food?.name ??
                                      //                       'N/A',
                                      //                   style: GoogleFonts.poppins(
                                      //                     fontSize: 14,
                                      //                     fontWeight:
                                      //                         FontWeight.w600,
                                      //                     color:
                                      //                         AppColors.text_color,
                                      //                   ),
                                      //                 ),
                                      //                 Text(
                                      //                   foodOrder.food
                                      //                           ?.description ??
                                      //                       'No description',
                                      //                   style: GoogleFonts.poppins(
                                      //                     fontSize: 12,
                                      //                     color:
                                      //                         AppColors.text_color1,
                                      //                   ),
                                      //                   maxLines: 2,
                                      //                   overflow:
                                      //                       TextOverflow.ellipsis,
                                      //                 ),
                                      //                 const Gap(4),
                                      //                 Text(
                                      //                   '₹${foodOrder.food?.price?.toStringAsFixed(2) ?? '0.00'}',
                                      //                   style: GoogleFonts.poppins(
                                      //                     fontSize: 12,
                                      //                     fontWeight:
                                      //                         FontWeight.w600,
                                      //                     color:
                                      //                         AppColors.text_color,
                                      //                   ),
                                      //                 ),
                                      //                 Text(
                                      //                   'x${foodOrder.quantity ?? 1}',
                                      //                   style: GoogleFonts.poppins(
                                      //                     fontSize: 12,
                                      //                     fontWeight:
                                      //                         FontWeight.w600,
                                      //                     color:
                                      //                         AppColors.text_color1,
                                      //                   ),
                                      //                 ),
                                      //               ],
                                      //             ),
                                      //           ),
                                      //         ],
                                      //       ),
                                      //     );
                                      //   }).toList()
                                      // else
                                      //   Text(
                                      //     'No food items available',
                                      //     style: GoogleFonts.poppins(
                                      //       fontSize: 14,
                                      //       color: AppColors.text_color1,
                                      //     ),
                                      //   ),
                                    ],
                                  ),
                                ],
                              ),
                              Positioned(
                                top: -15,
                                left: 15,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 30, vertical: 3),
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
                                    order.orderStatus?.status ?? 'Unknown',
                                    style: GoogleFonts.poppins(
                                        color: AppColors.splashBackground),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Gap(8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Get.toNamed(
                                    AppRoutes.orderDetail,
                                    parameters: {
                                      'orderId': order.id.toString()
                                    },
                                  );
                                },
                                child: Text(
                                  'View',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.primary,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const Gap(20),
                              GestureDetector(
                                onTap: () {
                                  // Navigate to order details screen and open
                                  // the "Track Order" tab by default.
                                  Get.toNamed(
                                    AppRoutes.orderDetail,
                                    parameters: {
                                      'orderId': order.id.toString(),
                                      'initialTab': '1',
                                    },
                                  );
                                },
                                child: Text(
                                  'Track Order',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.text_color,
                                    color: AppColors.text_color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  return Obx(() => controller.isLoadingMore.value
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              'No more orders',
                              style: TextStyle(
                                  fontSize: 14, color: AppColors.text_color),
                            ),
                          ),
                        ));
                }
              },
              separatorBuilder: (BuildContext context, int index) {
                return const Gap(10);
              },
              itemCount: controller.orders.length +
                  (controller.hasMoreOrders.value ? 1 : 0),
            );
          }),
        );
      },
    );
  }
}
