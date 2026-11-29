package com.example.device_scope.device

import android.app.ActivityManager
import android.content.Context
import android.os.StatFs

internal class MemoryStorageMapper(private val context: Context) {
    fun memory(): Map<String, Any> {
        val manager = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
            ?: return unavailableMemory()
        val info = ActivityManager.MemoryInfo()
        manager.getMemoryInfo(info)
        return mapOf(
            "totalBytes" to DeviceValue.available(info.totalMem),
            "availableBytes" to DeviceValue.available(info.availMem),
            "lowMemory" to DeviceValue.available(info.lowMemory),
        )
    }

    fun storage(): Map<String, Any> = runCatching {
        val stats = StatFs(context.filesDir.absolutePath)
        mapOf(
            "totalBytes" to DeviceValue.available(stats.totalBytes),
            "availableBytes" to DeviceValue.available(stats.availableBytes),
            "scope" to DeviceValue.available("App-accessible internal storage volume"),
        )
    }.getOrElse {
        mapOf(
            "totalBytes" to DeviceValue.unavailable(),
            "availableBytes" to DeviceValue.unavailable(),
            "scope" to DeviceValue.available("App-accessible internal storage volume"),
        )
    }

    private fun unavailableMemory() = mapOf(
        "totalBytes" to DeviceValue.unavailable(),
        "availableBytes" to DeviceValue.unavailable(),
        "lowMemory" to DeviceValue.unavailable(),
    )
}
