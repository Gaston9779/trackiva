package com.trackiva

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var trackingEvents: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "trackiva/tracking"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "configure" -> result.success(null)
                "startManualTrip" -> {
                    emitTrackingEvent("manual_start")
                    result.success(null)
                }
                "stopTrip" -> {
                    emitTrackingEvent("manual_stop")
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "trackiva/tracking/events"
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                trackingEvents = events
            }

            override fun onCancel(arguments: Any?) {
                trackingEvents = null
            }
        })
    }

    private fun emitTrackingEvent(type: String) {
        trackingEvents?.success(
            mapOf(
                "type" to type,
                "payload" to mapOf("source" to "android"),
                "timestamp" to System.currentTimeMillis()
            )
        )
    }
}
