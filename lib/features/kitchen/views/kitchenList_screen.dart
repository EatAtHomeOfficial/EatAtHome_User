import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/home_controller.dart';
import '../../../core/controllers/kitchenlist_controller.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/custom_grid_container.dart';
import '../../../core/utils/widgets/animation_helpers.dart';
import 'package:get/get.dart';

import '../../dashboard/widgets/gridShimmerEffect.dart';

class KitchenListScreen extends StatelessWidget {
  const KitchenListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<KitchenListController>()) {
      Get.put(KitchenListController());
    }
    HomeController homeController = Get.find<HomeController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: FadeInAnimation(
          delay: const Duration(milliseconds: 50),
          duration: const Duration(milliseconds: 400),
          child: Text(
            "Delivery".tr,
            style:
                GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        centerTitle: true,
      ),
      body: GetBuilder<KitchenListController>(
        builder: (controller) {
          return Obx(() {
            return FadeInAnimation(
              delay: const Duration(milliseconds: 100),
              duration: const Duration(milliseconds: 500),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CustomScrollView(
                  controller: controller.scrollController,
                  slivers: [
                    SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.3,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (controller.isLoading.value &&
                              controller.kitchens.isEmpty) {
                            return GridShimmerEffect();
                          }
                          if (index >= controller.kitchens.length) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                          final kitchen = controller.kitchens[index];
                          return StaggeredAnimation(
                            index: index,
                            baseDuration: const Duration(milliseconds: 500),
                            staggerDelay: const Duration(milliseconds: 80),
                            child: HoverAnimation(
                              onTap: () {
                                Get.toNamed(
                                  AppRoutes.kitchenDetail,
                                  arguments: {
                                    "kitchen_id": kitchen.id,
                                    "isfromlist": true,
                                  },
                                );
                              },
                              scaleAmount: 0.96,
                              child: CustomGridContainer(
                                kitchenImg: kitchen.media.isNotEmpty
                                    ? kitchen.media[0].url ?? ''
                                    : '',
                                kitchenName: kitchen.name ?? '',
                                kitchenRatings: kitchen.rate ?? '',
                                kitchenDistance: '',
                                kitchenDistanceFuture:
                                    homeController.calculateDisplayDistance(
                                        kitchen.latitude!, kitchen.longitude!),
                                isClosed:
                                    false, // All kitchens in list are open (closed ones filtered out)
                                heroTag: 'kitchen_image_${kitchen.id}',
                              ),
                            ),
                          );
                        },
                        childCount: controller.kitchens.length +
                            (controller.isLoading.value &&
                                    controller.hasMore.value
                                ? 1
                                : 0),
                      ),
                    ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }
}
