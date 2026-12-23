package com.vicolo.chrono

import android.media.RingtoneManager
import android.view.WindowManager.LayoutParams
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "yolochrono/ringtones")
            .setMethodCallHandler { call, result ->
                if (call.method != "getAlarmSounds") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                // The media database can be slow, so keep it off the main thread.
                thread {
                    val sounds = runCatching { getAlarmSounds() }
                    runOnUiThread {
                        sounds.fold(
                            { result.success(it) },
                            { result.error("ringtones", it.message, null) },
                        )
                    }
                }
            }
    }

    private fun getAlarmSounds(): List<Map<String, String>> {
        val manager = RingtoneManager(applicationContext)
        manager.setType(RingtoneManager.TYPE_ALARM)
        val sounds = mutableListOf<Map<String, String>>()
        manager.cursor?.use { cursor ->
            while (cursor.moveToNext()) {
                val title = cursor.getString(RingtoneManager.TITLE_COLUMN_INDEX) ?: continue
                val uri = manager.getRingtoneUri(cursor.position) ?: continue
                sounds.add(mapOf("title" to title, "uri" to uri.toString()))
            }
        }
        return sounds
    }

    private fun setFlag(flag: Int, enabled: Boolean) {
        if (enabled) window.addFlags(flag) else window.clearFlags(flag)
    }
}
