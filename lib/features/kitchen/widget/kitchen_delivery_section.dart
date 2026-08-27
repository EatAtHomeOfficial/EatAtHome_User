import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/controllers/kitchenDetail_controller.dart';
import '../../../../core/data/models/kitchen_detail_model.dart';
import '../../../../core/utils/currency_helper.dart';

class KitchenDeliverySection extends StatelessWidget {
  final KitchenController controller;
  final Data kitchen;
  final Future<String>? kitchenDistanceFuture;

  const KitchenDeliverySection({
    key,
    required this.controller,
    required this.kitchen,
    this.kitchenDistanceFuture,
  });

  @override
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final timing = controller.getCurriesAndSidesTiming();

      return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //---------------------------------------
              // Delivery Time
              //---------------------------------------

              Expanded(
                child: _deliveryItem(
                  icon: Image.asset(
                    "assets/img/delieveryTime_icon.png",
                    width: 35,
                    height: 35,
                  ),
                  title: "60 to 75 Mins",
                  subtitle: "Delivery Time",
                ),
              ),

              _verticalDivider(),

              //---------------------------------------
              // Delivery Distance
              //---------------------------------------

              SizedBox(
                width: 80,
                child: kitchenDistanceFuture != null
                    ? Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Color(0xFFF46A1A),
                            size: 24,
                          ),
                          Expanded(
                            child: FutureBuilder<String>(
                              future: kitchenDistanceFuture,
                              builder: (context, snapshot) {
                                String distanceText;
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  distanceText = '...';
                                } else if (snapshot.hasError) {
                                  distanceText = 'N/A';
                                } else {
                                  distanceText = snapshot.data ?? 'N/A';
                                }
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      distanceText,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "Away",
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      )
                    : _deliveryItem(
                        icon: const Icon(
                          Icons.location_on_rounded,
                          color: Color(0xFFF46A1A),
                          size: 24,
                        ),
                        titleWidget: const CurrencyAmount(amount: "30"),
                        subtitle: "Delivery Fee",
                      ),
              ),

              _verticalDivider(),

              //---------------------------------------
              // Curries & Sides
              //---------------------------------------

              Expanded(
                child: InkWell(
                  onTap: () {
                    if (controller.isCurriesAndSidesSelected.value) {
                      controller.deselectCurriesAndSides();
                    } else {
                      controller.selectCurriesAndSides();
                    }
                  },
                  child: Row(
                    children: [
                      Image.asset(
                        "assets/img/curies_icon.png",
                        width: 35,
                        height: 35,
                      ),
                      // const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Curries & Sides",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              timing,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.grey.shade200,
          ),
        ],
      );
    });
  }

  Widget _deliveryItem({
    required Widget icon,
    String? title,
    Widget? titleWidget,
    required String subtitle,
  }) {
    return Row(
      children: [
        icon,
        // const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleWidget ??
                  Text(
                    title ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 42,
      margin: const EdgeInsets.symmetric(horizontal: 08),
      color: Colors.grey.shade300,
    );
  }
}
