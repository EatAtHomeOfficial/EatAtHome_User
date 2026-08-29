import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/controllers/kitchenDetail_controller.dart';
import '../../../core/data/models/kitchen_detailBy_category.dart';

class KitchenFoodSection extends StatelessWidget {
  final KitchenController controller;
  final SliverGrid Function(
    List<The9> items,
    KitchenController controller,
  ) buildFoodGrid;

  final Widget Function() buildFoodGridShimmer;

  final Widget Function() buildCurriesDivider;

  final Widget Function() buildEmptyState;

  const KitchenFoodSection({
    key,
    required this.controller,
    required this.buildEmptyState,
    required this.buildFoodGridShimmer,
    required this.buildCurriesDivider,
    required this.buildFoodGrid,
  });

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        //-------------------------------------------------------
        // Current Selected Category
        //-------------------------------------------------------

        Obx(() {
          if (controller.tabDataList.isEmpty) {
            return const SliverToBoxAdapter(
              child: SizedBox.shrink(),
            );
          }

          final categoryName = controller.isCurriesAndSidesSelected.value
              ? "Curries & Sides"
              : controller.tabDataList[controller.selectedTabIndex.value]
                  ['name'];

          final itemCount = controller.isCurriesAndSidesSelected.value
              ? (controller
                      .foodsByCategory[controller.curriesAndSidesCategoryId]
                      ?.length ??
                  0)
              : controller
                  .getFilteredItems(controller.selectedTabIndex.value)
                  .length;

          return SliverToBoxAdapter(
            child: _sectionTitle(categoryName ?? "", itemCount),
          );
        }),

        //-------------------------------------------------------
        // Existing Food Grid
        //-------------------------------------------------------

        Obx(() {
          if (controller.tabDataList.isEmpty) {
            return const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          final activeCategoryId = controller.isCurriesAndSidesSelected.value
              ? controller.curriesAndSidesCategoryId
              : (controller.activeCategoryId.value.isNotEmpty
                  ? controller.activeCategoryId.value
                  : controller.tabDataList[controller.selectedTabIndex.value]
                      ['categoryId']!);

          final items = controller.isCurriesAndSidesSelected.value
              ? (controller
                      .foodsByCategory[controller.curriesAndSidesCategoryId] ??
                  [])
              : controller.getFilteredItems(
                  controller.selectedTabIndex.value,
                );

          final isLoading = controller.isLoading[activeCategoryId] ?? false;

          if (isLoading && items.isEmpty) {
            return SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              sliver: buildFoodGridShimmer() as SliverGrid,
            );
          }

          if (items.isEmpty) {
            return SliverToBoxAdapter(
              child: buildEmptyState(),
            );
          }

          return buildFoodGrid(
            items,
            controller,
          );
        }),

        //-------------------------------------------------------
        // Curries Divider
        //-------------------------------------------------------

        Obx(() {
          final curriesItems = controller
                  .foodsByCategory[controller.curriesAndSidesCategoryId] ??
              [];

          if (controller.isCurriesAndSidesSelected.value ||
              curriesItems.isEmpty) {
            return const SliverToBoxAdapter(
              child: SizedBox.shrink(),
            );
          }

          return SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gap(10),
                // _sectionTitle(
                //   "Curries & Sides",
                // ),
                // Gap(10),
                buildCurriesDivider(),
              ],
            ),
          );
        }),

        //-------------------------------------------------------
        // Curries Grid
        //-------------------------------------------------------

        Obx(() {
          final curriesItems = controller
                  .foodsByCategory[controller.curriesAndSidesCategoryId] ??
              [];

          final isLoading =
              controller.isLoading[controller.curriesAndSidesCategoryId] ??
                  false;

          if (controller.isCurriesAndSidesSelected.value ||
              (curriesItems.isEmpty && !isLoading)) {
            return const SliverToBoxAdapter(
              child: SizedBox.shrink(),
            );
          }

          if (isLoading && curriesItems.isEmpty) {
            return SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              sliver: buildFoodGridShimmer() as SliverGrid,
            );
          }

          return SliverPadding(
            padding: const EdgeInsets.only(bottom: 20),
            sliver: buildFoodGrid(
              curriesItems,
              controller,
            ),
          );
        }),
      ],
    );
  }

  Widget _sectionTitle(String title, int itemCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        0,
        20,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                _mealIcon(title),
                height: 18,
                width: 18,
                // color: Colors.black87,
              ),
              Gap(10),
              Expanded(
                child: Text(
                  '$title · ($itemCount)',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Text(
            _mealSubtitle(title),
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w400,
            ),
          ),
          const Gap(6),
        ],
      ),
    );
  }

  String _mealIcon(String? name) {
    switch ((name ?? "").toLowerCase()) {
      case "breakfast":
        return "assets/img/tab_breakfast.png";

      case "lunch":
        return "assets/img/tab_lunch.png";

      case "snacks":
        return "assets/img/tab_snacks.png";

      case "dinner":
        return "assets/img/tab_dinner.png";

      default:
        return "assets/img/tab_breakfast.png";
    }
  }

  String _mealSubtitle(String? name) {
    switch ((name ?? "").toLowerCase()) {
      case "breakfast":
        return "Start your day with freshly prepared breakfast";

      case "lunch":
        return "Delicious homemade meals for your lunch";

      case "snacks":
        return "Freshly prepared snacks for your evening cravings";

      case "dinner":
        return "Wholesome dinners prepared fresh every evening";

      case "curries & sides":
        return "Fresh curries and sides prepared every day";

      default:
        return "Freshly prepared delicious homemade food";
    }
  }
}
