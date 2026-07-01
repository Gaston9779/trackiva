import 'dart:async';

import 'package:flutter/services.dart';

class NativeTrackingBridge {
  NativeTrackingBridge({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  })  : _methodChannel =
            methodChannel ?? const MethodChannel('trackiva/tracking'),
        _eventChannel =
            eventChannel ?? const EventChannel('trackiva/tracking/events');

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  Stream<Map<String, Object?>> get events {
    return _eventChannel.receiveBroadcastStream().map((event) {
      return Map<String, Object?>.from(event as Map);
    });
  }

  Future<void> configure({required String? bluetoothDeviceId}) {
    return _methodChannel.invokeMethod<void>('configure', {
      'bluetoothDeviceId': bluetoothDeviceId,
    });
  }

  Future<void> startManualTrip() {
    return _methodChannel.invokeMethod<void>('startManualTrip');
  }

  Future<void> stopTrip() {
    return _methodChannel.invokeMethod<void>('stopTrip');
  }
}
