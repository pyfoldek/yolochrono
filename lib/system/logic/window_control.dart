import 'package:clock_app/developer/logic/logger.dart';
import 'package:flutter/services.dart';

/// Window flags of the main activity. See MainActivity.kt.
class WindowControl {
  static const _channel = MethodChannel('yolochrono/window');

  /// Blocks screenshots and hides the app contents in the recents list.
  static Future<void> setSecure(bool value) => _call('setSecure', value);

  static Future<void> setKeepScreenOn(bool value) =>
      _call('setKeepScreenOn', value);

  /// From 0 to 1, or null to follow the system again.
  static Future<void> setBrightness(double? value) =>
      _call('setBrightness', value ?? -1.0);

  static Future<void> _call(String method, Object value) async {
    try {
      await _channel.invokeMethod<void>(method, value);
    } on PlatformException catch (e) {
      logger.e("Window control $method failed: ${e.message}");
    } on MissingPluginException {
      // No activity, as in tests and background isolates.
    }
  }
}
