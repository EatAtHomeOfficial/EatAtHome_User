import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';

/// Shows the server's coupon result without obscuring it in a transient toast.
class CouponResultDialog extends StatelessWidget {
  const CouponResultDialog({
    Key? key,
    required this.success,
    required this.message,
    this.minimumOrder,
  }) : super(key: key);

  final bool success;
  final String message;
  final int? minimumOrder;

  @override
  Widget build(BuildContext context) {
    final showMinimum = !success && minimumOrder != null;
    final accent = success ? const Color(0xFF00A878) : AppColors.orangeColor;
    return Dialog(
      backgroundColor: const Color(0xFFFFFCF7),
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: success
                      ? const Color(0xFFE6F8EF)
                      : const Color(0xFFFFEEDD),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  success
                      ? Icons.check_circle_outline
                      : Icons.local_offer_outlined,
                  color: accent,
                  size: 34,
                ),
              ),
              const SizedBox(height: 18),
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: success
                          ? 'Coupon applied!'
                          : showMinimum
                              ? 'Minimum order '
                              : 'Coupon not applied'),
                  if (showMinimum)
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: CurrencyAmount(
                        amount: minimumOrder.toString(),
                        iconSize: 20,
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF332D28)),
                      ),
                    ),
                ]),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF332D28),
                ),
              ),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: showMinimum
                          ? 'To apply this coupon, please add items worth '
                          : message),
                  if (showMinimum) ...[
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: CurrencyAmount(
                        amount: minimumOrder.toString(),
                        iconSize: 14,
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            height: 1.6,
                            color: const Color(0xFF77716B)),
                      ),
                    ),
                    const TextSpan(text: ' or more.'),
                  ],
                ]),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  height: 1.6,
                  color: const Color(0xFF77716B),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(colors: [
                    AppColors.orangeColor,
                    const Color(0xFFFFA000),
                  ]),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Got it',
                      style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
