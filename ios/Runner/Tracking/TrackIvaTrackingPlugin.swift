import Flutter
import Foundation

final class TrackIvaTrackingPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    private var sink: FlutterEventSink?

    static func register(with registrar: FlutterPluginRegistrar) {
        let instance = TrackIvaTrackingPlugin()
        let method = FlutterMethodChannel(name: "trackiva/tracking", binaryMessenger: registrar.messenger())
        let events = FlutterEventChannel(name: "trackiva/tracking/events", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(instance, channel: method)
        events.setStreamHandler(instance)
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "configure":
            result(nil)
        case "startManualTrip":
            emit(type: "manual_start", payload: ["source": "ios"])
            result(nil)
        case "stopTrip":
            emit(type: "manual_stop", payload: ["source": "ios"])
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        sink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        sink = nil
        return nil
    }

    private func emit(type: String, payload: [String: Any]) {
        sink?([
            "type": type,
            "payload": payload,
            "timestamp": Int(Date().timeIntervalSince1970 * 1000)
        ])
    }
}

