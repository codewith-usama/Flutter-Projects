package com.example.device_scope.device

internal object DeviceValue {
    fun available(value: Any): Map<String, Any> = mapOf(
        "status" to "available",
        "value" to value,
    )

    fun unavailable(): Map<String, Any> = mapOf("status" to "unavailable")

    fun unsupported(): Map<String, Any> = mapOf("status" to "unsupported")

    fun optional(value: Any?): Map<String, Any> =
        if (value == null) unavailable() else available(value)
}
