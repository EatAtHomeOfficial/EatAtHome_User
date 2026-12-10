import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import '../../../core/controllers/favouites_controller.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FavouritesController controller =
        Get.isRegistered<FavouritesController>()
            ? Get.find<FavouritesController>()
            : Get.put<FavouritesController>(FavouritesController());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.background,
        title: Text(
          '${'Favourites'.tr}',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            pinned: true,
            automaticallyImplyLeading: false,
            title: Obx(() => TabBar(
                  controller: controller.tabController,
                  labelColor: AppColors.splashBackground,
                  unselectedLabelColor: AppColors.primary,
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    // color: AppColors.primary.withOpacity(0.2),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryColororange,
                        AppColors.primaryColorLiteorange,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  dividerColor: Colors.transparent,
                  labelPadding: EdgeInsets.zero,
                  tabs: [
                    Container(
                      width: MediaQuery.of(context).size.width / 2,
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Center(child: Text('${'Kitchens'.tr}')),
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width / 2,
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Center(child: Text('${'Foods'.tr}')),
                    ),
                  ],
                )),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: controller.onSearch,
                decoration: InputDecoration(
                  hintText: '${'Search favorites...'.tr}',
                  hintStyle: GoogleFonts.poppins(
                    color: AppColors.greyColor,
                  ),
                  prefixIcon: Icon(Icons.search, color: AppColors.greyColor),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          Obx(() => controller.isLoading.value
              ? SliverToBoxAdapter(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                )
              : SliverFillRemaining(
                  child: controller.selectedTabIndex.value == 0
                      ? _buildKitchenGrid(context, controller)
                      : _buildFoodGrid(context, controller),
                )),
        ],
      ),
    );
  }

  Widget _buildKitchenGrid(
      BuildContext context, FavouritesController controller) {
    return Obx(() {
      if (controller.filteredKitchens.isEmpty) {
        return Center(
          child: Text(
            '${'No favorite kitchens found'.tr}',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: AppColors.greyColor,
            ),
          ),
        );
      }
      return GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 1.0,
        ),
        itemCount: controller.filteredKitchens.length,
        itemBuilder: (context, index) {
          final kitchen = controller.filteredKitchens[index];
          return InkWell(
            onTap: () {
              Get.toNamed(
                AppRoutes.kitchenDetail,
                arguments: {"kitchen_id": kitchen.id},
              );
            },
            child: Card(
              elevation: 10,
              color: AppColors.splashBackground,
              surfaceTintColor: AppColors.splashBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8.0)),
                          child: kitchen.image != null
                              ? Image.network(
                                  kitchen.image!,
                                  cacheWidth:
                                      (MediaQuery.sizeOf(context).width /
                                              2 *
                                              MediaQuery.devicePixelRatioOf(
                                                  context))
                                          .ceil(),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                    Icons.broken_image,
                                    size: 50,
                                    color: AppColors.greyColor,
                                  ),
                                )
                              : Icon(
                                  Icons.broken_image,
                                  size: 50,
                                  color: AppColors.greyColor,
                                ),
                        ),
                        Positioned(
                            top: 8.0,
                            right: 8.0,
                            child: Container(
                              padding: const EdgeInsets.all(4.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primaryColororange,
                                    AppColors.primaryColorLiteorange,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Icon(
                                Icons.favorite,
                                color: AppColors.splashBackground,
                              ),
                            )
                            // child: IconButton(
                            //   icon: Icon(
                            //     Icons.favorite,
                            //     color: AppColors.primary,
                            //   ),
                            //   onPressed: () => controller.removeFavorite(
                            //     kitchen.favoriteId ?? 0,
                            //     isKitchen: true,
                            //     itemId: kitchen.restaurantId,
                            //   ),
                            // ),
                            ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kitchen.name ?? 'Unknown',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          kitchen.description ?? 'Unknown',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildFoodGrid(BuildContext context, FavouritesController controller) {
    return Obx(() {
      if (controller.filteredFoods.isEmpty) {
        return Center(
          child: Text(
            '${'No favorite foods found'.tr}',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: AppColors.greyColor,
            ),
          ),
        );
      }
      return GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 10.0,
          childAspectRatio: 0.80,
        ),
        itemCount: controller.filteredFoods.length,
        itemBuilder: (context, index) {
          final food = controller.filteredFoods[index];
          Logger().d(food.kitchenId);
          return InkWell(
            onTap: () {
              Get.toNamed(
                AppRoutes.kitchenDetail,
                arguments: {"kitchen_id": food.kitchenId},
              );
            },
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              color: AppColors.splashBackground,
              surfaceTintColor: AppColors.splashBackground,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8.0)),
                          child: food.image != null
                              ? Image.network(
                                  food.image!,
                                  cacheWidth:
                                      (MediaQuery.sizeOf(context).width /
                                              2 *
                                              MediaQuery.devicePixelRatioOf(
                                                  context))
                                          .ceil(),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                    Icons.broken_image,
                                    size: 50,
                                    color: AppColors.greyColor,
                                  ),
                                )
                              : Icon(
                                  Icons.broken_image,
                                  size: 50,
                                  color: AppColors.greyColor,
                                ),
                        ),
                        Positioned(
                          top: 8.0,
                          right: 8.0,
                          child: IconButton(
                            icon: Icon(
                              Icons.favorite,
                              color: AppColors.primary,
                            ),
                            onPressed: () => controller.removeFavorite(
                              food.favoriteId ?? 0,
                              isKitchen: false,
                              itemId: food.id,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0),
                    child: Text(
                      food.name ?? 'Unknown',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8.0, 4.0, 8.0, 8.0),
                    child: Text(
                      food.description ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.greyColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}
