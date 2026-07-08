import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TrustBadgeItem {
  final IconData icon;
  final String title;

  const TrustBadgeItem({
    required this.icon,
    required this.title,
  });
}

class TrustBadgesRow extends StatelessWidget {
  final List<TrustBadgeItem> items;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;

  const TrustBadgesRow({
    key,
    required this.items,
    this.iconColor = const Color(0xff6B8E3A),
    this.backgroundColor = const Color(0xFFFFF9EE),
    this.borderColor = const Color(0xFFF0E4C8),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(items.length * 2 - 1, (index) {
          // Even indices = badge, odd indices = divider
          if (index.isOdd) {
            return Container(
              height: 30,
              width: 1,
              color: borderColor,
              margin: const EdgeInsets.symmetric(horizontal: 10),
            );
          }

          final item = items[index ~/ 2];
          return Expanded(
            child: _BadgeContent(
              icon: item.icon,
              title: item.title,
              iconColor: iconColor,
            ),
          );
        }),
      ),
    );
  }
}

class _BadgeContent extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconColor;

  const _BadgeContent({
    required this.icon,
    required this.title,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
