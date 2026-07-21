import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/controllers/kitchenDetail_controller.dart';
import '../../../../core/data/models/kitchen_detail_model.dart';

class KitchenBackgroundImage extends StatelessWidget {
  final KitchenController controller;
  final Data kitchen;
  final int kitchenId;

  const KitchenBackgroundImage({
    key,
    required this.controller,
    required this.kitchen,
    required this.kitchenId,
  });

  @override
  Widget build(BuildContext context) {
    final mediaUrl =
        kitchen.media.isNotEmpty ? kitchen.media.first.url ?? "" : "";

    final statusBar = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: 240,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          //-----------------------------------------
          // Image
          //-----------------------------------------

          Hero(
            tag: "kitchen_image_$kitchenId",
            child: CachedNetworkImage(
              imageUrl: mediaUrl,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) {
                return Container(
                  color: Colors.grey.shade300,
                  child: const Icon(
                    Icons.image,
                    size: 40,
                  ),
                );
              },
            ),
          ),

          Positioned(
            top: statusBar,
            left: 16,
            right: 16,
            child: Row(
              children: [
                _circleButton(
                  icon: Icons.arrow_back_ios_new,
                  onTap: () {
                    Get.back();
                    print("getting back");
                  },
                ),
                const Spacer(),
                // _circleButton(
                //   icon: Icons.share_outlined,
                //   onTap: () {},
                // ),
                const SizedBox(width: 12),
                Obx(
                  () => _circleButton(
                    icon: controller.isKitchenFavorite.value
                        ? Icons.favorite
                        : Icons.favorite_border,
                    iconColor: controller.isKitchenFavorite.value
                        ? Colors.red
                        : Colors.white,
                    onTap: () {
                      controller.favoriteKitchen(kitchenId);
                    },
                  ),
                ),
              ],
            ),
          ),

          //-----------------------------------------
          // Gradient
          //-----------------------------------------

          // DecoratedBox(
          //   decoration: BoxDecoration(
          //     gradient: LinearGradient(
          //       begin: Alignment.topCenter,
          //       end: Alignment.bottomCenter,
          //       colors: [
          //         Colors.black.withOpacity(.45),
          //         Colors.transparent,
          //         Colors.black.withOpacity(.20),
          //       ],
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = Colors.white,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: onTap,
      child: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(.35),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 18,
        ),
      ),
    );
  }
}
