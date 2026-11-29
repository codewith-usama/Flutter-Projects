package com.example.device_scope.device

import android.content.Context
import android.content.pm.ApplicationInfo
import android.os.Build

@Suppress("DEPRECATION")
internal class AppInfoMapper(private val context: Context) {
    fun map(): Map<String, Any> {
        val packageInfo = context.packageManager.getPackageInfo(context.packageName, 0)
        val versionCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageInfo.longVersionCode
        } else {
            packageInfo.versionCode.toLong()
        }
        val appInfo = context.applicationInfo
        return mapOf(
            "name" to DeviceValue.available(context.packageManager.getApplicationLabel(appInfo).toString()),
            "packageName" to DeviceValue.available(context.packageName),
            "versionName" to DeviceValue.optional(packageInfo.versionName),
            "versionCode" to DeviceValue.available(versionCode),
            "targetSdk" to DeviceValue.available(appInfo.targetSdkVersion),
            "firstInstallMillis" to DeviceValue.available(packageInfo.firstInstallTime),
            "lastUpdateMillis" to DeviceValue.available(packageInfo.lastUpdateTime),
            "debug" to DeviceValue.available((appInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0),
        )
    }
}
