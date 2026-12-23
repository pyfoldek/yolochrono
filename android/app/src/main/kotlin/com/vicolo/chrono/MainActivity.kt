package com.vicolo.chrono

import android.view.WindowManager.LayoutParams
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "yolochrono/window")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecure" ->
                        setFlag(LayoutParams.FLAG_SECURE, call.arguments as Boolean)
                    "setKeepScreenOn" ->
                        setFlag(LayoutParams.FLAG_KEEP_SCREEN_ON, call.arguments as Boolean)
                    "setBrightness" -> {
                        val attributes = window.attributes
                        attributes.screenBrightness = (call.arguments as Double).toFloat()
                        window.attributes = attributes
                    }
                    else -> {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                }
                result.success(null)
            }
    }

    private fun setFlag(flag: Int, enabled: Boolean) {
        if (enabled) window.addFlags(flag) else window.clearFlags(flag)
    }
}
