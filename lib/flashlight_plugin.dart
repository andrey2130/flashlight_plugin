import 'package:flashlight_plugin/flashlight_plugin_platform_interface.dart';
import 'package:flashlight_plugin/src/flashlight_exception.dart';
import 'package:flutter/foundation.dart';

export 'package:flashlight_plugin/src/flashlight_exception.dart';

// Публічний API плагіна. Застосунок імпортує лише цей файл.
//
// Нативна реалізація є тільки для Android. На інших платформах
// методи не падають, а кидають [FlashlightException] з
// [FlashlightError.unsupportedPlatform] — застосунок показує
// користувачу попередження.
abstract final class FlashlightPlugin {
  // Чи є нативна реалізація для поточної платформи.
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // Перемикає ліхтарик і повертає новий стан (true — увімкнено).
  static Future<bool> toggle() async {
    _ensureSupported();
    return FlashlightPluginPlatform.instance.toggle();
  }

  // Вимикає ліхтарик. На непідтримуваних платформах нічого не робить.
  static Future<void> turnOff() async {
    if (!isSupported) return;
    await FlashlightPluginPlatform.instance.turnOff();
  }

  static void _ensureSupported() {
    if (isSupported) return;
    final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
    throw FlashlightException(
      FlashlightError.unsupportedPlatform,
      'Flashlight is not supported on $platform',
    );
  }
}
