import Flutter
import UIKit

// Нативна реалізація ліхтарика є лише для Android.
// Dart-частина не викликає канал на iOS, але якщо виклик таки дійде —
// повертаємо зрозумілу помилку замість крешу.
public class FlashlightPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "flashlight_plugin",
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(FlashlightPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    result(
      FlutterError(
        code: "UNSUPPORTED_PLATFORM",
        message: "Flashlight is not supported on iOS",
        details: nil
      )
    )
  }
}
