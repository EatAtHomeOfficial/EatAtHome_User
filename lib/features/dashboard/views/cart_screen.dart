import '../cart_widgets/cart_rewards_card.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../../core/controllers/cart_controller.dart';
import '../cart_widgets/address_card.dart';
import '../cart_widgets/bill_summary_card.dart';
import '../cart_widgets/cart_coupon_card.dart';
import '../cart_widgets/cart_kitchen_card.dart';
import '../cart_widgets/cart_order_card.dart';
import '../cart_widgets/checkout_bottom_bar.dart';
import '../cart_widgets/checkout_header.dart';
import '../cart_widgets/checkout_progress.dart';
import '../cart_widgets/empty_cart_widget.dart';
import '../cart_widgets/trust_banner.dart';

/// CartScreen displays the customer cart, bill summary, and triggers order placement.
/// India checkout opens the Cashfree SDK after creating the order and session.
/// SDK callbacks update the order payment status or show the payment error popup.
class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Ensure CartController is initialized
    if (!Get.isRegistered<CartController>(tag: 'cart')) {
      Get.put<CartController>(CartController(), tag: 'cart');
    }
    return GetBuilder<CartController>(
      tag: 'cart',
      builder: (controller) => Scaffold(
        backgroundColor: Color(0xFFFDFBFA),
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
                            '🥘 cooking starts after order is conformed',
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
                    // DeliveryInstructionCard(controller: controller),
                    AddressCard(
                      controller: controller,
                    ),
                    CartRewardsCard(controller: controller),
                    CartCouponCard(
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
      ),
    );
  }
}
