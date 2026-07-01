enum TrackingState {
  idle,
  possibleDriving,
  tracking,
  stopCandidate,
  completed,
}

enum TrackingTrigger {
  bluetoothConnected,
  activityInVehicle,
  coreMotionAutomotive,
  significantMovement,
  speedAboveThreshold,
  geofenceExit,
  manualStart,
}

class TrackingDecision {
  const TrackingDecision({
    required this.nextState,
    required this.confidence,
    required this.requiresHighAccuracyGps,
    required this.sampleIntervalSeconds,
    this.reason,
  });

  final TrackingState nextState;
  final double confidence;
  final bool requiresHighAccuracyGps;
  final int sampleIntervalSeconds;
  final String? reason;
}
