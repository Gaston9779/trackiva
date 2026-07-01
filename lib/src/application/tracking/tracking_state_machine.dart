import 'package:trackiva/src/domain/entities/tracking_state.dart';

class TrackingSignal {
  const TrackingSignal({
    required this.trigger,
    required this.speedKmh,
    required this.stationaryMinutes,
    required this.bluetoothConnected,
    required this.confidence,
  });

  final TrackingTrigger trigger;
  final double speedKmh;
  final int stationaryMinutes;
  final bool bluetoothConnected;
  final double confidence;
}

class TrackingStateMachine {
  const TrackingStateMachine();

  TrackingDecision reduce(TrackingState current, TrackingSignal signal) {
    switch (current) {
      case TrackingState.idle:
        final possible = signal.bluetoothConnected ||
            signal.trigger == TrackingTrigger.activityInVehicle ||
            signal.speedKmh >= 12;
        return possible
            ? TrackingDecision(
                nextState: TrackingState.possibleDriving,
                confidence: signal.confidence,
                requiresHighAccuracyGps: false,
                sampleIntervalSeconds: 20,
                reason: 'Possibile guida rilevata',
              )
            : const TrackingDecision(
                nextState: TrackingState.idle,
                confidence: 0,
                requiresHighAccuracyGps: false,
                sampleIntervalSeconds: 300,
              );
      case TrackingState.possibleDriving:
        if (signal.speedKmh >= 18 && signal.confidence >= 0.65) {
          return TrackingDecision(
            nextState: TrackingState.tracking,
            confidence: signal.confidence,
            requiresHighAccuracyGps: true,
            sampleIntervalSeconds: _intervalForSpeed(signal.speedKmh),
            reason: 'Guida confermata',
          );
        }
        return const TrackingDecision(
          nextState: TrackingState.possibleDriving,
          confidence: 0.45,
          requiresHighAccuracyGps: false,
          sampleIntervalSeconds: 30,
        );
      case TrackingState.tracking:
        if (signal.stationaryMinutes >= 4) {
          return const TrackingDecision(
            nextState: TrackingState.stopCandidate,
            confidence: 0.72,
            requiresHighAccuracyGps: false,
            sampleIntervalSeconds: 60,
            reason: 'Sosta persistente',
          );
        }
        return TrackingDecision(
          nextState: TrackingState.tracking,
          confidence: signal.confidence,
          requiresHighAccuracyGps: true,
          sampleIntervalSeconds: _intervalForSpeed(signal.speedKmh),
        );
      case TrackingState.stopCandidate:
        if (signal.speedKmh >= 10) {
          return TrackingDecision(
            nextState: TrackingState.tracking,
            confidence: signal.confidence,
            requiresHighAccuracyGps: true,
            sampleIntervalSeconds: _intervalForSpeed(signal.speedKmh),
          );
        }
        if (signal.stationaryMinutes >= 12 || !signal.bluetoothConnected) {
          return const TrackingDecision(
            nextState: TrackingState.completed,
            confidence: 0.82,
            requiresHighAccuracyGps: false,
            sampleIntervalSeconds: 300,
            reason: 'Viaggio completato',
          );
        }
        return const TrackingDecision(
          nextState: TrackingState.stopCandidate,
          confidence: 0.7,
          requiresHighAccuracyGps: false,
          sampleIntervalSeconds: 90,
        );
      case TrackingState.completed:
        return const TrackingDecision(
          nextState: TrackingState.idle,
          confidence: 1,
          requiresHighAccuracyGps: false,
          sampleIntervalSeconds: 300,
        );
    }
  }

  static int _intervalForSpeed(double speedKmh) {
    if (speedKmh > 70) return 5;
    if (speedKmh >= 20) return 10;
    return 25;
  }
}
