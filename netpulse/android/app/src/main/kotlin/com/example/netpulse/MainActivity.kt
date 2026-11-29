package com.example.netpulse

import android.content.Context
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicLong

class MainActivity : FlutterActivity() {
    private val methodChannelName = "dev.netpulse/network"
    private val eventChannelName = "dev.netpulse/network_events"
    private val generation = AtomicLong(0)
    private var callback: ConnectivityManager.NetworkCallback? = null
    private var lastActiveNetwork: Network? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val manager = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        lastActiveNetwork = manager.activeNetwork

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "getSnapshot") {
                    result.success(snapshot(manager))
                } else {
                    result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                    if (callback != null) return
                    callback = object : ConnectivityManager.NetworkCallback() {
                        override fun onAvailable(network: Network) = emit(sink, manager)
                        override fun onLost(network: Network) = emit(sink, manager)
                        override fun onCapabilitiesChanged(network: Network, capabilities: NetworkCapabilities) = emit(sink, manager)
                        override fun onLinkPropertiesChanged(network: Network, properties: LinkProperties) = emit(sink, manager)
                    }
                    manager.registerDefaultNetworkCallback(callback!!)
                    sink.success(snapshot(manager))
                }

                override fun onCancel(arguments: Any?) {
                    callback?.let { manager.unregisterNetworkCallback(it) }
                    callback = null
                }
            })
    }

    private fun emit(sink: EventChannel.EventSink, manager: ConnectivityManager) {
        val activeNetwork = manager.activeNetwork
        if (activeNetwork != lastActiveNetwork) {
            lastActiveNetwork = activeNetwork
            generation.incrementAndGet()
        }
        runOnUiThread { sink.success(snapshot(manager)) }
    }

    private fun snapshot(manager: ConnectivityManager): Map<String, Any> {
        val network = manager.activeNetwork
        val capabilities = network?.let(manager::getNetworkCapabilities)
        val link = network?.let(manager::getLinkProperties)
        if (network == null || capabilities == null) {
            return mapOf(
                "generation" to generation.get(),
                "transports" to listOf("offline"),
                "localAddresses" to emptyList<String>(),
                "dnsServers" to emptyList<String>(),
                "hasInternetCapability" to false,
                "isValidated" to false,
            )
        }

        val transports = mutableListOf<String>()
        if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN)) transports += "vpn"
        if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET)) transports += "ethernet"
        if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)) transports += "wifi"
        if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)) transports += "cellular"
        if (transports.isEmpty()) transports += "other"

        val addresses = link?.linkAddresses
            ?.map { it.address }
            ?.filterNot { it.isLoopbackAddress || it.isLinkLocalAddress || it.isMulticastAddress }
            ?.map { it.hostAddress?.substringBefore('%') ?: "" }
            ?.filter { it.isNotEmpty() }
            ?: emptyList()
        val dns = link?.dnsServers
            ?.filterNot { it.isLoopbackAddress || it.isLinkLocalAddress || it.isMulticastAddress }
            ?.map { it.hostAddress ?: "" }
            ?.filter { it.isNotEmpty() }
            ?: emptyList()

        return mapOf(
            "generation" to generation.get(),
            "transports" to transports,
            "localAddresses" to addresses,
            "dnsServers" to dns,
            "hasInternetCapability" to capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET),
            "isValidated" to capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED),
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        val manager = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        callback?.let { manager.unregisterNetworkCallback(it) }
        callback = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
