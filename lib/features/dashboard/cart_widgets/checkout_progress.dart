import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum CheckoutStep {
  cart,
  address,
  payment,
}

class CheckoutProgress extends StatelessWidget {
  final CheckoutStep currentStep;

  const CheckoutProgress({
    key,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        // color: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 0,
        ),
        child: Column(
          children: [
            Divider(
              height: 1,
              color: Colors.grey.shade200,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _step(
                    title: "Cart",
                    icon: Icons.shopping_cart_outlined,
                    state: _stateFor(CheckoutStep.cart),
                  ),
                ),
                _arrow(),
                Expanded(
                  child: _step(
                    title: "Address",
                    icon: Icons.location_on_outlined,
                    state: _stateFor(CheckoutStep.address),
                  ),
                ),
                _arrow(),
                Expanded(
                  child: _step(
                    title: "Payment",
                    icon: Icons.credit_card_outlined,
                    state: _stateFor(CheckoutStep.payment),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Divider(
              height: 1,
              color: Colors.grey.shade200,
            ),
          ],
        ),
      ),
    );
  }

  int _stateFor(CheckoutStep step) {
    final current = currentStep.index;

    if (step.index < current) return 2; // completed
    if (step.index == current) return 1; // active
    return 0; // inactive
  }

  Widget _arrow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Icon(
        Icons.chevron_right,
        size: 18,
        color: Colors.grey.shade400,
      ),
    );
  }

  Widget _step({
    required String title,
    required IconData icon,
    required int state,
  }) {
    Color bg;
    Color iconColor;
    Color textColor;
    Border? border;

    switch (state) {
      case 2:
        bg = const Color(0xff16A34A);
        iconColor = Colors.white;
        textColor = Colors.black87;
        break;

      case 1:
        bg = const Color(0xffF97316);
        iconColor = Colors.white;
        textColor = const Color(0xffF97316);
        break;

      default:
        bg = Colors.white;
        iconColor = Colors.black87;
        textColor = Colors.black87;
        border = Border.all(
          color: Colors.grey.shade300,
        );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            border: border,
          ),
          child: Icon(
            state == 2 ? Icons.check : icon,
            size: 16,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}
