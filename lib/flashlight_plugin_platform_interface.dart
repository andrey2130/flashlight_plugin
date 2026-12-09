import 'package:flashlight_plugin/flashlight_plugin_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

// Контракт між публічним API і конкретною реалізацією.
// У тестах його можна підмінити без MethodChannel.
abstract class FlashlightPluginPlatform extends PlatformInterface {
  FlashlightPluginPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlashlightPluginPlatform _instance = MethodChannelFlashlightPlugin();

  static FlashlightPluginPlatform get instance => _instance;

  static set instance(FlashlightPluginPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  // Перемикає ліхтарик, повертає новий стан (true — увімкнено).
  Future<bool> toggle() {
    throw UnimplementedError('toggle() has not been implemented.');
  }

  // Вимикає ліхтарик, якщо він увімкнений.
  Future<void> turnOff() {
    throw UnimplementedError('turnOff() has not been implemented.');
  }
}
