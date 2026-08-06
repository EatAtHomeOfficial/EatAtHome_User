import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../../core/controllers/cart_controller.dart';
import '../../../core/controllers/home_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/widgets/locationList_modal.dart';
import '../cart_widgets/address_card.dart';
import '../cart_widgets/bill_summary_card.dart';
import '../cart_widgets/cart_coupon_card.dart';
import '../cart_widgets/cart_kitchen_card.dart';
import '../cart_widgets/cart_order_card.dart';
import '../cart_widgets/checkout_bottom_bar.dart';
import '../cart_widgets/checkout_header.dart';
import '../cart_widgets/checkout_progress.dart';
import '../cart_widgets/delivery_instruction_card.dart';
import '../cart_widgets/empty_cart_widget.dart';
import '../cart_widgets/trust_banner.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final HomeController _homeController = Get.find<HomeController>();
    // Ensure CartController is initialized
    if (!Get.isRegistered<CartController>(tag: 'cart')) {
      Get.put<CartController>(CartController(), tag: 'cart');
    }
    return GetBuilder<CartController>(
      tag: 'cart',
      builder: (controller) => Scaffold(
        backgroundColor: Color(0xFFFDFBFA),
        // appBar: AppBar(
        //   centerTitle: true,
        //   backgroundColor: AppColors.background,
        //   automaticallyImplyLeading: false,
        //   title: Text(
        //     '${'Cart'.tr}',
        //     style: GoogleFonts.poppins(
        //       fontSize: 18,
        //       fontWeight: FontWeight.w600,
        //       color: AppColors.primary,
        //     ),
        //   ),
        // ),
        // bottomNavigationBar: Obx(() => controller.cartItems.isNotEmpty
        //     ? Container(
        //         height: 130,
        //         decoration: BoxDecoration(
        //           color: AppColors.splashBackground,
        //           borderRadius: const BorderRadius.only(
        //             topLeft: Radius.circular(15),
        //             topRight: Radius.circular(15),
        //           ),
        //         ),
        //         margin: EdgeInsets.only(
        //             bottom: 50 + MediaQuery.of(context).padding.bottom),
        //         padding:
        //             const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        //         child: Column(
        //           children: [
        //             InkWell(
        //               onTap: () =>
        //                   _showAddressModal(context, controller).then((_) {
        //                 // Refresh cart details after the modal is closed
        //                 controller.fetchCart();
        //               }),
        //               child: Row(
        //                 children: [
        //                   const Icon(Icons.home),
        //                   const Gap(10),
        //                   Column(
        //                     crossAxisAlignment: CrossAxisAlignment.start,
        //                     children: [
        //                       Text(
        //                         "${'Delivers To'.tr} ${controller.deliveryAddressType.value}",
        //                         style: GoogleFonts.poppins(
        //                           fontSize: 14,
        //                           fontWeight: FontWeight.w600,
        //                           color: AppColors.text_color,
        //                         ),
        //                       ),
        //                       SizedBox(
        //                         width: MediaQuery.of(context).size.width * 0.8,
        //                         child: Text(
        //                           _homeController.selectedAddress
        //                                   .value?['fullAddress'] ??
        //                               '',
        //                           overflow: TextOverflow.ellipsis,
        //                           style: GoogleFonts.poppins(
        //                             fontSize: 12,
        //                             fontWeight: FontWeight.w400,
        //                             color: AppColors.text_color4,
        //                           ),
        //                         ),
        //                       ),
        //                     ],
        //                   ),
        //                   const Expanded(
        //                       child: Icon(Icons.arrow_forward_ios_sharp)),
        //                 ],
        //               ),
        //             ),
        //             const Gap(15),
        //             GestureDetector(
        //               onTap: () => controller.deliveryAddressId.value == null ||
        //                       controller.deliveryAddressId.value == 0
        //                   ? _showAddressModal(context, controller).then((_) {
        //                       // Refresh cart details after the modal is closed
        //                       controller.fetchCart();
        //                     })
        //                   : controller.initiatePayment(context),
        //               child: Container(
        //                 width: MediaQuery.of(context).size.width,
        //                 height: 40,
        //                 padding: const EdgeInsets.symmetric(horizontal: 10),
        //                 decoration: BoxDecoration(
        //                   borderRadius: BorderRadius.circular(20),
        //                   gradient: LinearGradient(colors: [
        //                     AppColors.primaryColororange,
        //                     AppColors.primaryColorLiteorange,
        //                   ]),
        //                 ),
        //                 child: Row(
        //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //                   children: [
        //                     Text(
        //                       "${'Place Order'.tr}",
        //                       style: GoogleFonts.poppins(
        //                         fontSize: 16,
        //                         fontWeight: FontWeight.w600,
        //                         color: AppColors.splashBackground,
        //                       ),
        //                     ),
        //                     Row(
        //                       children: [
        //                         CurrencyHelper.getCurrencySymbol(
        //                           height: 12,
        //                           width: 12,
        //                           color: AppColors.splashBackground,
        //                         ),
        //                         Text(
        //                           controller.total.value.round().toString(),
        //                           // NumberFormat.currency(
        //                           //         locale: 'en_IN', symbol: '₹')
        //                           //     .format(controller.total.value),
        //                           style: GoogleFonts.poppins(
        //                             fontSize: 16,
        //                             fontWeight: FontWeight.w600,
        //                             color: AppColors.splashBackground,
        //                           ),
        //                         ),
        //                       ],
        //                     ),
        //                   ],
        //                 ),
        //               ),
        //             ),
        //           ],
        //         ),
        //       )
        //     : const SizedBox
        //         .shrink()), // Hide bottomNavigationBar when cart is empty

        body: Stack(
          children: [
            Obx(() {
              //---------------------------------------
              // Loading
              //---------------------------------------

              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              //---------------------------------------
              // Empty Cart
              //---------------------------------------

              if (controller.cartItems.isEmpty) {
                return const EmptyCartWidget();
              }

              return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    const CheckoutHeader(),
                    const CheckoutProgress(
                      currentStep: CheckoutStep.address,
                    ),
                    CartKitchenCard(
                      controller: controller,
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Center(
                          child: Text(
                            '🚚 Delivered directly from a verified home kitchen',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    CartOrderCard(controller: controller),
                    CartCouponCard(
                      controller: controller,
                    ),
                    DeliveryInstructionCard(controller: controller),
                    AddressCard(
                      controller: controller,
                    ),
                    BillSummaryCard(
                      controller: controller,
                    ),
                    const TrustBanner(),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 180,
                      ),
                    ),
                  ]);
            }),
            Positioned(
              left: 16,
              right: 16,
              bottom: 80,
              child: CheckoutBottomBar(
                controller: controller,
              ),
            ),
          ],
        ),
        // body: Obx(() => controller.isLoading.value
        //     ? const Center(child: CircularProgressIndicator())
        //     : controller.cartItems.isEmpty
        //         ? Center(
        //             child: Column(
        //               mainAxisAlignment: MainAxisAlignment.center,
        //               children: [
        //                 Image.asset(
        //                   "assets/img/empty_cart_img.png",
        //                   height: 200,
        //                   width: 200,
        //                 ),
        //                 const Gap(16),
        //                 Text(
        //                   "${'No items added to basket yet'.tr}",
        //                   style: GoogleFonts.poppins(
        //                     fontSize: 16,
        //                     fontWeight: FontWeight.w500,
        //                     color: AppColors.text_color4,
        //                   ),
        //                 ),
        //               ],
        //             ),
        //           )
        //         : SingleChildScrollView(
        //             child: Padding(
        //               padding: const EdgeInsets.symmetric(
        //                   horizontal: 16.0, vertical: 8.0),
        //               child: Column(
        //                 crossAxisAlignment: CrossAxisAlignment.start,
        //                 children: [
        //                   Container(
        //                     padding: const EdgeInsets.all(16.0),
        //                     decoration: BoxDecoration(
        //                       color: AppColors.splashBackground,
        //                       borderRadius: BorderRadius.circular(8.0),
        //                     ),
        //                     child: Column(
        //                       crossAxisAlignment: CrossAxisAlignment.start,
        //                       children: [
        //                         Row(
        //                           mainAxisAlignment: MainAxisAlignment.start,
        //                           crossAxisAlignment: CrossAxisAlignment.start,
        //                           children: [
        //                             const Icon(Icons.shopping_cart),
        //                             const Gap(15),
        //                             Column(
        //                               crossAxisAlignment:
        //                                   CrossAxisAlignment.start,
        //                               children: [
        //                                 Text(
        //                                   '${'Order Review'.tr}',
        //                                   style: GoogleFonts.poppins(
        //                                     fontSize: 18,
        //                                     fontWeight: FontWeight.w600,
        //                                     color: AppColors.textPrimary,
        //                                   ),
        //                                 ),
        //                                 const Gap(0),
        //                                 Text(
        //                                   "${'Verify your quantity and place order'.tr}",
        //                                   style: GoogleFonts.poppins(
        //                                     fontSize: 12,
        //                                     fontWeight: FontWeight.w400,
        //                                     color: AppColors.text_color1,
        //                                   ),
        //                                 ),
        //                               ],
        //                             ),
        //                           ],
        //                         ),
        //                         const Gap(12),
        //                         Text(
        //                           controller.cartItems.isNotEmpty
        //                               ? controller.cartItems[0].food?.restaurant
        //                                       ?.name ??
        //                                   'Unknown Restaurant'
        //                               : 'No Restaurant',
        //                           style: GoogleFonts.poppins(
        //                             fontSize: 14,
        //                             fontWeight: FontWeight.w600,
        //                             color: AppColors.text_color4,
        //                           ),
        //                         ),
        //                       ],
        //                     ),
        //                   ),
        //                   if (controller.enjoy.value != 2) ...[
        //                     const Gap(10),
        //                     Container(
        //                       padding: const EdgeInsets.all(10.0),
        //                       decoration: BoxDecoration(
        //                         color: AppColors.splashBackground,
        //                         borderRadius: BorderRadius.circular(8.0),
        //                       ),
        //                       child: Row(
        //                         children: [
        //                           Icon(
        //                             Icons.timer,
        //                             color: AppColors.green2,
        //                           ),
        //                           const Gap(8),
        //                           Expanded(
        //                             child: RichText(
        //                               text: TextSpan(
        //                                 text:
        //                                     "${'Your food will be delivered in '.tr}",
        //                                 style: GoogleFonts.poppins(
        //                                   fontSize: 12,
        //                                   fontWeight: FontWeight.w400,
        //                                   color: AppColors.text_color4,
        //                                 ),
        //                                 children: [
        //                                   TextSpan(
        //                                     text:
        //                                         "${controller.averagePreparationTime.value}",
        //                                     style: GoogleFonts.poppins(
        //                                       fontSize: 12,
        //                                       fontWeight: FontWeight.w600,
        //                                       color: AppColors.text_color,
        //                                     ),
        //                                   ),
        //                                   TextSpan(
        //                                     text: "${'minutes'.tr}",
        //                                     style: GoogleFonts.poppins(
        //                                       fontSize: 12,
        //                                       fontWeight: FontWeight.w400,
        //                                       color: AppColors.text_color4,
        //                                     ),
        //                                   ),
        //                                 ],
        //                               ),
        //                             ),
        //                           ),
        //                         ],
        //                       ),
        //                     ),
        //                   ],
        //                   if (controller.enjoy.value == 2) const Gap(10),
        //                   if (controller.enjoy.value == 2)
        //                     Container(
        //                       padding: const EdgeInsets.all(10.0),
        //                       decoration: BoxDecoration(
        //                         color: AppColors.splashBackground,
        //                         borderRadius: BorderRadius.circular(8.0),
        //                       ),
        //                       child: Row(
        //                         children: [
        //                           Icon(
        //                             Icons.location_on,
        //                             color: AppColors.primary,
        //                           ),
        //                           const Gap(8),
        //                           Expanded(
        //                             child: RichText(
        //                               text: TextSpan(
        //                                 text:
        //                                     "${'Your order is arriving from '.tr}",
        //                                 style: GoogleFonts.poppins(
        //                                   fontSize: 12,
        //                                   fontWeight: FontWeight.w400,
        //                                   color: AppColors.text_color4,
        //                                 ),
        //                                 children: [
        //                                   TextSpan(
        //                                     text: controller
        //                                         .deliveryDistance.value,
        //                                     style: GoogleFonts.poppins(
        //                                       fontSize: 12,
        //                                       fontWeight: FontWeight.w600,
        //                                       color: AppColors.text_color,
        //                                     ),
        //                                   ),
        //                                   TextSpan(
        //                                     text: "${' Km'.tr}",
        //                                     style: GoogleFonts.poppins(
        //                                       fontSize: 12,
        //                                       fontWeight: FontWeight.w400,
        //                                       color: AppColors.text_color4,
        //                                     ),
        //                                   ),
        //                                 ],
        //                               ),
        //                             ),
        //                           ),
        //                         ],
        //                       ),
        //                     ),
        //                   const Gap(10),
        //                   // Dynamic cart items
        //                   ...controller.cartItems.map((item) => Container(
        //                         padding: const EdgeInsets.all(10.0),
        //                         margin: const EdgeInsets.only(bottom: 10.0),
        //                         decoration: BoxDecoration(
        //                           color: AppColors.splashBackground,
        //                           borderRadius: BorderRadius.circular(8.0),
        //                         ),
        //                         child: Row(
        //                           children: [
        //                             Container(
        //                               width: 60,
        //                               height:
        //                                   MediaQuery.of(context).size.height *
        //                                       0.07,
        //                               decoration: BoxDecoration(
        //                                 borderRadius:
        //                                     BorderRadius.circular(8.0),
        //                                 color: Colors.amber,
        //                                 image:
        //                                     item.food?.media.isNotEmpty == true
        //                                         ? DecorationImage(
        //                                             image: NetworkImage(item
        //                                                     .food!
        //                                                     .media
        //                                                     .first
        //                                                     .url ??
        //                                                 ''),
        //                                             fit: BoxFit.cover,
        //                                           )
        //                                         : null,
        //                               ),
        //                             ),
        //                             const Gap(8),
        //                             SizedBox(
        //                               width: 120,
        //                               child: Column(
        //                                 crossAxisAlignment:
        //                                     CrossAxisAlignment.start,
        //                                 children: [
        //                                   Text(
        //                                     item.food?.name ?? 'Unknown Item',
        //                                     overflow: TextOverflow.ellipsis,
        //                                     style: GoogleFonts.poppins(
        //                                       fontSize: 12,
        //                                       fontWeight: FontWeight.w400,
        //                                       color: AppColors.text_color4,
        //                                     ),
        //                                   ),
        //                                   Row(
        //                                     children: [
        //                                       CurrencyHelper.getCurrencySymbol(
        //                                         height: 12,
        //                                         width: 12,
        //                                         color: AppColors.text_color,
        //                                       ),
        //                                       Text(
        //                                         item.food?.price?.toString() ??
        //                                             '0',
        //                                         // NumberFormat.currency(
        //                                         //         locale: 'en_IN',
        //                                         //         symbol: '₹')
        //                                         //     .format(item.food?.price ?? 0),
        //                                         style: GoogleFonts.poppins(
        //                                           fontSize: 16,
        //                                           fontWeight: FontWeight.w600,
        //                                           color: AppColors.text_color,
        //                                         ),
        //                                       ),
        //                                     ],
        //                                   ),
        //                                 ],
        //                               ),
        //                             ),
        //                             Expanded(
        //                               child: Row(
        //                                 mainAxisAlignment:
        //                                     MainAxisAlignment.end,
        //                                 children: [
        //                                   IconButton(
        //                                     icon: const Icon(
        //                                         Icons.remove_circle_outline),
        //                                     onPressed: () {
        //                                       if (item.quantity! > 1) {
        //                                         controller.updateCartItem(
        //                                             item.id!,
        //                                             item.quantity! - 1);
        //                                       } else {
        //                                         controller
        //                                             .removeCartItem(item.id!);
        //                                       }
        //                                     },
        //                                   ),
        //                                   Text(
        //                                     "${item.quantity}",
        //                                     style: GoogleFonts.poppins(
        //                                       fontSize: 14,
        //                                       fontWeight: FontWeight.w600,
        //                                       color: AppColors.text_color,
        //                                     ),
        //                                   ),
        //                                   IconButton(
        //                                     icon: const Icon(
        //                                         Icons.add_circle_outline),
        //                                     onPressed: () {
        //                                       controller.updateCartItem(
        //                                           item.id!, item.quantity! + 1);
        //                                     },
        //                                   ),
        //                                   IconButton(
        //                                     icon: const Icon(
        //                                         Icons.delete_outline,
        //                                         color: Colors.red),
        //                                     onPressed: () {
        //                                       controller
        //                                           .removeCartItem(item.id!);
        //                                     },
        //                                   ),
        //                                 ],
        //                               ),
        //                             ),
        //                           ],
        //                         ),
        //                       )),
        //                   if (controller.enjoy.value == 2) ...[
        //                     const Gap(10),
        //                     Container(
        //                       padding: const EdgeInsets.all(10.0),
        //                       decoration: BoxDecoration(
        //                         color: AppColors.splashBackground,
        //                         borderRadius: BorderRadius.circular(8.0),
        //                       ),
        //                       child: Column(
        //                         crossAxisAlignment: CrossAxisAlignment.start,
        //                         children: [
        //                           Text(
        //                             "${'Select pre order time'.tr}",
        //                             style: GoogleFonts.poppins(
        //                               fontSize: 14,
        //                               fontWeight: FontWeight.w600,
        //                               color: AppColors.text_color4,
        //                             ),
        //                           ),
        //                           const Gap(10),
        //                           controller.deliverySlots.isNotEmpty
        //                               ? DropdownButtonFormField<String>(
        //                                   value: controller.deliverySlots
        //                                           .contains(controller
        //                                               .selectedPreOrderTime
        //                                               .value)
        //                                       ? controller
        //                                           .selectedPreOrderTime.value
        //                                       : null,
        //                                   dropdownColor:
        //                                       AppColors.splashBackground,
        //                                   alignment: Alignment.bottomCenter,
        //                                   onChanged: (String? newValue) {
        //                                     if (newValue != null) {
        //                                       controller
        //                                           .changePreOrderTime(newValue);
        //                                     }
        //                                   },
        //                                   items: controller.deliverySlots
        //                                       .map<DropdownMenuItem<String>>(
        //                                           (String time) {
        //                                     return DropdownMenuItem<String>(
        //                                       value: time,
        //                                       child: Text(
        //                                         time,
        //                                         style: GoogleFonts.poppins(
        //                                           fontSize: 12,
        //                                           fontWeight: FontWeight.w500,
        //                                           color: Colors.black,
        //                                         ),
        //                                       ),
        //                                     );
        //                                   }).toList(),
        //                                   decoration: const InputDecoration(
        //                                     contentPadding:
        //                                         EdgeInsets.symmetric(
        //                                             horizontal: 12,
        //                                             vertical: 8),
        //                                     filled: true,
        //                                     fillColor: Colors.white,
        //                                   ),
        //                                 )
        //                               : Text(
        //                                   "${'No available slots'.tr}",
        //                                   style: GoogleFonts.poppins(
        //                                     fontSize: 12,
        //                                     fontWeight: FontWeight.w500,
        //                                     color: Colors.grey,
        //                                   ),
        //                                 ),
        //                         ],
        //                       ),
        //                     ),
        //                   ],
        //                   // const Gap(03),
        //                   // coupon entry or removal control
        //                   Obx(() {
        //                     if (controller.couponAmount.value == 0) {
        //                       return Align(
        //                         alignment: Alignment.centerRight,
        //                         child: TextButton(
        //                           onPressed: () =>
        //                               _showCouponDialog(context, controller),
        //                           child: Text(
        //                             'Apply Coupon'.tr,
        //                             style: GoogleFonts.poppins(
        //                               fontSize: 14,
        //                               fontWeight: FontWeight.w600,
        //                               color: AppColors.primary,
        //                             ),
        //                           ),
        //                         ),
        //                       );
        //                     } else {
        //                       return Align(
        //                         alignment: Alignment.centerRight,
        //                         child: TextButton(
        //                           onPressed: () => controller.removeCoupon(),
        //                           child: Text(
        //                             'Remove Coupon'.tr,
        //                             style: GoogleFonts.poppins(
        //                               fontSize: 14,
        //                               fontWeight: FontWeight.w600,
        //                               color: Colors.red,
        //                             ),
        //                           ),
        //                         ),
        //                       );
        //                     }
        //                   }),
        //                   // Delivery Instructions TextField
        //                   Container(
        //                     padding: const EdgeInsets.all(16.0),
        //                     decoration: BoxDecoration(
        //                       color: AppColors.splashBackground,
        //                       borderRadius: BorderRadius.circular(8.0),
        //                     ),
        //                     child: Column(
        //                       crossAxisAlignment: CrossAxisAlignment.start,
        //                       children: [
        //                         Row(
        //                           children: [
        //                             Icon(
        //                               Icons.note_outlined,
        //                               color: AppColors.text_color,
        //                               size: 20,
        //                             ),
        //                             const Gap(8),
        //                             Text(
        //                               'Delivery Instructions',
        //                               style: GoogleFonts.poppins(
        //                                 fontSize: 14,
        //                                 fontWeight: FontWeight.w600,
        //                                 color: AppColors.text_color,
        //                               ),
        //                             ),
        //                           ],
        //                         ),
        //                         const Gap(10),
        //                         TextField(
        //                           controller:
        //                               controller.deliveryInstructionsController,
        //                           maxLines: 3,
        //                           decoration: InputDecoration(
        //                             hintText:
        //                                 'Add any special delivery instructions (optional)',
        //                             hintStyle: GoogleFonts.poppins(
        //                               fontSize: 12,
        //                               fontWeight: FontWeight.w400,
        //                               color: AppColors.text_color4,
        //                             ),
        //                             border: OutlineInputBorder(
        //                               borderRadius: BorderRadius.circular(8.0),
        //                               borderSide: BorderSide(
        //                                 color: AppColors.text_color4
        //                                     .withOpacity(0.3),
        //                               ),
        //                             ),
        //                             enabledBorder: OutlineInputBorder(
        //                               borderRadius: BorderRadius.circular(8.0),
        //                               borderSide: BorderSide(
        //                                 color: AppColors.text_color4
        //                                     .withOpacity(0.3),
        //                               ),
        //                             ),
        //                             focusedBorder: OutlineInputBorder(
        //                               borderRadius: BorderRadius.circular(8.0),
        //                               borderSide: BorderSide(
        //                                 color: AppColors.primaryColororange,
        //                                 width: 1.5,
        //                               ),
        //                             ),
        //                             contentPadding: const EdgeInsets.symmetric(
        //                               horizontal: 12,
        //                               vertical: 12,
        //                             ),
        //                             filled: true,
        //                             fillColor: Colors.white,
        //                           ),
        //                           style: GoogleFonts.poppins(
        //                             fontSize: 14,
        //                             fontWeight: FontWeight.w400,
        //                             color: AppColors.text_color,
        //                           ),
        //                         ),
        //                       ],
        //                     ),
        //                   ),

        //                   const Gap(20),
        //                   Container(
        //                     padding: const EdgeInsets.all(10.0),
        //                     decoration: BoxDecoration(
        //                       color: AppColors.splashBackground,
        //                       borderRadius: BorderRadius.circular(8.0),
        //                     ),
        //                     child: ExpansionTile(
        //                       minTileHeight: 30,
        //                       initiallyExpanded: true,
        //                       title: Text(
        //                         "${'Order details'.tr}",
        //                         style: GoogleFonts.poppins(
        //                           fontSize: 14,
        //                           fontWeight: FontWeight.w600,
        //                           color: AppColors.primary,
        //                         ),
        //                       ),
        //                       trailing: Icon(
        //                         Icons.keyboard_arrow_down_outlined,
        //                         color: AppColors.primary,
        //                       ),
        //                       children: [
        //                         _buildOrderItem("${'Subtotal'.tr}",
        //                             controller.subtotal.value.round().toString()
        //                             // NumberFormat.currency(
        //                             //         locale: 'en_IN', symbol: '₹')
        //                             //     .format(controller.subtotal.value)
        //                             ),
        //                         _buildOrderItem(
        //                             "${'Delivery Fees'.tr} | ${controller.deliveryDistance.value} ",
        //                             controller.porterDeliveryCharge.value
        //                                 .round()
        //                                 .toString()
        //                             // NumberFormat.currency(
        //                             //         locale: 'en_IN', symbol: '₹')
        //                             //     .format(
        //                             //         controller.deliveryCharge.value)
        //                             ),
        //                         _buildOrderItem(
        //                             "${'Taxes'.tr}",
        //                             controller.taxAmount.value
        //                                 .round()
        //                                 .toString()
        //                             // NumberFormat.currency(
        //                             //         locale: 'en_IN', symbol: '₹')
        //                             //     .format(controller.taxAmount.value)
        //                             ),
        //                         _buildOrderItem(
        //                             "${'Kitchen Charge'.tr}",
        //                             controller.kitchenChargeAmount.value
        //                                 .round()
        //                                 .toString()
        //                             // NumberFormat.currency(
        //                             //         locale: 'en_IN', symbol: '₹')
        //                             //     .format(controller
        //                             //         .kitchenChargeAmount.value)
        //                             ),
        //                         if (controller.couponAmount.value > 0)
        //                           _buildOrderItem("${'Coupon Discount'.tr}",
        //                               "-${controller.couponAmount.value.round().toString()}"),
        //                         // NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(controller.couponAmount.value)
        //                         DottedLine(
        //                           dashColor: AppColors.text_color4,
        //                           lineThickness: 1.0,
        //                           dashLength: 4.0,
        //                         ),
        //                         const Gap(5),
        //                         Padding(
        //                           padding: const EdgeInsets.symmetric(
        //                               horizontal: 12),
        //                           child: Row(
        //                             children: [
        //                               Icon(
        //                                 Icons.payments_outlined,
        //                                 color: AppColors.text_color,
        //                               ),
        //                               const Gap(8),
        //                               RichText(
        //                                 text: TextSpan(
        //                                   text: "${'To Pay'.tr}",
        //                                   style: GoogleFonts.poppins(
        //                                     fontSize: 14,
        //                                     fontWeight: FontWeight.w600,
        //                                     color: AppColors.text_color,
        //                                   ),
        //                                   children: [
        //                                     TextSpan(
        //                                       text:
        //                                           "\n${'Incl. all Taxes and Charges'.tr}",
        //                                       style: GoogleFonts.poppins(
        //                                         fontSize: 12,
        //                                         fontWeight: FontWeight.w400,
        //                                         color: AppColors.text_color4,
        //                                       ),
        //                                     ),
        //                                   ],
        //                                 ),
        //                               ),
        //                               const Spacer(),
        //                               Row(
        //                                 children: [
        //                                   CurrencyHelper.getCurrencySymbol(
        //                                     height: 12,
        //                                     width: 12,
        //                                     color: AppColors.text_color,
        //                                   ),
        //                                   Text(
        //                                     controller.total.value
        //                                         .round()
        //                                         .toString(),
        //                                     style: GoogleFonts.poppins(
        //                                       fontSize: 16,
        //                                       fontWeight: FontWeight.w600,
        //                                       color: AppColors.text_color,
        //                                     ),
        //                                   ),
        //                                 ],
        //                               ),
        //                             ],
        //                           ),
        //                         ),
        //                         const Gap(5),
        //                         DottedLine(
        //                           dashColor: AppColors.text_color4,
        //                           lineThickness: 1.0,
        //                           dashLength: 4.0,
        //                         ),
        //                         const Gap(5),
        //                         Padding(
        //                           padding: const EdgeInsets.symmetric(
        //                               horizontal: 12),
        //                           child: Row(
        //                             children: [
        //                               Icon(
        //                                 Icons.home_outlined,
        //                                 color: AppColors.text_color,
        //                               ),
        //                               const Gap(8),
        //                               SizedBox(
        //                                 width:
        //                                     MediaQuery.of(context).size.width *
        //                                         0.7,
        //                                 child: RichText(
        //                                   text: TextSpan(
        //                                     text:
        //                                         "${'Delivers to'.tr} ${controller.deliveryAddressType.value}",
        //                                     style: GoogleFonts.poppins(
        //                                       fontSize: 14,
        //                                       fontWeight: FontWeight.w600,
        //                                       color: AppColors.text_color,
        //                                     ),
        //                                     children: [
        //                                       TextSpan(
        //                                         text:
        //                                             "\n${controller.deliveryAddressText.value}",
        //                                         style: GoogleFonts.poppins(
        //                                           fontSize: 12,
        //                                           fontWeight: FontWeight.w400,
        //                                           color: AppColors.text_color4,
        //                                         ),
        //                                       ),
        //                                     ],
        //                                   ),
        //                                 ),
        //                               ),
        //                             ],
        //                           ),
        //                         ),
        //                         const Gap(5),
        //                       ],
        //                     ),
        //                   ),
        //                   const Gap(20),
        //                 ],
        //               ),
        //             ),
        //           )),
      ),
    );
  }

  Future<void> _showAddressModal(
      BuildContext context, CartController controller) async {
    if (controller.deliveryAddressId.value == null ||
        controller.deliveryAddressId.value == 0) {
      Get.snackbar(
          'Error', '${'Please add or select a delivery address with type'.tr}');
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddressSelectionModal(),
    ).then((_) {
      // Refresh cart details after the modal is closed
      Get.find<CartController>(tag: 'cart').fetchCart();
    });
    //  Get.find<CartController>(tag: 'cart').fetchCart();
  }

  Future<void> _showCouponDialog(
      BuildContext context, CartController controller) async {
    final TextEditingController _codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Apply Coupon'.tr),
        content: TextField(
          controller: _codeController,
          decoration: InputDecoration(
            hintText: 'Enter coupon code'.tr,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'.tr, style: TextStyle(color: Colors.grey)),
          ),
          InkWell(
            onTap: () {
              Navigator.pop(context);
              controller.applyCouponCode(_codeController.text.trim());
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Text(
                'Apply'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          )
          // ElevatedButton(

          //   onPressed: () {
          // Navigator.pop(context);
          // controller.applyCouponCode(_codeController.text.trim());
          //   },
          //   child: Text('Apply'.tr),
          // ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(String title, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.text_color4,
            ),
          ),
          Row(
            children: [
              CurrencyHelper.getCurrencySymbol(
                height: 12,
                width: 12,
                color: AppColors.text_color,
              ),
              Text(
                price,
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
    );
  }
}
