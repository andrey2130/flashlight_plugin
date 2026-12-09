package ua.lab.smarthome.flashlight_plugin

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.camera2.CameraAccessException
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel.Result
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

// Коди помилок, які Dart-частина перетворює на FlashlightError.
internal enum class TorchError(
    val code: String,
) {
    NO_FLASH("NO_FLASH"),
    PERMISSION_DENIED("PERMISSION_DENIED"),
    CAMERA_UNAVAILABLE("CAMERA_UNAVAILABLE"),
    UNKNOWN("UNKNOWN"),
}

internal class TorchException(
    val error: TorchError,
    message: String,
) : Exception(message)

// Керує спалахом через CameraManager (Camera2 API).
// Робота з камерою йде на окремому потоці, щоб не блокувати
// головний (UI) потік Android; відповідь у Flutter повертається
// на головному потоці, як того вимагає MethodChannel.
internal class TorchController(
    private val context: Context,
) {
    private val cameraManager =
        context.getSystemService(Context.CAMERA_SERVICE) as? CameraManager
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    // Камера з фізичним спалахом (переважно задня); null — спалаху немає.
    private val cameraId: String? by lazy { findFlashCamera() }

    @Volatile
    private var isOn = false

    // Стан змінюється й ззовні (шторка швидких налаштувань) —
    // тримаємо його синхронним з системою.
    private val torchCallback =
        object : CameraManager.TorchCallback() {
            override fun onTorchModeChanged(
                id: String,
                enabled: Boolean,
            ) {
                // cameraId ліниво читає характеристики камери — без винятків тут.
                if (runCatching { id == cameraId }.getOrDefault(false)) isOn = enabled
            }
        }

    init {
        runCatching { cameraManager?.registerTorchCallback(torchCallback, mainHandler) }
    }

    fun toggle(result: Result) = runAsync(result) { setTorch(!isOn) }

    fun turnOff(result: Result) =
        runAsync(result) {
            if (isOn) setTorch(false)
            false
        }

    // Для життєвого циклу: без відповіді у Flutter і без винятків.
    fun turnOffQuietly() {
        if (!isOn || worker.isShutdown) return
        worker.execute { runCatching { setTorch(false) } }
    }

    fun release() {
        turnOffQuietly()
        runCatching { cameraManager?.unregisterTorchCallback(torchCallback) }
        worker.shutdown()
    }

    private fun runAsync(
        result: Result,
        action: () -> Boolean,
    ) {
        worker.execute {
            try {
                val value = action()
                mainHandler.post { result.success(value) }
            } catch (e: TorchException) {
                mainHandler.post { result.error(e.error.code, e.message, null) }
            } catch (e: CameraAccessException) {
                val code = TorchError.CAMERA_UNAVAILABLE.code
                mainHandler.post { result.error(code, e.message, null) }
            } catch (e: Exception) {
                mainHandler.post { result.error(TorchError.UNKNOWN.code, e.message, null) }
            }
        }
    }

    private fun setTorch(enabled: Boolean): Boolean {
        val id = ensureAvailable()
        cameraManager!!.setTorchMode(id, enabled)
        isOn = enabled
        return enabled
    }

    // Перевірки апаратного рівня перед зверненням до камери.
    private fun ensureAvailable(): String {
        val pm = context.packageManager
        if (!pm.hasSystemFeature(PackageManager.FEATURE_CAMERA_FLASH)) {
            throw TorchException(TorchError.NO_FLASH, "Device has no camera flash")
        }
        val permission = context.checkSelfPermission(FLASHLIGHT_PERMISSION)
        if (permission != PackageManager.PERMISSION_GRANTED) {
            throw TorchException(TorchError.PERMISSION_DENIED, "FLASHLIGHT permission missing")
        }
        if (cameraManager == null) {
            throw TorchException(TorchError.CAMERA_UNAVAILABLE, "CameraManager unavailable")
        }
        return cameraId ?: throw TorchException(TorchError.NO_FLASH, "No camera with flash")
    }

    private fun findFlashCamera(): String? {
        val manager = cameraManager ?: return null
        val withFlash =
            runCatching { manager.cameraIdList.toList() }
                .getOrDefault(emptyList())
                .filter { id ->
                    val chars = manager.getCameraCharacteristics(id)
                    chars.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
                }
        return withFlash.firstOrNull { id ->
            val chars = manager.getCameraCharacteristics(id)
            chars.get(CameraCharacteristics.LENS_FACING) == CameraCharacteristics.LENS_FACING_BACK
        } ?: withFlash.firstOrNull()
    }

    private companion object {
        // Константа прихована в SDK, тому вказуємо рядком (див. AndroidManifest.xml).
        const val FLASHLIGHT_PERMISSION = "android.permission.FLASHLIGHT"
    }
}
