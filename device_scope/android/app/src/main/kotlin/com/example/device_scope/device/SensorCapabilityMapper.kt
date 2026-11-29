package com.example.device_scope.device

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorManager

internal class SensorCapabilityMapper(private val context: Context) {
    fun sensors(): List<Map<String, Any?>> {
        val manager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
            ?: return emptyList()
        return manager.getSensorList(Sensor.TYPE_ALL)
            .sortedWith(compareBy(String.CASE_INSENSITIVE_ORDER) { it.name })
            .take(MAX_SENSORS)
            .map { sensor ->
                mapOf(
                    "name" to sensor.name,
                    "type" to sensor.stringType,
                    "vendor" to sensor.vendor,
                    "version" to sensor.version,
                    "maximumRange" to sensor.maximumRange.toDouble(),
                    "resolution" to sensor.resolution.toDouble(),
                    "powerMilliamp" to sensor.power.toDouble(),
                )
            }
    }

    fun capabilities(): Map<String, Any> {
        val packageManager = context.packageManager
        return mapOf(
            "camera" to feature(packageManager, PackageManager.FEATURE_CAMERA_ANY),
            "bluetooth" to feature(packageManager, PackageManager.FEATURE_BLUETOOTH),
            "bluetoothLe" to feature(packageManager, PackageManager.FEATURE_BLUETOOTH_LE),
            "nfc" to feature(packageManager, PackageManager.FEATURE_NFC),
            "gps" to feature(packageManager, PackageManager.FEATURE_LOCATION_GPS),
        )
    }

    private fun feature(packageManager: PackageManager, name: String) =
        DeviceValue.available(packageManager.hasSystemFeature(name))

    private companion object {
        const val MAX_SENSORS = 200
    }
}
