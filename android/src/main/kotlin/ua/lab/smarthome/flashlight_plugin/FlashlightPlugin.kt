package ua.lab.smarthome.flashlight_plugin

import android.app.Activity
import android.app.Application
import android.os.Bundle
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

// Точка входу плагіна на Android: приймає виклики з MethodChannel
// і стежить за життєвим циклом Activity, щоб вимкнути ліхтарик,
// коли застосунок іде у фон.
class FlashlightPlugin :
    FlutterPlugin,
    MethodCallHandler,
    ActivityAware {
    private lateinit var channel: MethodChannel
    private var torch: TorchController? = null
    private var activity: Activity? = null

    private val lifecycleCallbacks =
        object : Application.ActivityLifecycleCallbacks {
            override fun onActivityStopped(stopped: Activity) {
                // Застосунок згорнуто — апаратний ресурс звільняємо.
                if (stopped === activity) torch?.turnOffQuietly()
            }

            override fun onActivityCreated(a: Activity, state: Bundle?) = Unit

            override fun onActivityStarted(a: Activity) = Unit

            override fun onActivityResumed(a: Activity) = Unit

            override fun onActivityPaused(a: Activity) = Unit

            override fun onActivitySaveInstanceState(a: Activity, state: Bundle) = Unit

            override fun onActivityDestroyed(a: Activity) = Unit
        }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
        torch = TorchController(binding.applicationContext)
    }

    override fun onMethodCall(
        call: MethodCall,
        result: Result,
    ) {
        val controller = torch
        if (controller == null) {
            result.error(TorchError.UNKNOWN.code, "Plugin is detached", null)
            return
        }
        when (call.method) {
            "toggle" -> controller.toggle(result)
            "turnOff" -> controller.turnOff(result)
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        torch?.release()
        torch = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.activity.application.registerActivityLifecycleCallbacks(lifecycleCallbacks)
    }

    override fun onDetachedFromActivity() {
        activity?.application?.unregisterActivityLifecycleCallbacks(lifecycleCallbacks)
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    private companion object {
        const val CHANNEL = "flashlight_plugin"
    }
}
