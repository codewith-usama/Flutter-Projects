package com.example.device_scope.device

import android.app.Activity
import android.content.res.Configuration
import android.graphics.Point
import android.os.Build
import android.util.DisplayMetrics

@Suppress("DEPRECATION")
internal class DisplayInfoMapper(private val activity: Activity) {
    fun map(): Map<String, Any> {
        val densityMetrics = activity.resources.displayMetrics
        val physicalMetrics = DisplayMetrics()
        activity.windowManager.defaultDisplay.getRealMetrics(physicalMetrics)

        val windowPixels = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val bounds = activity.windowManager.currentWindowMetrics.bounds
            Point(bounds.width(), bounds.height())
        } else {
            Point().also(activity.windowManager.defaultDisplay::getSize)
        }

        val refreshRates = activity.windowManager.defaultDisplay.supportedModes
            .map { it.refreshRate.toDouble() }
            .distinct()
            .sorted()

        val orientation = when (activity.resources.configuration.orientation) {
            Configuration.ORIENTATION_LANDSCAPE -> "Landscape"
            Configuration.ORIENTATION_PORTRAIT -> "Portrait"
            else -> "Undefined"
        }

        return mapOf(
            "physicalWidthPixels" to DeviceValue.available(physicalMetrics.widthPixels),
            "physicalHeightPixels" to DeviceValue.available(physicalMetrics.heightPixels),
            "windowWidthPixels" to DeviceValue.available(windowPixels.x),
            "windowHeightPixels" to DeviceValue.available(windowPixels.y),
            "windowWidthDp" to DeviceValue.available(windowPixels.x / densityMetrics.density.toDouble()),
            "windowHeightDp" to DeviceValue.available(windowPixels.y / densityMetrics.density.toDouble()),
            "density" to DeviceValue.available(densityMetrics.density.toDouble()),
            "densityDpi" to DeviceValue.available(densityMetrics.densityDpi),
            "refreshRates" to DeviceValue.available(refreshRates),
            "fontScale" to DeviceValue.available(activity.resources.configuration.fontScale.toDouble()),
            "orientation" to DeviceValue.available(orientation),
        )
    }
}
