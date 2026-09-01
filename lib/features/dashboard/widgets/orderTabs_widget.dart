import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/controllers/home_controller.dart';

class OrderBookingWidget extends StatelessWidget {
  final HomeController controller;

  const OrderBookingWidget({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          /// Order Now & Pre Book
          Row(
            children: [
              Expanded(
                child: OrderTypeCard(
                    title: "Express",
                    subtitle: "Fresh meals\ndelivered in 60-75 mins",
                    buttonText: "Order Now",
                    image: "assets/img/homescreen/ordernow_bg.png",
                    isSelected: controller.currentTabIndex.value == 0,
                    onTap: () => controller.changeTab(0),
                    titleimg: Icon(Icons.bolt_rounded,
                        color: Colors.yellow.shade400)),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: OrderTypeCard(
                title: "Grand kitchens",
                subtitle: "#Exclusive orders\nParties & Events",
                buttonText: "Order Now",
                image: "assets/img/homescreen/preorder_bg.png",
                isSelected: controller.currentTabIndex.value == 1,
                onTap: () => controller.changeTab(1),
                // titleimg:
                //     Icon(Icons.calendar_month_rounded, color: Colors.white60),
              )),
            ],
          ),

          const SizedBox(height: 16),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: controller.currentTabIndex.value == 1
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DaySelectorWidget(controller: controller),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }
}

class OrderTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonText;
  final String image;
  final bool isSelected;
  final VoidCallback onTap;
  final Icon? titleimg;

  const OrderTypeCard({
    key,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.image,
    required this.isSelected,
    required this.onTap,
    this.titleimg,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          image: DecorationImage(
            image: AssetImage(
              image,
            ),
            fit: BoxFit.fill,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(08),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  if (titleimg != null) titleimg!,
                  // Image.asset(
                  //   titleimg,
                  //   height: 15,
                  //   width: 15,
                  // )
                ],
              ),
              // const SizedBox(height: 10),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 05,
                  vertical: 05,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xffE86812),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward,
                      size: 12,
                      color: Color(0xffE86812),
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
}

class DaySelectorWidget extends StatelessWidget {
  final HomeController controller;

  const DaySelectorWidget({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: DayCard(
              title: "Today",
              date: "02 Jul",
              selected: controller.selectedDay.value == "Today",
              onTap: () => controller.changeDay("Today"),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DayCard(
              title: "Tomorrow",
              date: "03 Jul",
              selected: controller.selectedDay.value == "Tomorrow",
              onTap: () => controller.changeDay("Tomorrow"),
            ),
          ),
        ],
      ),
    );
  }
}

class DayCard extends StatelessWidget {
  final String title;
  final String date;
  final bool selected;
  final VoidCallback onTap;

  const DayCard({
    key,
    required this.title,
    required this.date,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 50,
        decoration: BoxDecoration(
          color: selected ? const Color(0xffF58220) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? Colors.transparent : const Color(0xffF58220),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.08),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 15),
            Icon(
              Icons.calendar_month,
              color: selected ? Colors.white : const Color(0xffF58220),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : const Color(0xffF58220),
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    color: selected ? Colors.white70 : Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
