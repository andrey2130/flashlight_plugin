// Причина, через яку ліхтарик не вдалося перемкнути.
enum FlashlightError {
  // Платформа без нативної реалізації (iOS, Web, desktop).
  unsupportedPlatform('UNSUPPORTED_PLATFORM'),
  // На пристрої немає спалаху (планшети, емулятори).
  noFlash('NO_FLASH'),
  // У маніфесті немає дозволу FLASHLIGHT.
  permissionDenied('PERMISSION_DENIED'),
  // Камера зайнята іншим застосунком або недоступна.
  cameraUnavailable('CAMERA_UNAVAILABLE'),
  unknown('UNKNOWN');

  const FlashlightError(this.code);

  // Код помилки, який повертає нативна частина через MethodChannel.
  final String code;

  static FlashlightError fromCode(String code) =>
      values.firstWhere((error) => error.code == code, orElse: () => unknown);
}

// Єдиний тип помилки плагіна. Застосунок ловить лише його —
// PlatformException назовні не виходить.
class FlashlightException implements Exception {
  const FlashlightException(this.error, [this.details]);

  final FlashlightError error;

  // Технічні подробиці з нативного коду (для логів).
  final String? details;

  @override
  String toString() => 'FlashlightException(${error.code}): $details';
}
