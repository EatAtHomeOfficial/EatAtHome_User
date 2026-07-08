import 'package:flutter/material.dart';

class CustomOrderCard extends StatelessWidget {
  const CustomOrderCard({key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          /// Green Card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [
                  Color(0xff2F6B14),
                  Color(0xff6DAA1A),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 42, 20, 22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: "For Custom orders\nplease reach us in\n",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                        TextSpan(
                          text: "7397 7398 11/22",
                          style: TextStyle(
                            color: Color(0xffFFF5C3),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Icon(Icons.)
                Image.asset(
                  "assets/img/subscription/subscription_whatsapp.png",
                  height: 80,
                ),
              ],
            ),
          ),

          /// Badge
          Positioned(
            left: 80,
            top: -20,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xffF4F2E6),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                "Need something special?",
                style: TextStyle(
                  color: Color(0xff2F6B14),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),

          /// Avatar (Negative Position)
          Positioned(
            top: -40,
            left: 25,
            child: Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 4,
                ),
                color: Colors.white,
                image: DecorationImage(
                    image: AssetImage(
                        "assets/img/subscription/subscription_girl.png"),
                    fit: BoxFit.fill),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
