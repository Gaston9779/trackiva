import 'package:flutter_test/flutter_test.dart';
import 'package:trackiva/src/application/tracking/tracking_state_machine.dart';
import 'package:trackiva/src/domain/entities/tracking_state.dart';

void main() {
  test('moves from idle to possible driving on bluetooth signal', () {
    final decision = const TrackingStateMachine().reduce(
      TrackingState.idle,
      const TrackingSignal(
        trigger: TrackingTrigger.bluetoothConnected,
        speedKmh: 0,
        stationaryMinutes: 0,
        bluetoothConnected: true,
        confidence: 0.7,
      ),
    );

    expect(decision.nextState, TrackingState.possibleDriving);
    expect(decision.requiresHighAccuracyGps, isFalse);
  });
}
