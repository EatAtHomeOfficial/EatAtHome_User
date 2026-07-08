import 'package:get/get.dart';

class NotificationHelper {
  static String? _lastMessage;
  static DateTime? _lastShownAt;
  static const Duration _dedupeDuration = Duration(milliseconds: 1500);

  /// Shows a snackbar but suppresses duplicate messages shown within
  /// [_dedupeDuration]. Returns true if the snackbar was displayed.
  static bool show(String title, String message, {bool isError = false}) {
    final now = DateTime.now();
    if (_lastMessage != null && _lastMessage == message) {
      if (_lastShownAt != null &&
          now.difference(_lastShownAt!) < _dedupeDuration) {
        return false; // suppressed duplicate
      }
    }

    _lastMessage = message;
    _lastShownAt = now;

    Get.snackbar(title, message);
    return true;
  }
}
