import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/search_controller.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  late SearchControllers controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put<SearchControllers>(SearchControllers());
    // Sync text field with search query
    _searchController.addListener(() {
      if (_searchController.text != controller.searchQuery.value) {
        // Only update if different to avoid loops
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        shrinkWrap: true,
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            automaticallyImplyLeading: false,
            pinned: true,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'Search'.tr}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      '${'Nearby'.tr}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.greyColor,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(Icons.close, color: AppColors.primary),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Obx(() {
                // Sync text field with search query
                if (_searchController.text != controller.searchQuery.value) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _searchController.text = controller.searchQuery.value;
                  });
                }
                return TextField(
                  controller: _searchController,
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      controller.search(value.trim());
                    }
                  },
                  decoration: InputDecoration(
                    hintText: '${'Search kitchens or foods...'.tr}',
                    hintStyle: GoogleFonts.poppins(
                      color: AppColors.greyColor,
                    ),
                    prefixIcon: Icon(Icons.search, color: AppColors.greyColor),
                    suffixIcon: controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: AppColors.greyColor),
                            onPressed: () {
                              _searchController.clear();
                              controller.searchQuery.value = '';
                              controller.search('');
                            },
                          )
                        : const SizedBox.shrink(),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide.none,
                    ),
                  ),
                );
              }),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(top: 16.0, left: 12, right: 12),
            sliver: SliverToBoxAdapter(
              // backgroundColor: AppColors.background,
              // automaticallyImplyLeading: false,
              // pinned: true,
              // toolbarHeight: 25,
              child: Obx(() => TabBar(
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
                    // indicator: UnderlineTabIndicator(
                    //   borderSide: BorderSide(
                    //     color: AppColors.primary,
                    //     width: 2.0,
                    //   ),
                    //   insets: EdgeInsets.symmetric(horizontal: 16.0),
                    // ),
                    dividerColor: Colors.transparent,
                    labelPadding: EdgeInsets.zero,
                    tabs: [
                      Container(
                        width: MediaQuery.of(context).size.width / 2,
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: Center(child: Text('${'Kitchens'.tr}')),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width / 2,
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: Center(child: Text('${'Foods'.tr}')),
                      ),
                    ],
                  )),
            ),
          ),
          Obx(() => controller.selectedTabIndex.value == 1
              ? SliverPadding(
                  padding: const EdgeInsets.only(top: 16.0),
                  sliver: SliverToBoxAdapter(
                    // backgroundColor: AppColors.background,
                    // automaticallyImplyLeading: false,
                    // pinned: true,

                    child: TabBar(
                      controller: controller.foodTabController,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: AppColors.greyColor,
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),

                      unselectedLabelStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      //       indicator:BoxDecoration(

                      //   borderRadius: BorderRadius.circular(8.0),
                      //   // color: AppColors.primary.withOpacity(0.2),
                      //   gradient: LinearGradient(
                      //     colors: [
                      //       AppColors.primaryColororange,
                      //       AppColors.primaryColorLiteorange,
                      //     ],
                      //     begin: Alignment.centerLeft,
                      //     end: Alignment.centerRight,
                      //   ),
                      // ),

                      indicator: UnderlineTabIndicator(
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 2.0,
                        ),
                        insets: EdgeInsets.symmetric(horizontal: 16.0),
                      ),
                      dividerColor: Colors.transparent,
                      tabs: controller.foodTabMap.values
                          .map((category) => Tab(text: category))
                          .toList(),
                    ),
                  ),
                )
              : const SliverToBoxAdapter(child: SizedBox.shrink())),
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
                      ? _buildKitchenGrid(controller)
                      : _buildFoodGrid(controller),
                )),
        ],
      ),
    );
  }

  Widget _buildKitchenGrid(SearchControllers controller) {
    return Obx(() {
      if (controller.filteredKitchens.isEmpty) {
        return Center(
          child: Text(
            '${'No kitchens found'.tr}',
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
          childAspectRatio: 0.75,
        ),
        itemCount: controller.filteredKitchens.length,
        itemBuilder: (context, index) {
          final kitchen = controller.filteredKitchens[index];
          return GestureDetector(
            onTap: () => Get.toNamed(
              AppRoutes.kitchenDetail,
              arguments: {
                "kitchen_id": kitchen.id,
                "isfromlist": true,
              },
            ),
            child: Card(
              elevation: 2,
              color: AppColors.splashBackground,
              surfaceTintColor: AppColors.splashBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8.0)),
                      child: kitchen.media?.isNotEmpty ?? false
                          ? CachedNetworkImage(
                              imageUrl: kitchen.media!.first.url!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              placeholder: (context, url) => Container(
                                color: AppColors.greyColor,
                                child: const Center(
                                    child: CircularProgressIndicator()),
                              ),
                              errorWidget: (context, url, error) => Icon(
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
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0),
                    child: Text(
                      kitchen.name ?? 'Unknown',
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
                    child: Row(
                      children: List.generate(5, (i) {
                        return Icon(
                          i <
                                  (double.tryParse(kitchen.rate ?? '0') ?? 0)
                                      .round()
                              ? Icons.star
                              : Icons.star_border,
                          color: AppColors.primary,
                          size: 16,
                        );
                      }),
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

  Widget _buildFoodGrid(SearchControllers controller) {
    return Obx(() {
      if (controller.filteredFoods.isEmpty) {
        return Center(
          child: Text(
            '${'No foods found'.tr}',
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
          childAspectRatio: 0.65,
        ),
        itemCount: controller.filteredFoods.length,
        itemBuilder: (context, index) {
          final food = controller.filteredFoods[index];
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(8.0)),
                    child: food.media?.isNotEmpty ?? false
                        ? CachedNetworkImage(
                            imageUrl: food.media!.first.url!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            placeholder: (context, url) => Container(
                              color: AppColors.greyColor,
                              child: const Center(
                                  child: CircularProgressIndicator()),
                            ),
                            errorWidget: (context, url, error) => Icon(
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
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0),
                  child: Text(
                    food.restaurant?.name ?? 'Unknown',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.greyColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8.0, 4.0, 8.0, 0),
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Row(
                      //   children: List.generate(5, (i) {
                      //     return Icon(
                      //       i < (double.tryParse(food. ?? '0') ?? 0).round()
                      //           ? Icons.star
                      //           : Icons.star_border,
                      //       color: AppColors.primary,
                      //       size: 16,
                      //     );
                      //   }),
                      // ),
                      Row(
                        children: [
                          CurrencyHelper.getCurrencySymbol(
                            height: 12,
                            width: 12,
                            color: AppColors.primary,
                          ),
                          Text(
                            '${food.price?.toStringAsFixed(2) ?? '0.00'}',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
