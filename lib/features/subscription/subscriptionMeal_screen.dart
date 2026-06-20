import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';

import '../../core/controllers/home_controller.dart';
import '../../core/controllers/subscription_controller.dart';
import '../../core/data/models/subscriptionDetail_model.dart';
import '../../core/data/services/location_service.dart';
import '../../core/utils/constants/app_color_constants.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/widgets/locationList_modal.dart';

class SubscriptionMealScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<SubscriptionController>();

    return Scaffold(
        backgroundColor: AppColors.splashBackground,
        body: Obx(() {
          if (ctrl.isLoadingMeals.value) {
            return const Center(child: CircularProgressIndicator());
          }
          return CustomScrollView(
            slivers: [
              _buildLocationHeader(context),

              // === PINNED TABBAR ===
              SliverAppBar(
                pinned: true,
                floating: true,
                backgroundColor: AppColors.splashBackground,
                elevation: 0,
                automaticallyImplyLeading: false,
                toolbarHeight: 30,
                flexibleSpace: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TabBar(
                    controller: ctrl.tabController,
                    onTap: (value) => ctrl.changeTabBarView(value),
                    tabs: [
                      Container(
                        width: MediaQuery.of(context).size.width / 3,
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Center(child: Text('${'Breakfast'.tr}')),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width / 3,
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Center(child: Text('${'Lunch'.tr}')),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width / 3,
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Center(child: Text('${'Dinner'.tr}')),
                      ),
                    ],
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
                  ),
                ),
              ),

              // === TAB CONTENT (AUTO REFRESHING) ===
              SliverToBoxAdapter(
                child: GetBuilder<SubscriptionController>(builder: (_) {
                  int index = ctrl.tabController.index;

                  if (index == 0) {
                    return _mealTypeContainers(
                      title: "${'Breakfast'.tr}",
                      price: ctrl.breakfastPrice,
                      menuList: ctrl.breakfastMenus,
                      count: ctrl.breakfastCount,
                      showMenu: ctrl.showBreakfastMenu,
                      iconPath:
                          "assets/img/subscription/breakfast_background.jpg",
                    );
                  } else if (index == 1) {
                    return _mealTypeContainers(
                      title: "${'Lunch'.tr}",
                      price: ctrl.lunchPrice,
                      menuList: ctrl.lunchMenus,
                      count: ctrl.lunchCount,
                      showMenu: ctrl.showLunchMenu,
                      iconPath: "assets/img/subscription/lunch_background.jpg",
                    );
                  } else {
                    return _mealTypeContainers(
                      title: "${'Dinner'.tr}",
                      price: ctrl.dinnerPrice,
                      menuList: ctrl.dinnerMenus,
                      count: ctrl.dinnerCount,
                      showMenu: ctrl.showDinnerMenu,
                      iconPath: "assets/img/subscription/dinner_background.jpg",
                    );
                  }
                }),
              ),

              // === PROCEED SECTION ===
              Obx(() => ctrl.hasMeals
                  ? SliverToBoxAdapter(
                      child: _buildSubscriptionSection(ctrl, context))
                  : const SliverToBoxAdapter(child: Gap(40)))
            ],
          );
        }));
  }

  void _showAddressModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddressSelectionModal(),
    );
  }

  Widget _buildLocationHeader(BuildContext context) {
    final homeCtrl = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController(initialTab: 0), permanent: true);
    final locationService = Get.find<LocationService>();

    return SliverToBoxAdapter(
      child: Column(
        children: [
          const Gap(40),
          CircleAvatar(
            radius: 62,
            backgroundColor: AppColors.primaryColororange,
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Colors.white,
              child: Icon(Icons.location_on_sharp,
                  size: 60, color: AppColors.primaryColororange),
            ),
          ),
          const Gap(16),
          Text('${'Delivering to'.tr}',
              style:
                  GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600])),
          const Gap(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_on,
                  size: 20, color: AppColors.primaryColororange),
              const Gap(8),
              SizedBox(
                width: 250,
                child: Obx(() {
                  final address = homeCtrl.selectedAddress.value;
                  final fullAddress = (address?['fullAddress'] ??
                          locationService.currentAddress.value ??
                          'Select location')
                      .toString();

                  return Text(
                    fullAddress,
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  );
                }),
              ),
              const Gap(8),
              InkWell(
                onTap: () => _showAddressModal(context),
                child: Icon(Icons.edit_square,
                    size: 20, color: AppColors.primaryColororange),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () {
              homeCtrl.setCurrentLocationAsDefault();
            },
            icon: const Icon(Icons.my_location, size: 16, color: Colors.black),
            label: Text('${'Use Current Location'.tr}',
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.black)),
          ),
          const Gap(20),
        ],
      ),
    );
  }

  Widget _mealTypeContainers(
      {required String title,
      required String price,
      required List menuList,
      required RxInt count,
      required RxBool showMenu,
      required String iconPath}) {
    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(iconPath,
                      width: 80, height: 80, fit: BoxFit.cover),
                ),
                const Gap(10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset("assets/img/veg_icon.png",
                            height: 20, width: 25),
                        const Gap(6),
                        Text(title,
                            style: GoogleFonts.poppins(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const Gap(6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Row(
                              children: [
                                CurrencyHelper.getCurrencySymbol(
                                  height: 15,
                                  width: 15,
                                  color: AppColors.primary,
                                ),
                                Text(
                                  "$price",
                                  style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary),
                                ),
                              ],
                            ),
                            const Gap(6),
                            Text(
                              "${'99 /day'.tr}",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600],
                                decoration: TextDecoration.lineThrough,
                                decorationThickness: 2,
                              ),
                            ),
                          ],
                        ),
                        const Gap(4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.green2),
                            color: AppColors.green2.withOpacity(0.1),
                          ),
                          child: Row(
                            children: [
                              CurrencyHelper.getCurrencySymbol(
                                height: 10,
                                width: 10,
                                color: AppColors.green2,
                              ),
                              Text(
                                "${'10 saved'.tr}",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.green2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            const Gap(10),

            // COUNTER + MENU BUTTON
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _circleButton(Icons.remove, () {
                      count.value = (count.value - 1).clamp(0, 10);
                    }),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Obx(() => Text(
                            count.value.toString(),
                            style: GoogleFonts.poppins(
                                fontSize: 22, fontWeight: FontWeight.bold),
                          )),
                    ),
                    _circleButton(Icons.add, () {
                      count.value = (count.value + 1).clamp(0, 10);
                    }),
                  ],
                ),

                // --- MENU BUTTON ---
                Obx(
                  () => InkWell(
                    onTap: () => showMenu.value = !showMenu.value,
                    child: Row(
                      children: [
                        Text("${'View Menu'.tr}",
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary)),
                        Icon(
                          showMenu.value
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),

            // MENU DROPDOWN
            Obx(() => AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  child: showMenu.value
                      ? Container(
                          height: 150,
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColororange.withOpacity(.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: menuList.length,
                            itemBuilder: (_, i) => _menuCard(menuList[i]),
                          ),
                        )
                      : const SizedBox.shrink(),
                ))
          ],
        ),
      ),
    );
  }

  Widget _menuCard(Menu item) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(05),
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_month_outlined, color: AppColors.primary),
              Text(item.day ?? "",
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary)),
            ],
          ),
          // const Gap(6),
          Text("(${item.daysnumber ?? ""})",
              textAlign: TextAlign.center,
              overflow: TextOverflow.clip,
              style: GoogleFonts.poppins(fontSize: 12)),
          const Gap(6),
          Text(item.name ?? "",
              textAlign: TextAlign.center,
              overflow: TextOverflow.clip,
              style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(item.chutneys ?? "",
                textAlign: TextAlign.center,
                overflow: TextOverflow.clip,
                style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primaryColororange,
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _buildSubscriptionSection(
      SubscriptionController ctrl, BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 14, offset: Offset(0, 6))
        ],
      ),
      child: Column(
        children: [
          // Duration Radios - Dynamic from API
          Obx(() {
            final durationOptions =
                ctrl.subscriptionDetail.value?.data?.durationOptions ?? [];
            if (durationOptions.isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: durationOptions.map((option) {
                    return Flexible(
                      child: _radio(option.label ?? '', option.label ?? ''),
                    );
                  }).toList(),
                ),
                const Gap(12),
                // Duration Description Container
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: AppColors.primaryColororange, width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      _getDurationText(ctrl.selectedDuration.value),
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColororange,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),

          const Gap(16),

          CheckboxListTile(
            value: ctrl.excludeWeekends.value,
            title: Text("${'Exclude Saturday & Sunday'.tr}",
                style: GoogleFonts.poppins(fontSize: 15)),
            onChanged: (v) {
              ctrl.excludeWeekends.value = v!;
              // Recalculate date range when exclude weekends is toggled
              ctrl.updateDateRangeForExcludeWeekends();
            },
            activeColor: AppColors.primaryColororange,
          ),

          const Gap(16),

          ElevatedButton.icon(
            onPressed: () => ctrl.openCalendar(context),
            icon:
                const Icon(Icons.calendar_today, size: 20, color: Colors.white),
            label: Text("${'Choose your dates'.tr}",
                style: GoogleFonts.poppins(fontSize: 15, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColororange,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),

          const Gap(16),

          Obx(() => ctrl.selectedDateRange.value != null
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColorLiteorange.withOpacity(.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${_format(ctrl.selectedDateRange.value!.start)} → ${_format(ctrl.selectedDateRange.value!.end)}",
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange.shade900),
                  ),
                )
              : Text("${'No dates selected'.tr}",
                  style: GoogleFonts.poppins(color: Colors.grey[600]))),

          const Gap(28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: ctrl.selectedDateRange.value == null
                  ? null
                  : () async {
                      if (!ctrl.ensureAddressSelected(context)) return;
                      await ctrl.createSubscription(context);
                      // Navigation can be moved to controller once API is confirmed
                      // Get.toNamed(AppRoutes.subscriptionCart);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColororange,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: Text("${'Proceed'.tr}",
                  style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _radio(String value, String label) {
    final ctrl = Get.find<SubscriptionController>();

    return Obx(() => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Radio<String>(
              value: value,
              groupValue: ctrl.selectedDuration.value,
              activeColor: AppColors.primaryColororange,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
              onChanged: (v) {
                ctrl.selectedDuration.value = v!;
                // Find the corresponding option and set the ID
                final options =
                    ctrl.subscriptionDetail.value?.data?.durationOptions ?? [];
                final opt = options.firstWhereOrNull((o) => o.label == v);
                if (opt != null) {
                  ctrl.selectedDurationOptionId.value = opt.id;
                }
                // Auto-select date range when duration changes
                ctrl.autoSelectDateRange();
              },
            ),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis),
          ],
        ));
  }

  String _format(DateTime date) => DateFormat('dd MMM yyyy').format(date);

  String _getDurationText(String selectedDuration) {
    if (selectedDuration.isEmpty) {
      return '';
    }
    if (selectedDuration.contains('0-3 days')) {
      return '3 Days Trial';
    } else if (selectedDuration.contains('Weekly')) {
      return '7 Days';
    } else if (selectedDuration.contains('Monthly')) {
      return '30 Days';
    }
    return '';
  }
}
