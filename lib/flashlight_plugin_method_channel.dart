import 'package:flashlight_plugin/flashlight_plugin_platform_interface.dart';
import 'package:flashlight_plugin/src/flashlight_exception.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Реалізація через MethodChannel. Увесь код каналу живе тут,
// застосунок про нього не знає.
class MethodChannelFlashlightPlugin extends FlashlightPluginPlatform {
  @visibleForTesting
  static const MethodChannel methodChannel = MethodChannel('flashlight_plugin');

  @override
  Future<bool> toggle() async {
    final isOn = await _invoke(
      () => methodChannel.invokeMethod<bool>('toggle'),
    );
    return isOn ?? false;
  }

  @override
  Future<void> turnOff() =>
      _invoke(() => methodChannel.invokeMethod<void>('turnOff'));

  // Перетворює помилки каналу на [FlashlightException].
  Future<T> _invoke<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      throw FlashlightException(FlashlightError.fromCode(e.code), e.message);
    } on MissingPluginException catch (e) {
      // Нативної частини немає (платформа без реалізації).
      throw FlashlightException(FlashlightError.unsupportedPlatform, e.message);
    }
  }
}
