import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:freshchat_sdk/freshchat_sdk.dart';
import '../../../core/controllers/myorders_controller.dart';
import '../../../core/data/models/orderlist_model.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/notification_helper.dart';

class MyOrderScreen extends StatefulWidget {
  const MyOrderScreen({Key? key}) : super(key: key);

  @override
  State<MyOrderScreen> createState() => _MyOrderScreenState();
}

class _MyOrderScreenState extends State<MyOrderScreen> {
  static const orange = Color(0xFFFF5900);
  static const muted = Color(0xFF969AA4);
  late final MyOrdersController controller;

  @override
  void initState() {
    super.initState();
    final existing = Get.isRegistered<MyOrdersController>(tag: 'my_order');
    controller = existing
        ? Get.find<MyOrdersController>(tag: 'my_order')
        : Get.put(MyOrdersController(), tag: 'my_order');
    if (existing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !controller.isLoading.value) controller.fetchOrders();
      });
    }
  }

  TextStyle textStyle(double size,
          {Color color = const Color(0xFF343D50),
          FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.poppins(fontSize: size, color: color, fontWeight: weight);

  Future<void> _openSupport() async {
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
        centerTitle: true,
        backgroundColor: const Color(0xFFFAF7EF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text('my_orders'.tr,
            style: textStyle(18, color: orange, weight: FontWeight.w600)),
      ),
      body: SafeArea(
          top: false,
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                  child: CircularProgressIndicator(color: orange));
            }
            if (controller.orders.isEmpty) {
              return Center(
                  child: SingleChildScrollView(
                      child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/img/no-order-found.png', width: 220),
                  const SizedBox(height: 16),
                  Text("Couldn't find any orders", style: textStyle(16)),
                ],
              )));
            }
            return ListView.separated(
              controller: controller.scrollController,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              itemCount: controller.orders.length +
                  (controller.hasMoreOrders.value ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 22),
              itemBuilder: (_, index) {
                if (index == controller.orders.length) {
                  return Obx(() => Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                            child: controller.isLoadingMore.value
                                ? const CircularProgressIndicator(color: orange)
                                : Text('No more orders',
                                    style: textStyle(12, color: muted))),
                      ));
                }
                return _orderCard(controller.orders[index], index);
              },
            );
          })),
    );
  }

  Widget _orderCard(Datum order, int index) {
    final foods = order.foodOrders ?? <FoodOrder>[];
    final refundRequested = order.refundId != null || order.cfRefundId != null;
    final paymentStatus = order.payment?.status ?? 'Unknown';
    final paid = paymentStatus.toLowerCase() == 'paid';
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF4E9DD)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0CBB7733), blurRadius: 12, offset: Offset(0, 4))
          ],
        ),
        child: Column(children: [
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: PageStorageKey('order-${order.id ?? index}'),
              initiallyExpanded: index == 0,
              tilePadding: const EdgeInsets.fromLTRB(14, 18, 10, 4),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              iconColor: const Color(0xFF9B6EF3),
              collapsedIconColor: muted,
              shape: const Border(),
              collapsedShape: const Border(),
              title:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    flex: 3,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                              spacing: 6,
                              runSpacing: 5,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text('Order Id: #${order.id ?? 'N/A'}',
                                    style: textStyle(14,
                                        color: orange,
                                        weight: FontWeight.w500)),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: paid
                                          ? const Color(0xFF19C95A)
                                          : const Color(0xFFFFF0D9),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Text(paymentStatus,
                                      style: textStyle(9,
                                          color: paid
                                              ? Colors.white
                                              : const Color(0xFFB77516),
                                          weight: FontWeight.w600)),
                                ),
                              ]),
                          const SizedBox(height: 4),
                          Text(
                              order.createdAt == null
                                  ? 'N/A'
                                  : DateFormat('dd-MM-yyyy')
                                      .format(order.createdAt!),
                              style: textStyle(11, color: muted)),
                          if (refundRequested)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text('Refund Requested',
                                  style: textStyle(10,
                                      color: const Color(0xFFB77516),
                                      weight: FontWeight.w500)),
                            ),
                        ])),
                const SizedBox(width: 8),
                Flexible(
                    flex: 2,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CurrencyHelper.getCurrencySymbol(
                                        height: 10, width: 10),
                                    const SizedBox(width: 2),
                                    Text(
                                        order.total?.toStringAsFixed(2) ??
                                            '0.00',
                                        style: textStyle(11,
                                            weight: FontWeight.w500)),
                                  ])),
                          const SizedBox(height: 3),
                          Text(order.payment?.method ?? 'N/A',
                              textAlign: TextAlign.right,
                              style: textStyle(10, color: muted)),
                        ])),
              ]),
              children: [
                const Divider(height: 18, color: Color(0xFFF4F1ED)),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      foods.isEmpty
                          ? 'Unknown Kitchen'
                          : foods.first.food?.restaurant?.name ??
                              'Unknown Kitchen',
                      style:
                          textStyle(11, color: orange, weight: FontWeight.w600),
                    )),
                const SizedBox(height: 10),
                if (foods.isEmpty)
                  Text('No food items available',
                      style: textStyle(12, color: muted)),
                ...foods.map(_foodRow),
              ],
            ),
          ),
          const Divider(
              height: 1, indent: 14, endIndent: 14, color: Color(0xFFF4F1ED)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: orange,
                      side: const BorderSide(color: Color(0xFFF0E9DF)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _openSupport,
                    icon: const Icon(Icons.support_agent, size: 16),
                    label:
                        Text('Need Help?', style: textStyle(10, color: orange)),
                  ),
                ),
              ),
              TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.orderDetail,
                      parameters: {'orderId': order.id.toString()}),
                  child: Text('View',
                      style:
                          textStyle(12, color: orange, weight: FontWeight.w500)
                              .copyWith(
                                  decoration: TextDecoration.underline,
                                  decorationColor: orange))),
              TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.orderDetail,
                          parameters: {
                            'orderId': order.id.toString(),
                            'initialTab': '1'
                          }),
                  child: Text('Track Order',
                      style: textStyle(12, weight: FontWeight.w500))),
            ]),
          ),
        ]),
      ),
      Positioned(
          top: -10,
          left: 16,
          child: Container(
            constraints:
                BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - 80),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                  colors: [Color(0xFFFF650B), Color(0xFFFF9C1A)]),
            ),
            child: Text(order.orderStatus?.status ?? 'Unknown',
                style: textStyle(10,
                    color: Colors.white, weight: FontWeight.w600)),
          )),
    ]);
  }

  Widget _foodRow(FoodOrder foodOrder) {
    final food = foodOrder.food;
    final image =
        food?.media?.isNotEmpty == true ? food!.media!.first.url ?? '' : '';
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
          color: const Color(0xFFF8F8F9),
          borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: CachedNetworkImage(
              imageUrl: image,
              memCacheWidth:
                  (62 * MediaQuery.devicePixelRatioOf(context)).ceil(),
              width: 62,
              height: 62,
              fit: BoxFit.cover,
              placeholder: (_, __) => const SizedBox(
                  width: 62,
                  height: 62,
                  child:
                      Center(child: CircularProgressIndicator(strokeWidth: 2))),
              errorWidget: (_, __, ___) => const SizedBox(
                  width: 62,
                  height: 62,
                  child: Icon(Icons.restaurant, color: muted)),
            )),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(food?.name ?? 'N/A',
              style: textStyle(12, weight: FontWeight.w500)),
          const SizedBox(height: 3),
          Text(food?.description ?? 'No description',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textStyle(10, color: muted)),
          const SizedBox(height: 7),
          Row(children: [
            CurrencyHelper.getCurrencySymbol(height: 10, width: 10),
            const SizedBox(width: 2),
            Expanded(
                child: Text(food?.price?.toStringAsFixed(2) ?? '0.00',
                    style: textStyle(11, weight: FontWeight.w500))),
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4)),
                child: Text('x${foodOrder.quantity ?? 1}',
                    style: textStyle(10, color: muted))),
          ]),
        ])),
      ]),
    );
  }
}
