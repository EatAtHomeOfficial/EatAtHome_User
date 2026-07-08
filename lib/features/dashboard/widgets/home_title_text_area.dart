import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/home_controller.dart';

class HomeTitleTextArea extends StatelessWidget {
  final HomeController controller;

  const HomeTitleTextArea({
    key,
    required this.controller,
  });

  /// Greeting based on Indian Standard Time (IST)
  String getGreeting() {
    final ist =
        DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));

    final hour = ist.hour;

    if (hour >= 5 && hour < 12) {
      return "Good Morning";
    } else if (hour >= 12 && hour < 17) {
      return "Good Afternoon";
    } else if (hour >= 17 && hour < 21) {
      return "Good Evening";
    } else {
      return "Good Night";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        /// Greeting
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "${getGreeting()}, ",
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xffE3701D),
                ),
              ),
              TextSpan(
                text:
                    "${controller.userName!.value.isNotEmpty ? controller.userName!.value : 'Guest'}! ",
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xffE3701D),
                ),
              ),
              const WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: EdgeInsets.only(left: 2),
                  child: Text(
                    "👋",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 05),

        /// First Line
        Text(
          "Fresh home food,",
          style: GoogleFonts.dmSerifDisplay(
            fontSize: 22,
            height: 1.0,
            color: const Color(0xff2E2118),
          ),
        ),

        const SizedBox(height: 4),

        /// Second Line
        Row(
          children: [
            Text(
              "made with love",
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 22,
                height: 1.0,
                color: const Color(0xff3D6C1D),
              ),
            ),

            const SizedBox(width: 6),

            Image.asset(
              "assets/img/homescreen/home_decor_heart.png",
              width: 24,
              height: 24,
            ),

            // OR
            // Image.asset(
            //   "assets/icons/heart.png",
            //   width: 24,
            //   height: 24,
            // )
          ],
        ),
      ],
    );
  }
}
