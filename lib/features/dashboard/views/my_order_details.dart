import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:freshchat_sdk/freshchat_sdk.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/controllers/myorder_detail_controller.dart';
import '../../../core/data/models/order_detail_model.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/currency_helper.dart';
import '../../common/views/webview_screen.dart';
import '../../../core/utils/notification_helper.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({Key? key}) : super(key: key);

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  static const orange = Color(0xFFFF5900);
  static const green = Color(0xFF14B87A);
  static const muted = Color(0xFF8E8B88);
  late final OrderDetailsController controller;
  late final int orderId;

  @override
  void initState() {
    super.initState();
    controller = Get.find<OrderDetailsController>();
    orderId = int.tryParse(Get.parameters['orderId'] ?? '') ?? 0;
    controller.selectedTabIndex.value =
        Get.parameters['initialTab'] == '1' ? 1 : 0;
    controller.fetchOrderDetails(orderId);
  }

  TextStyle style(double size,
          {Color color = const Color(0xFF34312F),
          FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.poppins(fontSize: size, color: color, fontWeight: weight);

  Widget card(Widget child, {bool accent = false}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF0E9DF)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 3))
          ],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (accent)
            Container(
                height: 4,
                decoration: const BoxDecoration(
                    gradient:
                        LinearGradient(colors: [Color(0xFFFFAF20), orange]))),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ]),
      );

  Widget badge(String text, {Color color = orange}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(6)),
        child:
            Text(text, style: style(9, color: color, weight: FontWeight.w600)),
      );

  Future<void> support() async {
    try {
      Freshchat.showConversations(
          filteredViewTitle: 'Premium Support', tags: ['premium']);
    } catch (_) {
      NotificationHelper.show('Error', 'Failed to open support chat');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF7EF),
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
            onPressed: () => Get.back(), icon: const Icon(Icons.chevron_left)),
        title: Obx(() => Column(children: [
              Text(
                  controller.selectedTabIndex.value == 0
                      ? 'Order Details'.tr
                      : 'Track Order'.tr,
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 21,
                      color: orange,
                      fontWeight: FontWeight.w600)),
              Text('Order ID: #$orderId', style: style(10, color: muted)),
            ])),
        actions: [
          IconButton(
              tooltip: 'Track on map',
              onPressed: () => Get.to(() => WebviewScreen(
                  url:
                      'https://eatathome.in/app/order/tracking-webview/$orderId')),
              icon: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10)),
                  child: SvgPicture.asset('assets/img/order_detail_map.svg',
                      width: 22, height: 22))),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
          top: false,
          child: Obx(() {
            if (controller.isLoading.value)
              return const Center(
                  child: CircularProgressIndicator(color: orange));
            final data = controller.orderDetail.value?.data;
            if (data == null)
              return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('No order data available'.tr),
                TextButton(
                    onPressed: () => controller.fetchOrderDetails(orderId),
                    child: Text('Retry'.tr)),
              ]));
            return Column(children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                    color: const Color(0xFFF0E9DE),
                    borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  _tab('Order Details'.tr, Icons.receipt_long_outlined, 0),
                  const SizedBox(width: 5),
                  _tab('Track Order'.tr, Icons.local_shipping_outlined, 1)
                ]),
              ),
              Expanded(
                  child: controller.selectedTabIndex.value == 0
                      ? _details(data)
                      : _tracking(data)),
            ]);
          })),
    );
  }

  Widget _tab(String title, IconData icon, int index) {
    final selected = controller.selectedTabIndex.value == index;
    return Expanded(
        child: TextButton(
      style: TextButton.styleFrom(
        backgroundColor: selected ? orange : Colors.transparent,
        foregroundColor: selected ? Colors.white : muted,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
      ),
      onPressed: () => controller.selectedTabIndex.value = index,
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 14),
        const SizedBox(width: 6),
        Flexible(child: Text(title, style: const TextStyle(fontSize: 12)))
      ]),
    ));
  }

  String kitchenName(Data data) =>
      data.foodOrders
          ?.firstWhereOrNull((f) => f.food?.restaurant != null)
          ?.food
          ?.restaurant
          ?.name ??
      'Kitchen';

  Widget _kitchen(Data data, {bool receipt = false}) => card(Row(children: [
        CircleAvatar(
            radius: 23,
            backgroundColor: const Color(0xFFFFF3CC),
            child: Text(kitchenName(data).characters.first.toUpperCase(),
                style: style(20, color: orange))),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(kitchenName(data), style: style(13, weight: FontWeight.w600)),
          if (data.foodOrders?.firstOrNull?.food?.restaurant?.rate != null)
            Text('★ ${data.foodOrders!.first.food!.restaurant!.rate}',
                style: style(11, color: muted)),
        ])),
        if (receipt)
          TextButton(
              onPressed: () => controller.selectedTabIndex.value = 0,
              child: Text('View Receipt', style: style(11, color: orange))),
      ]));

  Widget _details(Data data) {
    final refund = data.refundId != null || data.cfRefundId != null;
    final foods = data.foodOrders ?? <FoodOrder>[];
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          card(
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          badge(data.orderStatus?.status ?? 'Unknown'),
                          badge(
                              data.payment?.status ??
                                  data.paymentStatus ??
                                  'Unknown',
                              color: green)
                        ]),
                        const SizedBox(height: 12),
                        Text('${data.orderStatus?.status ?? 'Order'} Order',
                            style: style(18, weight: FontWeight.w600)),
                      ])),
                  const SizedBox(width: 8),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('Total Amount', style: style(10, color: muted)),
                    CurrencyAmount(
                        amount: data.total?.toStringAsFixed(2) ?? '0.00',
                        iconSize: 17,
                        style: style(18, weight: FontWeight.w600))
                  ]),
                ]),
                if (refund)
                  Container(
                    margin: const EdgeInsets.only(top: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFFAEF),
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline,
                              size: 18, color: orange),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text('Refund requested for this order.',
                                  style: style(12,
                                      color: const Color(0xFF9B673A))))
                        ]),
                  ),
              ]),
              accent: true),
          _kitchen(data),
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text('ITEMS IN THIS ORDER',
                      style: style(11, color: muted))),
              Text('${foods.length} ${foods.length == 1 ? 'Item' : 'Items'}',
                  style: style(10, color: muted))
            ]),
            const Divider(height: 24, color: Color(0xFFF0E9DF)),
            if (foods.isEmpty)
              Text('No food items available', style: style(12)),
            ...foods.map(_food),
          ])),
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('BILL SUMMARY', style: style(11, color: muted)),
            const SizedBox(height: 12),
            if (data.subTotal != null || data.baseTotal != null)
              _price('Item Total', data.subTotal ?? data.baseTotal.toString()),
            _price('Delivery Partner Fee'.tr,
                data.deliveryFee?.toStringAsFixed(2) ?? '0.00'),
            _price('Kitchen Packing Charges'.tr,
                data.kitchenChargeAmount ?? '0.00'),
            if (data.couponId != '0' && data.couponCode != null)
              _price(
                  'Coupon (${data.couponCode})', data.couponAmount ?? '0.00'),
            _price('GST and Restaurant Taxes'.tr,
                data.taxAmount?.toStringAsFixed(2) ?? '0.00'),
            const Divider(height: 22, color: Color(0xFFF0E9DF)),
            _price('Total Amount'.tr, data.total?.toStringAsFixed(2) ?? '0.00',
                bold: true),
            Text('Includes all taxes & delivery fees',
                style: style(9, color: muted)),
            const SizedBox(height: 14),
            Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: const Color(0xFFFAF7F0),
                    borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Icon(Icons.verified_user_outlined,
                      size: 20, color: green),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(
                            '${data.payment?.status ?? data.paymentStatus ?? 'Payment'} via ${data.payment?.method ?? 'N/A'}',
                            style: style(11, weight: FontWeight.w500)),
                        if (data.payment?.transactionId?.isNotEmpty == true)
                          Text('TXN: ${data.payment!.transactionId}',
                              style: style(9, color: muted)),
                      ]))
                ])),
          ])),
          _address(data),
          FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: orange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              onPressed: () => Get.offNamed(AppRoutes.dashboard),
              icon: const Icon(Icons.restaurant, size: 17),
              label: const Text('Order From Other Home Kitchens',
                  style: TextStyle(fontSize: 12))),
          const SizedBox(height: 10),
          _help('Need Help?'),
        ]);
  }

  Widget _food(FoodOrder item) {
    final food = item.food;
    final image = food?.media?.firstOrNull?.url ?? '';
    final extras = item.extras
        ?.map((e) => e is Map ? e['name']?.toString() ?? '' : e.toString())
        .where((e) => e.isNotEmpty)
        .join(', ');
    return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                  imageUrl: image,
                  memCacheWidth:
                      (52 * MediaQuery.devicePixelRatioOf(context)).ceil(),
                  width: 52,
                  height: 58,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const SizedBox(
                      width: 52,
                      height: 58,
                      child: Icon(Icons.restaurant, color: muted)))),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(food?.name ?? 'N/A',
                    style: style(12, weight: FontWeight.w600)),
                Text(food?.description ?? 'No description',
                    style: style(10, color: muted)),
                const SizedBox(height: 5),
                badge('Qty: ${item.quantity ?? 1}'),
                if (extras?.isNotEmpty == true)
                  Text('Extras: $extras', style: style(10, color: muted)),
              ])),
          const SizedBox(width: 8),
          CurrencyAmount(
              amount: food?.price?.toStringAsFixed(2) ?? '0.00',
              iconSize: 11,
              style: style(12, weight: FontWeight.w600)),
        ]));
  }

  Widget _price(String label, String value,
          {bool bold = false, bool money = true}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Text(label,
                  style: style(bold ? 13 : 11,
                      color: bold ? const Color(0xFF34312F) : muted,
                      weight: bold ? FontWeight.w600 : FontWeight.w400))),
          const SizedBox(width: 12),
          Flexible(
              child: Align(
                  alignment: Alignment.centerRight,
                  child: money
                      ? CurrencyAmount(
                          amount: value,
                          iconSize: bold ? 14 : 10,
                          style: style(bold ? 16 : 11,
                              color: bold ? orange : const Color(0xFF34312F),
                              weight: bold ? FontWeight.w600 : FontWeight.w400))
                      : Text(value,
                          textAlign: TextAlign.right, style: style(11)))),
        ]),
      );

  Widget _address(Data data) =>
      card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.location_on_outlined, color: orange, size: 22),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Wrap(spacing: 8, runSpacing: 4, children: [
                  Text('DELIVERY ADDRESS',
                      style: style(11, weight: FontWeight.w500)),
                  if (data.deliveryAddress?.addressType != null)
                    badge(data.deliveryAddress!.addressType!)
                ]),
                const SizedBox(height: 6),
                Text(
                    data.deliveryAddress?.address ??
                        data.deliveryAddressText ??
                        'N/A',
                    style: style(12, color: muted)),
              ])),
        ]),
        if (data.hint?.isNotEmpty == true)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: const Color(0xFFFAF7F0),
                borderRadius: BorderRadius.circular(10)),
            child:
                Text('Delivery Instructions: ${data.hint}', style: style(11)),
          ),
      ]));

  Widget _help(String title) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: orange,
            side: const BorderSide(color: Color(0xFFF0E9DF)),
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12))),
        onPressed: support,
        icon: const Icon(Icons.support_agent, size: 18),
        label: Text(title, style: style(12)),
      );

  Widget _tracking(Data data) {
    const labels = <int, String>{
      1: 'Received',
      7: 'Accepted',
      3: 'Ready for Pickup',
      8: 'Delivery partner Assigned',
      4: 'On the Way',
      5: 'Delivered',
      6: 'Declined',
      10: 'Cancel'
    };
    final history = data.orderStatusTrack ?? <Map<String, dynamic>>[];
    final completed = history
        .map((e) => int.tryParse(e['status'].toString()))
        .whereType<int>()
        .toSet();
    if (data.orderStatusId != null) completed.add(data.orderStatusId!);
    final terminal = data.orderStatusId == 6 || data.orderStatusId == 10;
    final ids = labels.keys
        .where((id) => terminal
            ? completed.contains(id)
            : (id != 6 && id != 10) || completed.contains(id))
        .toList();
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.circle, size: 7, color: green),
              const SizedBox(width: 7),
              Expanded(
                  child: Text('ORDER MILESTONES',
                      style: style(11, weight: FontWeight.w600))),
              badge(data.orderStatus?.status ?? 'Unknown')
            ]),
            const SizedBox(height: 22),
            ...ids.asMap().entries.map((entry) {
              final id = entry.value;
              final done = completed.contains(id);
              final current = id == data.orderStatusId;
              final color = current
                  ? orange
                  : done
                      ? green
                      : const Color(0xFFDADAD7);
              final time = history
                  .firstWhereOrNull((e) =>
                      int.tryParse(e['status'].toString()) ==
                      id)?['status_time']
                  ?.toString();
              return IntrinsicHeight(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                    SizedBox(
                        width: 28,
                        child: Column(children: [
                          CircleAvatar(
                              radius: 13,
                              backgroundColor: color,
                              child: Icon(
                                  current && terminal
                                      ? Icons.close
                                      : done
                                          ? Icons.check
                                          : Icons.schedule,
                                  size: 16,
                                  color: Colors.white)),
                          if (entry.key < ids.length - 1)
                            Expanded(
                                child: Container(
                                    width: 2,
                                    color: done
                                        ? green
                                        : const Color(0xFFEEEDE9))),
                        ])),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Padding(
                            padding: const EdgeInsets.only(bottom: 24, top: 3),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(labels[id]!,
                                      style: style(13,
                                          color: current
                                              ? orange
                                              : done
                                                  ? const Color(0xFF34312F)
                                                  : muted,
                                          weight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  Text(
                                      time?.isNotEmpty == true
                                          ? time!
                                          : done
                                              ? 'Status confirmed'
                                              : 'Awaiting update',
                                      style: style(10, color: muted)),
                                ]))),
                  ]));
            }),
          ])),
          _kitchen(data, receipt: true),
          _address(data),
          _help('Need Help with this Delivery?'),
        ]);
  }
}
