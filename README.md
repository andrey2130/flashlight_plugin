# flashlight_plugin

Flutter-плагін для керування апаратним ліхтариком. Нативна реалізація є
тільки для **Android** (Kotlin, `CameraManager` / Camera2 API). На інших
платформах плагін не падає, а кидає `FlashlightException` з
`FlashlightError.unsupportedPlatform`.

## Підключення

```yaml
dependencies:
  flashlight_plugin:
    git:
      url: https://github.com/andrey2130/flashlight_plugin.git
```

## Використання

```dart
import 'package:flashlight_plugin/flashlight_plugin.dart';

try {
  final isOn = await FlashlightPlugin.toggle();
} on FlashlightException catch (e) {
  switch (e.error) {
    case FlashlightError.unsupportedPlatform: // iOS, Web, desktop
    case FlashlightError.noFlash: // планшет / емулятор без спалаху
    case FlashlightError.permissionDenied:
    case FlashlightError.cameraUnavailable: // камера зайнята
    case FlashlightError.unknown:
  }
}
```

| API | Опис |
|---|---|
| `FlashlightPlugin.isSupported` | чи є нативна реалізація для поточної платформи |
| `FlashlightPlugin.toggle()` | перемикає ліхтарик, повертає новий стан |
| `FlashlightPlugin.turnOff()` | вимикає ліхтарик (на непідтримуваних платформах нічого не робить) |

## Як це працює

- **Dart.** `FlashlightPlugin` — статичний публічний API.
  `MethodChannelFlashlightPlugin` — єдине місце з `MethodChannel('flashlight_plugin')`.
  Платформа перевіряється ще до виклику каналу. `PlatformException` і
  `MissingPluginException` перетворюються на `FlashlightException`.
- **Android.** `TorchController` перед кожним викликом перевіряє:
  - `PackageManager.FEATURE_CAMERA_FLASH`;
  - дозвіл `android.permission.FLASHLIGHT` з маніфесту плагіна
    (`uses-feature camera.flash` має `required="false"`);
  - наявність камери з `FLASH_INFO_AVAILABLE`.

  `setTorchMode` викликається на окремому потоці (`Executor`), щоб не блокувати
  UI-потік, а результат повертається у Flutter на головному потоці.
  `TorchCallback` тримає стан синхронним, навіть якщо ліхтарик перемкнули зі
  шторки.
- **Життєвий цикл.** Коли Activity переходить у `onStop` (застосунок згорнуто),
  ліхтарик вимикається. Так само він вимикається, коли плагін відʼєднується
  від engine.
- **iOS.** Swift-заглушка повертає `UNSUPPORTED_PLATFORM`, якщо виклик таки
  дійде до нативної частини.

## Перевірка

```bash
flutter analyze --fatal-infos --fatal-warnings
flutter test
cd example && flutter run   # на реальному Android-пристрої
```
