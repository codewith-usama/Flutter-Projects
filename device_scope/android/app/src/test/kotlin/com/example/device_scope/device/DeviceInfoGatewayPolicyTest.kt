package com.example.device_scope.device

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DeviceInfoGatewayPolicyTest {
    @Test
    fun allowlistContainsOnlyExpectedCategories() {
        assertTrue(DeviceInfoGateway.ALLOWED_CATEGORIES.contains("system"))
        assertTrue(DeviceInfoGateway.ALLOWED_CATEGORIES.contains("sensors"))
        val joined = DeviceInfoGateway.ALLOWED_CATEGORIES.joinToString(" ").lowercase()
        listOf("imei", "imsi", "androidid", "serial", "mac", "installedapps").forEach {
            assertFalse("Sensitive category leaked: $it", joined.contains(it))
        }
    }
}
