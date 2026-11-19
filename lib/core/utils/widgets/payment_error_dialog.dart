import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PaymentErrorDialog extends StatelessWidget {
  const PaymentErrorDialog({Key? key, required this.message, this.onRetry})
      : super(key: key);
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: const Color(0xFFFFFCF7),
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircleAvatar(
                  radius: 32,
                  backgroundColor: Color(0xFFFFEBDD),
                  child: Icon(Icons.error_outline_rounded,
                      color: Color(0xFFFF710B), size: 34)),
              const SizedBox(height: 18),
              Text('Payment could not be completed',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF332D28))),
              const SizedBox(height: 12),
              SelectableText(message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      height: 1.6,
                      color: const Color(0xFF77716B))),
              const SizedBox(height: 24),
              SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFF710B),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14))),
                    onPressed: () {
                      Navigator.pop(context);
                      onRetry?.call();
                    },
                    child: Text(onRetry == null ? 'Got it' : 'Retry',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  )),
              if (onRetry != null)
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel',
                        style: TextStyle(color: Color(0xFF77716B)))),
            ])),
      );
}
