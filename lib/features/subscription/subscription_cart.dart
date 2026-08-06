import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../core/controllers/home_controller.dart';
import '../../core/controllers/subscription_controller.dart';
import '../../core/data/services/location_service.dart';
import '../../core/utils/constants/app_color_constants.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/widgets/locationList_modal.dart';

class SubscriptionCart extends StatefulWidget {
  const SubscriptionCart({Key? key}) : super(key: key);

  @override
  State<SubscriptionCart> createState() => _SubscriptionCartState();
}

class _SubscriptionCartState extends State<SubscriptionCart> {
  int? _lastPopulatedSubscriptionId;
  String? _lastPopulatedUpdatedAt;

  @override
  void initState() {
    super.initState();
    // Defer the calls until after the build phase completes
    // This prevents setState() or markNeedsBuild() errors during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = Get.isRegistered<SubscriptionController>(tag: 'subscription')
          ? Get.find<SubscriptionController>(tag: 'subscription')
          : Get.put(SubscriptionController(),
              tag: 'subscription', permanent: true);
      // fetch latest pending subscription and duration options
      ctrl.fetchPendingSubscription();
      // Only fetch meals if we don't already have subscription detail data
      if (ctrl.subscriptionDetail.value == null) {
        ctrl.fetchSubscriptionMeals();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<SubscriptionController>(tag: 'subscription')
        ? Get.find<SubscriptionController>(tag: 'subscription')
        : Get.put(SubscriptionController(),
            tag: 'subscription', permanent: true);

    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColororange,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          '${'Subscription Cart'.tr}',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          Obx(() {
            final isEdit = ctrl.isEditMode.value;
            return TextButton(
              onPressed: () => ctrl.setEditMode(!isEdit),
              child: Text(
                isEdit ? '${'Done'.tr}' : '${'Edit'.tr}',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          })
        ],
      ),
      body: Obx(() {
        if (ctrl.isLoadingPendingSubscription.value ||
            ctrl.isLoadingMeals.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final subscription = ctrl.pendingSubscription.value;
        if (subscription == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined,
                    size: 80, color: Colors.grey[400]),
                const Gap(16),
                Text(
                  '${'No pending subscription'.tr}',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    color: Colors.grey[600],
                  ),
                ),
                const Gap(8),
                Text(
                  '${'Create a subscription to see it here'.tr}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        // populate editable fields whenever subscription data changes
        // Track by both ID and updated_at timestamp to detect edits to the same subscription
        final currentSubId = subscription.id;
        final currentUpdatedAt = subscription.updatedAt;

        if (currentSubId != _lastPopulatedSubscriptionId ||
            currentUpdatedAt != _lastPopulatedUpdatedAt) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              ctrl.populateFromPendingSubscription(subscription);
              setState(() {
                _lastPopulatedSubscriptionId = currentSubId;
                _lastPopulatedUpdatedAt = currentUpdatedAt;
              });
            }
          });
        }

        return CustomScrollView(
          slivers: [
            _buildLocationHeader(context),
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Meal Type Cards with editable quantity
                    ...[
                      {
                        'title': '${'Breakfast'.tr}',
                        'qty': ctrl.breakfastCount,
                        'vegSelected': ctrl.breakfastIsVeg,
                        'icon':
                            'assets/img/subscription/breakfast_background.jpg'
                      },
                      {
                        'title': '${'Lunch'.tr}',
                        'qty': ctrl.lunchCount,
                        'vegSelected': ctrl.lunchIsVeg,
                        'icon': 'assets/img/subscription/lunch_background.jpg'
                      },
                      {
                        'title': '${'Dinner'.tr}',
                        'qty': ctrl.dinnerCount,
                        'vegSelected': ctrl.dinnerIsVeg,
                        'icon': 'assets/img/subscription/dinner_background.jpg'
                      },
                    ]
                        .where((item) =>
                            ctrl.isEditMode.value ||
                            (item['qty'] as RxInt).value >
                                0) // show all in edit mode, otherwise only with qty > 0
                        .map((item) => _buildMealCardEditable(
                              title: item['title'] as String,
                              quantityRx: item['qty'] as RxInt,
                              vegSelected: item['vegSelected'] as RxBool,
                              iconPath: item['icon'] as String,
                            ))
                        .toList(),

                    const Gap(16),

                    // Duration selector & exclude weekends
                    _buildDurationSelector(ctrl),
                    const Gap(12),
                    _buildExcludeWeekendToggle(ctrl),

                    const Gap(16),

                    // Date selector
                    _buildDateSelector(ctrl, context),

                    const Gap(16),

                    // User Instructions Card
                    _buildUserInstructionsCard(),

                    const Gap(16),

                    // Payment Summary Card (uses existing totals; backend will recalc after update)
                    _buildPaymentSummaryCard(context, subscription),

                    const Gap(20),
                    Obx(() {
                      if (!ctrl.isEditMode.value) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                if (!ctrl.ensureAddressSelected(context)) {
                                  return;
                                }
                                await ctrl.createSubscription(context,
                                    fromCart: true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColororange,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Update Subscription',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const Gap(20),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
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
          const Gap(20),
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
          Text('Delivering to',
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
          const Gap(20),
        ],
      ),
    );
  }

  Widget _buildMealCardEditable({
    required String title,
    required RxInt quantityRx,
    required RxBool vegSelected,
    required String iconPath,
  }) {
    return Obx(
      () => Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  iconPath,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey[300],
                    child: Icon(Icons.restaurant, size: 40),
                  ),
                ),
              ),
              const Gap(10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Obx(
                          () => Image.asset(
                            vegSelected.value
                                ? "assets/img/veg_icon.png"
                                : "assets/img/non_veg_icon.png",
                            height: 20,
                            width: 25,
                          ),
                        ),
                        const Gap(6),
                        Text(
                          title,
                          style: GoogleFonts.poppins(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Gap(8),
                    Row(
                      children: [
                        Icon(Icons.restaurant_menu,
                            size: 16, color: Colors.grey[600]),
                        const Gap(4),
                        Text(
                          'Quantity: ${quantityRx.value}',
                          style: GoogleFonts.poppins(
                              fontSize: 14, color: Colors.grey[700]),
                        ),
                        const Spacer(),
                        if (Get.find<SubscriptionController>(
                                tag: 'subscription')
                            .isEditMode
                            .value)
                          _buildQuantityButtons(quantityRx),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantityButtons(RxInt quantityRx) {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            if (quantityRx.value > 0) quantityRx.value--;
          },
          icon: const Icon(Icons.remove_circle_outline),
          color: AppColors.primaryColororange,
        ),
        Text(
          quantityRx.value.toString(),
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
          onPressed: () => quantityRx.value++,
          icon: const Icon(Icons.add_circle_outline),
          color: AppColors.primaryColororange,
        ),
      ],
    );
  }

  Widget _buildDurationSelector(SubscriptionController ctrl) {
    final options = ctrl.subscriptionDetail.value?.data?.durationOptions ?? [];
    if (options.isEmpty) return const SizedBox.shrink();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(Icons.access_time, color: AppColors.primaryColororange),
            const Gap(12),
            Expanded(
              child: DropdownButton<int>(
                isExpanded: true,
                value: ctrl.selectedDurationOptionId.value ??
                    options.first.id, // default
                underline: const SizedBox(),
                items: options
                    .map(
                      (opt) => DropdownMenuItem<int>(
                        value: opt.id,
                        child: Text(opt.label ?? 'Duration',
                            style: GoogleFonts.poppins(fontSize: 14)),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (!ctrl.isEditMode.value) return;
                  ctrl.setSelectedDurationOption(val,
                      label:
                          options.firstWhereOrNull((o) => o.id == val)?.label);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExcludeWeekendToggle(SubscriptionController ctrl) {
    return Obx(
      () => CheckboxListTile(
        value: ctrl.excludeWeekends.value,
        onChanged: ctrl.isEditMode.value
            ? (v) {
                ctrl.excludeWeekends.value = v ?? false;
                ctrl.updateDateRangeForExcludeWeekends();
              }
            : null,
        title: Text(
          '${'Exclude Weekends'.tr}',
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }

  Widget _buildDateSelector(SubscriptionController ctrl, BuildContext context) {
    return Obx(() {
      final range = ctrl.selectedDateRange.value;
      final startText = range != null
          ? DateFormat('dd MMM yyyy').format(range.start)
          : 'Select start date';
      final endText = range != null
          ? DateFormat('dd MMM yyyy').format(range.end)
          : 'Select end date';

      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.date_range, color: AppColors.primaryColororange),
                  const Gap(8),
                  Text(
                    '${'Subscription Dates'.tr}',
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: ctrl.isEditMode.value
                        ? () => ctrl.openCalendar(context)
                        : null,
                    child: Text(
                      '${'Change'.tr}',
                      style: GoogleFonts.poppins(
                        color: AppColors.primaryColororange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                ],
              ),
              const Gap(8),
              _buildDetailRow(
                  icon: Icons.play_arrow,
                  label: '${'Start'.tr}',
                  value: startText),
              const Gap(6),
              _buildDetailRow(
                  icon: Icons.stop, label: '${'End'.tr}', value: endText),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildUserInstructionsCard() {
    final ctrl = Get.isRegistered<SubscriptionController>(tag: 'subscription')
        ? Get.find<SubscriptionController>(tag: 'subscription')
        : Get.put(SubscriptionController(),
            tag: 'subscription', permanent: true);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${'Delivery Instructions'.tr}',
              style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const Gap(12),
            TextField(
              controller: ctrl.userInstructionsController,
              maxLines: 3,
              // readOnly: !ctrl.isEditMode.value,
              decoration: InputDecoration(
                hintText: '${'Leave at door step. Ring the bell. etc'.tr}',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primaryColororange),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
              style: GoogleFonts.poppins(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSummaryCard(BuildContext context, subscription) {
    final ctrl = Get.isRegistered<SubscriptionController>(tag: 'subscription')
        ? Get.find<SubscriptionController>(tag: 'subscription')
        : Get.put(SubscriptionController(),
            tag: 'subscription', permanent: true);
    final totalAmount = double.tryParse(subscription.totalAmount ?? '0') ?? 0.0;
    final deliveryFee = double.tryParse(subscription.deliveryFee ?? '0') ?? 0.0;
    final taxRate = double.tryParse(subscription.taxes ?? '0') ?? 0.0;
    final taxableBase = totalAmount + deliveryFee;
    final taxAmount = taxableBase * taxRate;
    final grandTotal = taxableBase + taxAmount;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${'Payment Summary'.tr}',
              style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const Gap(16),
            _buildSummaryRow(
                '${'Subtotal'.tr}', '${totalAmount.toStringAsFixed(2)}'),
            const Gap(8),
            _buildSummaryRow(
                '${'Delivery Fees'.tr}', '${deliveryFee.toStringAsFixed(2)}'),
            const Gap(8),
            _buildSummaryRow(
                '${'Taxes'.tr}', '${taxAmount.toStringAsFixed(2)}'),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'Total'.tr}',
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w700),
                ),
                Row(
                  children: [
                    CurrencyHelper.getCurrencySymbol(
                      height: 12,
                      width: 12,
                      color: AppColors.primaryColororange,
                    ),
                    Text(
                      '${grandTotal.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryColororange),
                    ),
                  ],
                ),
              ],
            ),
            const Gap(20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ctrl.initiateSubscriptionPayment(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColororange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  '${'Proceed to Payment'.tr}',
                  style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryColororange),
        const Gap(12),
        Text(
          label,
          style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700]),
        ),
        Row(
          children: [
            CurrencyHelper.getCurrencySymbol(
              height: 12,
              width: 12,
              color: Colors.grey[700],
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }
}
