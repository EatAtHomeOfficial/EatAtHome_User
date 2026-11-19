import 'dart:io';

import 'package:flutter/services.dart';

class AppExit {
  static const MethodChannel _channel =
      MethodChannel('com.eatathomeuser/app_exit');

  static Future<void> close() async {
    if (Platform.isAndroid) {
      await _channel.invokeMethod<void>('close');
      return;
    }

    await SystemNavigator.pop();
  }
}
