import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_color_constants.dart';

class CustomGridContainer extends StatelessWidget {
  final String kitchenImg;
  final String kitchenName;
  final String kitchenRatings;
  final String kitchenDistance;

  /// if provided, [kitchenDistanceFuture] will be used instead of
  /// [kitchenDistance] in the UI. This helps when distance calculation
  /// is asynchronous (Distance Matrix API).
  final Future<String>? kitchenDistanceFuture;
  final bool? isClosed;
  final String? heroTag;

  CustomGridContainer(
      {Key? key,
      required this.kitchenImg,
      required this.kitchenName,
      required this.kitchenRatings,
      required this.kitchenDistance,
      this.kitchenDistanceFuture,
      this.isClosed,
      this.heroTag})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double width =
        MediaQuery.of(context).size.width; // Adjusted for margin
    final double height = MediaQuery.of(context).size.height;
    return Card(
      elevation: 30,
      child: Container(
        // margin: const EdgeInsets.symmetric(horizontal: 20.0),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
          // boxShadow: [
          //   BoxShadow(
          //     color: Colors.grey.withOpacity(0.2),
          //     blurRadius: 4,
          //     offset: const Offset(5, 8),
          //   ),
          // ],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: heroTag ?? 'kitchen_image_${kitchenName.hashCode}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: kitchenImg,
                      memCacheWidth: (MediaQuery.sizeOf(context).width /
                              2 *
                              MediaQuery.devicePixelRatioOf(context))
                          .ceil(),
                      height: 75,
                      width: width,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Image.asset(
                        'assets/img/ic_kitchen.png',
                        height: 75,
                        width: width,
                        fit: BoxFit.contain,
                      ),
                      errorWidget: (_, __, ___) => Image.asset(
                        'assets/img/ic_kitchen.png',
                        height: 75,
                        width: width,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                Gap(5),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    kitchenName,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Spacer(),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      kitchenDistanceFuture != null
                          ? FutureBuilder<String>(
                              future: kitchenDistanceFuture,
                              builder: (context, snapshot) {
                                String txt;
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  txt = '...';
                                } else if (snapshot.hasError) {
                                  txt = 'Error';
                                } else {
                                  txt = snapshot.data ?? '';
                                }
                                return Text(
                                  txt,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                );
                              },
                            )
                          : Text(
                              "${kitchenDistance}",
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      Gap(5),
                      Text(
                        kitchenRatings,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                )),
            Visibility(
              visible: isClosed != null && isClosed!,
              child: Positioned(
                  child: Container(
                // color: Colors.grey.withValues(alpha: 0.5),
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SizedBox(
                    height: 80,
                    width: 80,
                    child: Image.asset(
                      "assets/img/closed.png",
                      height: 80,
                      width: 80,
                    )),
              )),
            )
          ],
        ),
      ),
    );
  }
}
