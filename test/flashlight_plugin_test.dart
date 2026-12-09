import 'package:flashlight_plugin/flashlight_plugin.dart';
import 'package:flashlight_plugin/flashlight_plugin_method_channel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannelFlashlightPlugin.methodChannel;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;

  // Імітація нативної частини: handler відповідає замість Kotlin-коду.
  void mockNative(Object? Function(MethodCall call) handler) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return handler(call);
    });
  }

  setUp(() {
    calls = [];
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('toggle returns new torch state from native side', () async {
    var isOn = false;
    mockNative((_) => isOn = !isOn);
    expect(await FlashlightPlugin.toggle(), isTrue);
    expect(await FlashlightPlugin.toggle(), isFalse);
    expect(calls, ['toggle', 'toggle']);
  });

  test('native error codes become FlashlightException', () async {
    mockNative((_) => throw PlatformException(code: 'NO_FLASH'));
    await expectLater(
      FlashlightPlugin.toggle(),
      throwsA(
        isA<FlashlightException>().having(
          (e) => e.error,
          'error',
          FlashlightError.noFlash,
        ),
      ),
    );
  });

  test('missing native implementation is reported as unsupported', () async {
    await expectLater(
      FlashlightPlugin.toggle(),
      throwsA(
        isA<FlashlightException>().having(
          (e) => e.error,
          'error',
          FlashlightError.unsupportedPlatform,
        ),
      ),
    );
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    test('${platform.name}: no channel call, unsupported error', () async {
      debugDefaultTargetPlatformOverride = platform;
      mockNative((_) => true);
      expect(FlashlightPlugin.isSupported, isFalse);
      await expectLater(
        FlashlightPlugin.toggle(),
        throwsA(isA<FlashlightException>()),
      );
      await FlashlightPlugin.turnOff();
      expect(calls, isEmpty);
    });
  }

  test('unknown error code maps to FlashlightError.unknown', () {
    expect(FlashlightError.fromCode('WAT'), FlashlightError.unknown);
    expect(
      FlashlightError.fromCode('CAMERA_UNAVAILABLE'),
      FlashlightError.cameraUnavailable,
    );
  });
}
