package com.example.device_scope

import android.content.Intent
import com.example.device_scope.device.DeviceInfoGateway
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val gateway = DeviceInfoGateway(this)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getSnapshot" -> runCatching(gateway::snapshot)
                    .onSuccess(result::success)
                    .onFailure {
                        result.error("snapshot_failed", "Device information could not be read.", null)
                    }

                "shareReport" -> {
                    val report = call.argument<String>("report")
                    if (report.isNullOrBlank() || report.length > MAX_REPORT_LENGTH) {
                        result.error("invalid_report", "The diagnostic report is invalid.", null)
                    } else {
                        val sendIntent = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_SUBJECT, "DeviceScope diagnostic report")
                            putExtra(Intent.EXTRA_TEXT, report)
                        }
                        startActivity(Intent.createChooser(sendIntent, "Share diagnostic report"))
                        result.success(null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private companion object {
        const val CHANNEL_NAME = "dev.devicescope/device_info"
        const val MAX_REPORT_LENGTH = 100_000
    }
}
