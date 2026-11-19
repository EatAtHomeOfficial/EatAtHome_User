import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:logger/web.dart';
import '../../../core/controllers/kitchenDetail_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../widget/kitchen_background_image.dart';

import '../widget/kitchen_bottom_cart.dart';
import '../widget/kitchen_main_container.dart';

class KitchenDetailScreen extends StatefulWidget {
  const KitchenDetailScreen({Key? key}) : super(key: key);

  @override
  State<KitchenDetailScreen> createState() => _KitchenDetailScreenState();
}

class _KitchenDetailScreenState extends State<KitchenDetailScreen> {
  late final int kitchenId;
  late final KitchenController controller;

  @override
  void initState() {
    super.initState();
    kitchenId = Get.arguments?['kitchen_id'] ?? 293;
    final controllerTag = 'kitchen_$kitchenId';
    final wasRegistered =
        Get.isRegistered<KitchenController>(tag: controllerTag);
    controller = wasRegistered
        ? Get.find<KitchenController>(tag: controllerTag)
        : Get.put(KitchenController(), tag: controllerTag);

    if (wasRegistered) {
      controller.loadCoupons(kitchenId);
    }
  }

  void _showOutsideDeliveryRangePopup(BuildContext context) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_off,
                size: 64,
                color: AppColors.primaryColororange,
              ),
              const Gap(16),
              Text(
                'Outside Delivery Range'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap(12),
              Text(
                'This kitchen is beyond 10 km from your selected address. Delivery is not available for this location.'
                    .tr,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.greyColor,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap(24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColororange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'OK'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Future<String>? kitchenDistanceFuture =
        Get.arguments?['kitchen_distance_future'];

    return Obx(() {
      if (controller.isKitchenLoading.value) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      if (controller.kitchen.value == null) {
        return const Scaffold(
          body: Center(child: Text('Failed to load kitchen details')),
        );
      }

      final kitchenData = controller.kitchen.value!.data!;
      Logger().i('Kitchen Data: ${kitchenData.preprationTime}');
      Logger().i('Kitchen isveg: ${kitchenData.isVeg}');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (controller.shouldShowDeliveryRangePopup) {
          controller.markDeliveryRangePopupShown();
          _showOutsideDeliveryRangePopup(context);
        }
      });
      return Scaffold(
        backgroundColor: const Color(0xffF7F7F7),
        body: SafeArea(
          top: false,
          child: Stack(
            children: [
              Column(
                children: [
                  SizedBox(
                    height: 100,
                    width: double.infinity,
                    child: KitchenBackgroundImage(
                      controller: controller,
                      kitchen: kitchenData,
                      kitchenId: kitchenId,
                    ),
                  ),
                  Expanded(
                    child: KitchenMainContainer(
                      controller: controller,
                      kitchen: kitchenData,
                      kitchenId: kitchenId,
                      kitchenDistanceFuture: kitchenDistanceFuture,
                    ),
                  ),
                ],
              ),
              KitchenBottomCart(controller: controller),
            ],
          ),
        ),
      );
    });
  }
}
