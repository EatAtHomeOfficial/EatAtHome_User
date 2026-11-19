import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/controllers/home_controller.dart';
import '../../core/controllers/subscription_controller.dart';
import '../../core/data/models/subscriptionPending_model.dart';
import '../../core/data/services/location_service.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/constants/app_color_constants.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/widgets/locationList_modal.dart';

class SubscriptionCart extends StatefulWidget {
  const SubscriptionCart({Key? key}) : super(key: key);

  @override
  State<SubscriptionCart> createState() => _SubscriptionCartState();
}

class _SubscriptionCartState extends State<SubscriptionCart> {
  static const _cream = Color(0xFFFAF6EE);
  static const _ink = Color(0xFF283247);
  static const _muted = Color(0xFF8C8D93);
  final _orange = AppColors.primaryColororange;
  late final SubscriptionController ctrl;
  int? _lastPopulatedSubscriptionId;
  String? _lastPopulatedUpdatedAt;
  bool _populated = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    ctrl = Get.isRegistered<SubscriptionController>(tag: 'subscription')
        ? Get.find<SubscriptionController>(tag: 'subscription')
        : Get.put(SubscriptionController(),
            tag: 'subscription', permanent: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ctrl.fetchPendingSubscription();
      if (ctrl.subscriptionDetail.value == null) ctrl.fetchSubscriptionMeals();
    });
  }

  TextStyle _text(
          [double size = 12,
          Color color = _ink,
          FontWeight weight = FontWeight.w500]) =>
      GoogleFonts.poppins(fontSize: size, color: color, fontWeight: weight);

  Widget _card(Widget child, {bool selected = false}) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: selected ? _orange : const Color(0xFFF0EAE1)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 3))
          ],
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) => Obx(() {
        final edit = ctrl.isEditMode.value;
        final subscription = ctrl.pendingSubscription.value;
        final loading = ctrl.isLoadingPendingSubscription.value ||
            ctrl.isLoadingMeals.value;
        if (subscription != null &&
            (!_populated ||
                subscription.id != _lastPopulatedSubscriptionId ||
                subscription.updatedAt != _lastPopulatedUpdatedAt)) {
          _populated = true;
          _lastPopulatedSubscriptionId = subscription.id;
          _lastPopulatedUpdatedAt = subscription.updatedAt;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) ctrl.populateFromPendingSubscription(subscription);
          });
        }
        return Scaffold(
          backgroundColor: _cream,
          appBar: AppBar(
            backgroundColor: _cream,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            toolbarHeight: 76,
            leading: IconButton(
              onPressed: () => Get.back(),
              tooltip: 'Back'.tr,
              icon: const CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 17,
                  child: Icon(Icons.chevron_left, color: _ink, size: 22)),
            ),
            title: Column(children: [
              Text((edit ? 'Edit Subscription Cart' : 'Subscription Cart').tr,
                  style: GoogleFonts.lora(
                      fontSize: edit ? 16 : 19,
                      fontWeight: FontWeight.w700,
                      color: _ink)),
              const SizedBox(height: 5),
              Text('• ${'HOME-STYLE PLANS'.tr}',
                  style: _text(9, _orange, FontWeight.w600)),
            ]),
            actions: [
              TextButton(
                onPressed: loading || subscription == null || _submitting
                    ? null
                    : () {
                        if (edit) {
                          _submit(savePlan: true);
                        } else {
                          ctrl.setEditMode(true);
                        }
                      },
                child: Text((edit ? 'Done' : 'Edit Plan').tr,
                    style: _text(11, _orange, FontWeight.w600)),
              )
            ],
          ),
          body: loading
              ? Center(child: CircularProgressIndicator(color: _orange))
              : subscription == null
                  ? Center(
                      child:
                          Text('No pending subscription'.tr, style: _text(16)))
                  : !edit && !ctrl.hasPendingMeals(subscription)
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.remove_shopping_cart_outlined,
                                    size: 48, color: _muted),
                                const SizedBox(height: 12),
                                Text('Your subscription cart is empty'.tr,
                                    style: _text(16, _ink, FontWeight.w600),
                                    textAlign: TextAlign.center),
                                const SizedBox(height: 8),
                                Text('Select meals to create a subscription.'
                                        .tr,
                                    style: _text(12, _muted),
                                    textAlign: TextAlign.center),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () =>
                                      Get.offNamed(AppRoutes.subscriptionMeal),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _orange,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Text('Choose Meals'.tr),
                                ),
                              ],
                            ),
                          ),
                        )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      children: [
                          _address(),
                          if (edit)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('MEAL SELECTION & QUANTITIES'.tr,
                                        style:
                                            _text(11, _muted, FontWeight.w600)),
                                    Text(
                                        'Select portion counts per delivery day'
                                            .tr,
                                        style: _text(10, _muted)),
                                  ]),
                            ),
                          _meal(
                              'Breakfast',
                              ctrl.breakfastCount,
                              ctrl.breakfastIsVeg,
                              'breakfast',
                              ctrl.breakfastIsVeg.value
                                  ? ctrl.breakfastPrice
                                  : ctrl.breakfastPriceNonVeg,
                              edit),
                          _meal(
                              'Lunch',
                              ctrl.lunchCount,
                              ctrl.lunchIsVeg,
                              'lunch',
                              ctrl.lunchIsVeg.value
                                  ? ctrl.lunchPrice
                                  : ctrl.lunchPriceNonVeg,
                              edit),
                          _meal(
                              'Dinner',
                              ctrl.dinnerCount,
                              ctrl.dinnerIsVeg,
                              'dinner',
                              ctrl.dinnerIsVeg.value
                                  ? ctrl.dinnerPrice
                                  : ctrl.dinnerPriceNonVeg,
                              edit),
                          if (edit) ...[_duration(), _weekends()],
                          _dates(edit),
                          _instructions(),
                          _summary(subscription, edit),
                        ]),
          bottomNavigationBar: loading ||
                  subscription == null ||
                  (!edit && !ctrl.hasPendingMeals(subscription))
              ? null
              : _bottom(subscription, edit),
        );
      });

  Widget _address() {
    final home = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController(initialTab: 0), permanent: true);
    final location = Get.find<LocationService>();
    return _card(Row(children: [
      Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
              color: _cream, borderRadius: BorderRadius.circular(12)),
          child: Icon(Icons.location_on, color: _orange, size: 22)),
      const SizedBox(width: 10),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('DELIVERING TO'.tr, style: _text(10)),
        Obx(() => Text(
            (home.selectedAddress.value?['fullAddress'] ??
                    location.currentAddress.value ??
                    'Select location'.tr)
                .toString(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _text(12))),
      ])),
      TextButton(
          onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const AddressSelectionModal()),
          child: Text('Change'.tr, style: _text(11, _orange, FontWeight.w600))),
    ]));
  }

  Widget _meal(String title, RxInt quantity, RxBool veg, String asset,
      String price, bool edit) {
    if (!edit && quantity.value == 0) return const SizedBox.shrink();
    return _card(
        Row(children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                  'assets/img/subscription/${asset}_background.jpg',
                  width: edit ? 54 : 64,
                  height: edit ? 64 : 82,
                  fit: BoxFit.cover)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(children: [
                  Image.asset(
                      veg.value
                          ? 'assets/img/veg_icon.png'
                          : 'assets/img/non_veg_icon.png',
                      height: 13,
                      width: 13),
                  const SizedBox(width: 5),
                  Flexible(
                      child: Text(title.tr,
                          style: _text(14, _ink, FontWeight.w600)))
                ]),
                const SizedBox(height: 5),
                Text((veg.value ? 'Pure Veg Plan' : 'Non-Veg Plan').tr,
                    style: _text(
                        10, veg.value ? const Color(0xFF169C76) : _muted)),
                if (price.isNotEmpty)
                  Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CurrencyAmount(
                            amount: price,
                            iconSize: 11,
                            style: _text(11, _orange)),
                        Text(' / ${'meal'.tr}', style: _text(10, _muted))
                      ]),
                if (!edit)
                  Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('${quantity.value} ${'Meal(s) / Day'.tr}',
                          style: _text(11, _orange, FontWeight.w600))),
              ])),
          if (edit)
            Container(
                decoration: BoxDecoration(
                    color: _cream, borderRadius: BorderRadius.circular(9)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      tooltip: 'Remove ${title.tr}',
                      visualDensity: VisualDensity.compact,
                      onPressed:
                          quantity.value > 0 ? () => quantity.value-- : null,
                      icon: const Icon(Icons.remove, size: 17),
                      color: _orange),
                  Text('${quantity.value}', style: _text(12)),
                  IconButton(
                      tooltip: 'Add ${title.tr}',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => quantity.value++,
                      icon: const Icon(Icons.add_box_rounded, size: 23),
                      color: _orange),
                ])),
          if (edit)
            IconButton(
              tooltip: 'Delete ${title.tr}',
              visualDensity: VisualDensity.compact,
              onPressed: quantity.value > 0
                  ? () {
                      quantity.value = 0;
                      if (!ctrl.hasMeals) {
                        _submit(savePlan: true);
                      }
                    }
                  : null,
              icon: const Icon(Icons.delete_outline),
              color: Colors.redAccent,
            ),
        ]),
        selected: edit && quantity.value > 0);
  }

  Widget _duration() {
    final options = ctrl.subscriptionDetail.value?.data?.durationOptions ?? [];
    if (options.isEmpty) return const SizedBox.shrink();
    final selected = options.firstWhereOrNull(
            (o) => o.id == ctrl.selectedDurationOptionId.value) ??
        options.first;
    return _card(Row(children: [
      Icon(Icons.schedule, size: 19, color: _orange),
      const SizedBox(width: 12),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Subscription Cycle'.tr, style: _text(10, _muted)),
        DropdownButton<int>(
            isExpanded: true,
            isDense: true,
            value: selected.id,
            underline: const SizedBox.shrink(),
            style: _text(12),
            items: options
                .map((o) => DropdownMenuItem(
                    value: o.id, child: Text(o.label ?? 'Duration'.tr)))
                .toList(),
            onChanged: (value) => ctrl.setSelectedDurationOption(value,
                label: options.firstWhereOrNull((o) => o.id == value)?.label)),
      ]))
    ]));
  }

  Widget _weekends() => _card(CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: _orange,
        value: ctrl.excludeWeekends.value,
        onChanged: (value) {
          ctrl.excludeWeekends.value = value ?? false;
          ctrl.updateDateRangeForExcludeWeekends();
        },
        title: Text('Exclude Weekends'.tr, style: _text(12)),
        subtitle: Text('Automatically pause deliveries on Saturday & Sunday'.tr,
            style: _text(10, _muted)),
      ));

  Widget _dates(bool edit) {
    final range = ctrl.selectedDateRange.value;
    return _card(Column(children: [
      Row(children: [
        Icon(Icons.calendar_month_outlined, size: 17, color: _orange),
        const SizedBox(width: 8),
        Expanded(
            child: Text(
                (edit ? 'SUBSCRIPTION DATES' : 'Subscription Duration').tr,
                style: _text(12, _ink, FontWeight.w600))),
        TextButton(
            onPressed: () {
              ctrl.setEditMode(true);
              ctrl.openCalendar(context);
            },
            child: Text('Change'.tr, style: _text(11, _orange)))
      ]),
      Row(children: [
        Expanded(
            child: _datePanel(
                'START DATE', range?.start, const Color(0xFF16B38A))),
        const SizedBox(width: 10),
        Expanded(
            child: _datePanel('END DATE', range?.end, const Color(0xFFF06B75)))
      ]),
      const SizedBox(height: 12),
      Row(children: [
        const Icon(Icons.schedule, size: 13, color: _muted),
        const SizedBox(width: 6),
        Expanded(
            child: Text(ctrl.selectedDuration.value.toString(),
                style: _text(10, _muted))),
        if (ctrl.excludeWeekends.value)
          Text('Weekdays only'.tr, style: _text(10, const Color(0xFF169C76)))
      ]),
    ]));
  }

  Widget _datePanel(String label, DateTime? date, Color color) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: const Color(0xFFF7F8FA),
            border: Border.all(color: const Color(0xFFEBEDF0)),
            borderRadius: BorderRadius.circular(11)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('• ${label.tr}', style: _text(9, color, FontWeight.w600)),
          const SizedBox(height: 5),
          Text(
              date == null
                  ? 'Select date'.tr
                  : DateFormat('dd MMM yyyy').format(date),
              style: _text(12, _ink, FontWeight.w600)),
          if (date != null)
            Text(DateFormat('EEEE').format(date), style: _text(10, _muted))
        ]),
      );

  Widget _instructions() =>
      _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text('DELIVERY INSTRUCTIONS'.tr,
                  style: _text(10, _ink, FontWeight.w600))),
          Text('For delivery partner'.tr, style: _text(9, _muted))
        ]),
        const SizedBox(height: 10),
        TextField(
            controller: ctrl.userInstructionsController,
            minLines: 1,
            maxLines: 3,
            style: _text(12),
            decoration: InputDecoration(
                hintText: 'Leave at door step'.tr,
                hintStyle: _text(11, _muted),
                filled: true,
                fillColor: const Color(0xFFF8F9FB),
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE8EBF0))),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE8EBF0))))),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 4, children: [
          _instructionChip(Icons.notifications_active_outlined, 'Ring Bell'),
          _instructionChip(Icons.person_outline, 'Leave with Guard'),
          _instructionChip(Icons.call_outlined, 'Call on Arrival'),
        ]),
      ]));

  Widget _instructionChip(IconData icon, String label) => ActionChip(
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        backgroundColor: _cream,
        side: const BorderSide(color: Color(0xFFF0EAE1)),
        avatar: Icon(icon, size: 13, color: _orange),
        label: Text(label.tr, style: _text(9)),
        onPressed: () {
          final current = ctrl.userInstructionsController.text.trim();
          if (!current.contains(label.tr)) {
            ctrl.userInstructionsController.text =
                current.isEmpty ? label.tr : '$current. ${label.tr}';
            ctrl.userInstructionsController.selection = TextSelection.collapsed(
                offset: ctrl.userInstructionsController.text.length);
          }
        },
      );

  double _subtotal(SubscriptionPendingData sub) =>
      double.tryParse(sub.totalAmount ?? '0') ?? 0;
  double _delivery(SubscriptionPendingData sub) =>
      ctrl.subscriptionDeliveryFee(sub);
  double _tax(SubscriptionPendingData sub) =>
      (_subtotal(sub) + _delivery(sub)) *
      (double.tryParse(sub.taxes ?? '0') ?? 0);
  double _total(SubscriptionPendingData sub) =>
      _subtotal(sub) + _delivery(sub) + _tax(sub);

  Widget _summary(SubscriptionPendingData sub, bool edit) =>
      _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PAYMENT SUMMARY'.tr, style: _text(11, _ink, FontWeight.w600)),
        const SizedBox(height: 15),
        _moneyRow('Item Subtotal', _subtotal(sub)),
        _moneyRow('Delivery Fees', _delivery(sub)),
        _moneyRow('Taxes', _tax(sub)),
        const Divider(height: 22, color: Color(0xFFF0EAE1)),
        _moneyRow('Total Amount', _total(sub), total: true),
        Text('Includes all taxes & kitchen charges'.tr,
            style: _text(9, _muted)),
        if (edit)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Final total updates after saving your changes.'.tr,
                  style: _text(10, _muted))),
      ]));

  Widget _moneyRow(String label, double value, {bool total = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Expanded(
            child: Text(label.tr,
                style: _text(
                    12, _ink, total ? FontWeight.w600 : FontWeight.w400))),
        CurrencyAmount(
            amount: value.toStringAsFixed(2),
            iconSize: total ? 16 : 12,
            style:
                _text(total ? 17 : 12, total ? _orange : _ink, FontWeight.w600))
      ]));

  Future<void> _submit({required bool savePlan}) async {
    if (_submitting) return;
    if (savePlan && !ctrl.ensureAddressSelected(context)) return;
    setState(() => _submitting = true);
    try {
      if (savePlan) {
        // This saves the edited quantities/dates and fetches server pricing
        // before the controller leaves edit mode.
        await ctrl.createSubscription(context, fromCart: true);
      } else {
        await ctrl.initiateSubscriptionPayment(context);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _bottom(SubscriptionPendingData sub, bool edit) => Container(
        decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFF0EAE1)))),
        child: SafeArea(
            top: false,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    Text('TO PAY'.tr,
                        style: _text(10, _muted, FontWeight.w600)),
                    const Spacer(),
                    CurrencyAmount(
                        amount: _total(sub).toStringAsFixed(2),
                        style: _text(19, _ink, FontWeight.w700))
                  ]),
                  const SizedBox(height: 9),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            _submitting ? null : () => _submit(savePlan: edit),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: _orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11))),
                        child: _submitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                    Text(
                                        (edit
                                                ? 'Update Subscription'
                                                : 'Proceed to Payment')
                                            .tr,
                                        style: _text(
                                            13, Colors.white, FontWeight.w600)),
                                    const SizedBox(width: 10),
                                    const Icon(Icons.arrow_forward, size: 18)
                                  ]),
                      )),
                ]))),
      );
}
