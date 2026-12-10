import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/home_controller.dart';
import '../../../core/data/models/home_model.dart';
import '../../../core/routes/app_router.dart';

class ExclusiveKitchensSection extends StatelessWidget {
  const ExclusiveKitchensSection({Key? key, required this.controller})
      : super(key: key);

  final HomeController controller;
  static const forest = Color(0xFF183D32);
  static const gold = Color(0xFFF5D18B);

  @override
  Widget build(BuildContext context) {
    // if (!controller.isLoggedIn) {
    //   return const SizedBox.shrink();
    // }

    return Obx(() {
      if (controller.isLoading.value || controller.exclusiveKitchens.isEmpty) {
        return const SizedBox.shrink();
      }
      return Container(
        margin: const EdgeInsets.only(top: 6, bottom: 18),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [forest, Color(0xFF0C2822)]),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.auto_awesome, size: 16, color: gold),
                      const SizedBox(width: 9),
                      Expanded(
                          child: Text('Exclusive Kitchen\'s',
                              style: GoogleFonts.dmSerifDisplay(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: gold))),
                    ]),
                    const SizedBox(height: 4),
                    Text('A little more special. A lot more homemade.',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: const Color(0xFFB8C9BF))),
                  ])),
          const SizedBox(height: 10),
          _ExclusiveCarousel(
            key: ValueKey(controller.exclusiveKitchens
                .take(3)
                .map((k) => k.id)
                .join(',')),
            kitchens: controller.exclusiveKitchens.take(3).toList(),
            cardBuilder: (kitchen) => _kitchen(context, kitchen),
          ),
        ]),
      );
    });
  }

  Widget _kitchen(BuildContext context, RestaurantElement kitchen) {
    final image = kitchen.media.firstOrNull?.url ?? '';
    final eta = '45 min';
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      elevation: 10,
      child: InkWell(
        onTap: kitchen.id == null
            ? null
            : () {
                Get.toNamed(AppRoutes.kitchenDetail, arguments: {
                  'kitchen_id': kitchen.id,
                  'is_exclusive': true,
                  if (kitchen.latitude != null && kitchen.longitude != null)
                    'kitchen_distance_future':
                        controller.calculateDisplayDistance(kitchen.latitude!,
                            kitchen.longitude!, kitchen.name ?? ''),
                });
              },
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromARGB(255, 247, 247, 246),
                Color.fromARGB(255, 239, 226, 205),
              ],
            ),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Stack(fit: StackFit.expand, children: [
              CachedNetworkImage(
                  imageUrl: image,
                  memCacheWidth: (MediaQuery.sizeOf(context).width *
                          MediaQuery.devicePixelRatioOf(context))
                      .ceil(),
                  fit: BoxFit.cover,
                  // placeholder: (_, __) =>
                  //     Container(color: const Color(0xFFDDE4D9)),
                  errorWidget: (_, __, ___) => Container(
                      color: const Color(0xFFDDE4D9),
                      child: const Icon(Icons.restaurant,
                          color: forest, size: 42))),
              // const DecoratedBox(
              //     decoration: BoxDecoration(
              //         gradient: LinearGradient(
              //             begin: Alignment.topCenter,
              //             end: Alignment.bottomCenter,
              //             colors: [Colors.transparent, Color(0x77000000)]))),
              Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                        color: gold, borderRadius: BorderRadius.circular(7)),
                    child: Text('EXCLUSIVE',
                        style: GoogleFonts.poppins(
                            fontSize: 9,
                            letterSpacing: 1,
                            color: forest,
                            fontWeight: FontWeight.w600)),
                  )),
            ])),
            Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(kitchen.name ?? 'Home Kitchen',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: forest,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.location_on_outlined,
                              size: 12, color: Color(0xFF858778)),
                          const SizedBox(width: 3),
                          Text(
                              kitchen.city?.isNotEmpty == true
                                  ? kitchen.city!
                                  : 'Explore the menu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF858778))),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                                color: forest,
                                borderRadius: BorderRadius.circular(20)),
                            child: Row(children: [
                              const Icon(Icons.delivery_dining,
                                  size: 12, color: gold),
                              const SizedBox(width: 4),
                              Text(eta,
                                  style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: gold,
                                      fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        ]),
                      ])),
                  const SizedBox(width: 8),
                  const CircleAvatar(
                      radius: 17,
                      backgroundColor: forest,
                      child: Icon(Icons.arrow_forward, size: 17, color: gold)),
                ])),
          ]),
        ),
      ),
    );
  }
}

class _ExclusiveCarousel extends StatefulWidget {
  const _ExclusiveCarousel(
      {Key? key, required this.kitchens, required this.cardBuilder})
      : super(key: key);

  final List<RestaurantElement> kitchens;
  final Widget Function(RestaurantElement) cardBuilder;

  @override
  State<_ExclusiveCarousel> createState() => _ExclusiveCarouselState();
}

class _ExclusiveCarouselState extends State<_ExclusiveCarousel> {
  final PageController pages = PageController();
  int current = 0;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void goTo(int index) {
    if (!pages.hasClients || index < 0 || index >= widget.kitchens.length)
      return;
    pages.animateToPage(index,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  Widget arrow({required bool previous}) {
    final enabled =
        previous ? current > 0 : current < widget.kitchens.length - 1;
    return IconButton.filled(
      tooltip: previous ? 'Previous kitchen' : 'Next kitchen',
      style: IconButton.styleFrom(
        backgroundColor: ExclusiveKitchensSection.forest,
        foregroundColor: ExclusiveKitchensSection.gold,
        disabledBackgroundColor:
            ExclusiveKitchensSection.forest.withValues(alpha: 0.65),
        disabledForegroundColor: Colors.white38,
        side:
            const BorderSide(color: ExclusiveKitchensSection.gold, width: 0.6),
      ),
      onPressed: enabled ? () => goTo(current + (previous ? -1 : 1)) : null,
      icon: Icon(previous ? Icons.chevron_left : Icons.chevron_right),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SizedBox(
        height: 200 +
            (MediaQuery.textScalerOf(context).scale(12) - 12).clamp(0, 35) * 3,
        child: Stack(alignment: Alignment.center, children: [
          PageView.builder(
            controller: pages,
            itemCount: widget.kitchens.length,
            onPageChanged: (index) => setState(() => current = index),
            itemBuilder: (_, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: widget.cardBuilder(widget.kitchens[index]),
            ),
          ),
          if (widget.kitchens.length > 1) ...[
            Positioned(left: 2, child: arrow(previous: true)),
            Positioned(right: 2, child: arrow(previous: false)),
          ],
        ]),
      ),
      // const SizedBox(height: 8),
      Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.kitchens.length,
            (index) => Semantics(
              label: 'Kitchen ${index + 1} of ${widget.kitchens.length}',
              selected: index == current,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => goTo(index),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: current == index ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: current == index
                          ? ExclusiveKitchensSection.gold
                          : Colors.white30,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          )),
    ]);
  }
}
