import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TrustBanner extends StatelessWidget {
  const TrustBanner({key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          decoration: BoxDecoration(
            color: const Color(0xffF9FCF8),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xffE8F2E6),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.03),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: const [
              Expanded(
                child: _FeatureItem(
                  icon: Icons.eco_outlined,
                  title: "Freshly prepared\nafter you order",
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _FeatureItem(
                  icon: Icons.restaurant_menu,
                  title: "Made by verified\nhome chefs",
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _FeatureItem(
                  icon: Icons.delivery_dining,
                  title: "Live order\ntracking",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const _FeatureItem({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: const Color(0xff2E7D32),
          size: 20,
        ),
        const SizedBox(height: 05),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 10,
            height: 1,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
