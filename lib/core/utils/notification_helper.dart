import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationHelper {
  static String? _lastMessage;
  static DateTime? _lastShownAt;
  static const Duration _dedupeDuration = Duration(milliseconds: 1500);
  static const String loginRequiredMessage = 'Please log in to continue.';

  static bool showLoginRequired() =>
      show('Login required', loginRequiredMessage);

  static bool show(
    String title,
    String message, {
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
    Widget? mainButton,
  }) {
    final now = DateTime.now();
    if (_lastMessage == message &&
        _lastShownAt != null &&
        now.difference(_lastShownAt!) < _dedupeDuration) {
      return false;
    }

    _lastMessage = message;
    _lastShownAt = now;

    final normalizedTitle = title.toLowerCase();
    final isSuccess = normalizedTitle.contains('success');
    final showErrorIcon = isError ||
        normalizedTitle.contains('error') ||
        normalizedTitle.contains('failed') ||
        normalizedTitle.contains('invalid') ||
        normalizedTitle.contains('not logged in');
    final displayTitle = showErrorIcon ? '' : title;
    final displayMessage = message
        .replaceAll(
          RegExp(r'an error occurred', caseSensitive: false),
          'Something went wrong',
        )
        .replaceAll(RegExp(r'\berror\b', caseSensitive: false), 'issue');
    final accent =
        isSuccess ? const Color(0xFF00A878) : const Color(0xFFFB5600);

    Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      duration: duration,
      backgroundColor: Colors.transparent,
      margin: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      padding: EdgeInsets.zero,
      borderRadius: 16,
      boxShadows: const [],
      mainButton: mainButton,
      messageText: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withOpacity(0.25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSuccess
                    ? Icons.check_circle_outline
                    : showErrorIcon
                        ? Icons.error_outline
                        : Icons.info_outline,
                color: accent,
                size: 23,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (displayTitle.isNotEmpty)
                    Text(
                      displayTitle,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF332D28),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Text(
                    displayMessage,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF77716B),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return true;
  }
}
