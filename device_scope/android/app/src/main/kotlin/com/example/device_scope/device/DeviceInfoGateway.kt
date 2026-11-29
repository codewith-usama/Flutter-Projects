package com.example.device_scope.device

import android.app.Activity

class DeviceInfoGateway(private val activity: Activity) {
    fun snapshot(): Map<String, Any> {
        val resources = MemoryStorageMapper(activity)
        val hardware = SensorCapabilityMapper(activity)
        return mapOf(
            "schemaVersion" to SCHEMA_VERSION,
            "capturedAtMillis" to System.currentTimeMillis(),
            "system" to SystemInfoMapper(activity).map(),
            "display" to DisplayInfoMapper(activity).map(),
            "memory" to resources.memory(),
            "storage" to resources.storage(),
            "battery" to BatteryThermalMapper(activity).map(),
            "capabilities" to hardware.capabilities(),
            "sensors" to hardware.sensors(),
            "app" to AppInfoMapper(activity).map(),
        )
    }

    companion object {
        const val SCHEMA_VERSION = 1

        /** Security boundary: only these top-level categories cross the channel. */
        val ALLOWED_CATEGORIES = setOf(
            "schemaVersion",
            "capturedAtMillis",
            "system",
            "display",
            "memory",
            "storage",
            "battery",
            "capabilities",
            "sensors",
            "app",
        )
    }
}
