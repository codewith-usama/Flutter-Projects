package com.example.device_scope.device

import android.content.Context
import android.os.Build
import java.util.TimeZone

internal class SystemInfoMapper(private val context: Context) {
    fun map(): Map<String, Any> {
        val locale = context.resources.configuration.locales[0]
        return mapOf(
            "manufacturer" to DeviceValue.optional(Build.MANUFACTURER.takeIf(String::isNotBlank)),
            "model" to DeviceValue.optional(Build.MODEL.takeIf(String::isNotBlank)),
            "device" to DeviceValue.optional(Build.DEVICE.takeIf(String::isNotBlank)),
            "androidVersion" to DeviceValue.optional(Build.VERSION.RELEASE.takeIf(String::isNotBlank)),
            "apiLevel" to DeviceValue.available(Build.VERSION.SDK_INT),
            "securityPatch" to DeviceValue.optional(Build.VERSION.SECURITY_PATCH.takeIf(String::isNotBlank)),
            "buildType" to DeviceValue.optional(Build.TYPE.takeIf(String::isNotBlank)),
            "buildTags" to DeviceValue.optional(Build.TAGS.takeIf(String::isNotBlank)),
            "locale" to DeviceValue.optional(locale.toLanguageTag().takeIf(String::isNotBlank)),
            "timeZone" to DeviceValue.optional(TimeZone.getDefault().id.takeIf(String::isNotBlank)),
            "abis64" to DeviceValue.available(Build.SUPPORTED_64_BIT_ABIS.toList()),
            "abis32" to DeviceValue.available(Build.SUPPORTED_32_BIT_ABIS.toList()),
        )
    }
}
