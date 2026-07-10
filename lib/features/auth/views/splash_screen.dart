import 'package:flutter/material.dart';

import '../../../core/controllers/splash_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import 'package:get/get.dart';
import 'package:gap/gap.dart';
import 'dart:math' as math;

class Splash extends StatelessWidget {
  const Splash({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AppColors appColors = Get.find();
    final SplashController _controller = Get.find<SplashController>();

    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: Stack(
        children: [
          Positioned.fill(
              child: Image.asset(
            'assets/img/splash_screen_bg.png',
            fit: BoxFit.cover,
          )),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/img/HOME-FOOD-LOGO1.png',
                    width: 200,
                    fit: BoxFit.fill,
                  ),
                  // const SizedBox(height: 28),

                  /// Divider Heart Divider
                  SizedBox(
                    width: 200,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Flexible(
                          child: Divider(
                            color: Color(0xffFF6B00),
                            thickness: 1.2,
                            endIndent: 12,
                          ),
                        ),
                        const Icon(
                          Icons.favorite_border,
                          color: Color(0xffFF6B00),
                          size: 28,
                        ),
                        const Flexible(
                          child: Divider(
                            color: Color(0xffFF6B00),
                            thickness: 1.2,
                            indent: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// Tagline
                  const Text(
                    "Fresh home food,\nmade with love ❤️",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: Color(0xff4B2E2B),
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// Dynamic Loading Message
                  Obx(
                    () => AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: Container(
                        width: 230,
                        key: ValueKey(_controller.loadingText.value),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFFFEF7ED),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(.08),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.groups_2_sharp,
                              color: Color(0xffFF6B00),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                _controller.loadingText.value,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xff4B2E2B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Loader
                  const ForkLoader(),
                  const SizedBox(height: 200),

                  // const Spacer(),
                ],
              ),
            ],
          )
        ],
      ),
      // children: [
      //     Row(
      //       mainAxisAlignment: MainAxisAlignment.center,
      //       children: [
      // Image.asset(
      //   'assets/img/HOME-FOOD-LOGO1.png',
      //   width: 150,
      //   fit: BoxFit.cover,
      // ),
      //       ],
      //     ),
      //     Gap(20),
      //     CircularProgressIndicator(
      //       color: AppColors.loaderColor,
      //     ),
      //   ],
      // ),
    );
  }
}

class ForkLoader extends StatefulWidget {
  const ForkLoader({key});

  @override
  State<ForkLoader> createState() => _ForkLoaderState();
}

class _ForkLoaderState extends State<ForkLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          /// Rotating Orbit
          AnimatedBuilder(
            animation: controller,
            builder: (_, child) {
              return Transform.rotate(
                angle: controller.value * 2 * math.pi,
                child: child,
              );
            },
            child: CustomPaint(
              size: const Size(80, 80),
              painter: OrbitPainter(),
            ),
          ),

          /// Static Fork
          Positioned(
            top: 30,
            child: ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: 0.72,
                child: Image.asset(
                  "assets/img/fork_icon.png",
                  width: 50,
                  height: 50,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    const orbitColor = Color(0xffFF6B00);

    const strokeWidth = 4.5;

    final arcPaint = Paint()
      ..color = orbitColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()..color = orbitColor;

    final radius = size.width / 2 - 10;

    final rect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    //-----------------------------
    // TOP ARC
    //-----------------------------

    const topStart = -0.30 * math.pi;
    const topSweep = 0.58 * math.pi;

    canvas.drawArc(
      rect,
      topStart,
      topSweep,
      false,
      arcPaint,
    );

    //-----------------------------
    // BOTTOM ARC
    //-----------------------------

    const bottomStart = 0.72 * math.pi;
    const bottomSweep = 0.58 * math.pi;

    canvas.drawArc(
      rect,
      bottomStart,
      bottomSweep,
      false,
      arcPaint,
    );

    //-----------------------------
    // DOT SIZE
    //-----------------------------

    const dotRadius = strokeWidth / 2;

    //-----------------------------
    // ORBIT DOTS
    //-----------------------------

    final orbitDotAngles = <double>[
      topStart + topSweep + 0.35,
      topStart + topSweep + 0.95,
      topStart + topSweep + 1.55,
      bottomStart + bottomSweep + 0.35,
      bottomStart + bottomSweep + 0.95,
      bottomStart + bottomSweep + 1.55,
    ];

    for (final angle in orbitDotAngles) {
      drawDot(
        canvas,
        center,
        radius,
        angle,
        dotRadius,
        dotPaint,
      );
    }
  }

  void drawDot(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    double dotRadius,
    Paint paint,
  ) {
    final dx = center.dx + radius * math.cos(angle);
    final dy = center.dy + radius * math.sin(angle);

    canvas.drawCircle(
      Offset(dx, dy),
      dotRadius,
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
