package com.example.spacesense

import android.os.Environment
import android.os.StatFs
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "spacesense/storage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->
            if (call.method == "getStorageInfo") {
                try {
                    val stat = StatFs(Environment.getDataDirectory().path)
                    result.success(
                        mapOf(
                            "totalBytes" to stat.totalBytes,
                            "availableBytes" to stat.availableBytes
                        )
                    )
                } catch (error: Exception) {
                    result.error("STORAGE_READ_FAILED", error.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
