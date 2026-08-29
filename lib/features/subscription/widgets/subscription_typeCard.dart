import 'package:flutter/material.dart';

class StandardPlanCard extends StatelessWidget {
  const StandardPlanCard({
    key,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.features,
    required this.onPressed,
    this.badgeText,
    this.availabilityText,
    this.width = 250,
    this.accentColor = const Color(0xFFF97316), // orange
    this.imageHeight = 140,
    this.locked = false,
  });

  final String imageUrl;
  final String title;
  final String subtitle;
  final List<String> features;
  final VoidCallback onPressed;
  final String? badgeText;

  /// Optional extra line shown under [subtitle], e.g. "(Available soon)".
  final String? availabilityText;
  final double width;
  final Color accentColor;
  final double imageHeight;

  /// When true, the card renders in a disabled/grayscale "locked" state:
  /// desaturated image, lock icon instead of badge/leaf, gray text,
  /// gray checkmarks, and a disabled CTA button.
  final bool locked;

  static const Color _lockedGray = Color(0xFF9CA3AF);
  static const Color _lockedBg = Color(0xFFF3F4F6);
  static const Color _lockedBorder = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    final Color titleColor = locked ? _lockedGray : accentColor;
    final Color iconColor = locked ? _lockedGray : accentColor;
    final Color cardBg = locked ? _lockedBg : const Color(0xFFFFF7ED);
    final Color cardBorder = locked ? _lockedBorder : const Color(0xFFFFE4CC);
    final Color buttonColor = locked ? const Color(0xFFD1D5DB) : accentColor;

    return GestureDetector(
      onTap: locked ? null : onPressed,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: cardBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ---- Image header with badge ----
            _ImageHeader(
              imageUrl: imageUrl,
              badgeText: locked ? null : badgeText,
              accentColor: accentColor,
              height: imageHeight,
              locked: locked,
            ),

            // ---- Leaf / lock icon, overlapping image bottom edge ----
            Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: locked ? Colors.white.withOpacity(0.9) : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: cardBorder, width: 1.5),
                ),
                child: Icon(
                  locked ? Icons.lock_outline : Icons.eco_outlined,
                  color: iconColor,
                  size: 22,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  Transform.translate(
                    offset: const Offset(0, -12),
                    child: Column(
                      children: [
                        // ---- Title ----
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // ---- Subtitle ----
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color:
                                locked ? _lockedGray : const Color(0xFF1F2937),
                            height: 1.3,
                          ),
                        ),
                        if (availabilityText != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            availabilityText!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _lockedGray,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ---- Feature checklist ----
                  Column(
                    children: [
                      for (int i = 0; i < features.length; i++) ...[
                        _FeatureRow(
                          text: features[i],
                          accentColor: accentColor,
                          locked: locked,
                        ),
                        if (i != features.length - 1)
                          Divider(
                            height: 20,
                            thickness: 1,
                            color: locked
                                ? _lockedBorder
                                : const Color(0xFFFCE4CC),
                          ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ---- CTA button ----
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: locked ? null : onPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        disabledBackgroundColor: buttonColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      child: const Icon(Icons.arrow_forward,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageHeader extends StatelessWidget {
  const _ImageHeader({
    required this.imageUrl,
    required this.badgeText,
    required this.accentColor,
    required this.height,
    this.locked = false,
  });

  final String imageUrl;
  final String? badgeText;
  final Color accentColor;
  final double height;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFFFFE4CC),
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined,
            size: 32, color: Colors.white),
      ),
    );

    if (locked) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: Opacity(opacity: 0.55, child: image),
      );
    }

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(28),
        topRight: Radius.circular(28),
      ),
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: height,
            child: image,
          ),
          if (badgeText != null)
            Positioned(
              top: 12,
              left: 14,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      badgeText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.text,
    required this.accentColor,
    this.locked = false,
  });

  final String text;
  final Color accentColor;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: locked ? const Color(0xFFD1D5DB) : const Color(0xFF22A35E),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 14),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: locked ? const Color(0xFF9CA3AF) : const Color(0xFF374151),
            ),
          ),
        ),
      ],
    );
  }
}
