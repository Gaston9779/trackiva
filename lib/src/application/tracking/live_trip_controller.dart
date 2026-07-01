import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as permissions;
import 'package:trackiva/src/application/routing/route_enrichment_service.dart';
import 'package:trackiva/src/application/setup/setup_controller.dart';
import 'package:trackiva/src/domain/entities/vehicle.dart';
import 'package:trackiva/src/domain/services/trip_cost_estimator.dart';
import 'package:trackiva/src/infrastructure/local/trip_persistence_service.dart';

const _unset = Object();

final liveTripControllerProvider =
    StateNotifierProvider<LiveTripController, LiveTripState>((ref) {
  final setup = ref.watch(appSetupControllerProvider);
  return LiveTripController(
    estimator: const TripCostEstimator(),
    persistenceService: ref.watch(tripPersistenceServiceProvider),
    vehicle: setup.vehicle ?? defaultVehicle,
  );
});

const defaultVehicle = Vehicle(
  id: 'demo-vehicle',
  userId: 'local-user',
  plate: 'AUTO',
  make: 'Veicolo',
  model: 'principale',
  fuelType: FuelType.diesel,
  consumptionPer100Km: 5.8,
  energyCostPerUnit: 1.82,
  manualCostPerKm: 0.45,
);

enum LiveTripStatus { idle, permissionDenied, tracking, completed, error }

class LiveTripStop {
  const LiveTripStop({
    required this.startedAt,
    required this.endedAt,
    required this.latitude,
    required this.longitude,
  });

  final DateTime startedAt;
  final DateTime endedAt;
  final double latitude;
  final double longitude;

  int get durationMinutes => endedAt.difference(startedAt).inMinutes;
}

class LiveTripState {
  const LiveTripState({
    required this.status,
    required this.permissionLabel,
    required this.distanceKm,
    required this.elapsed,
    required this.positions,
    required this.stops,
    required this.costBreakdown,
    required this.tollDetected,
    required this.tollMessage,
    this.persistedTripId,
    this.activeStop,
    this.startedAt,
    this.endedAt,
    this.currentSpeedKmh = 0,
    this.lastError,
  });

  factory LiveTripState.initial(TripCostBreakdown costBreakdown) {
    return LiveTripState(
      status: LiveTripStatus.idle,
      permissionLabel: 'Da verificare',
      distanceKm: 0,
      elapsed: Duration.zero,
      positions: const [],
      stops: const [],
      costBreakdown: costBreakdown,
      tollDetected: false,
      tollMessage: 'Pedaggi verificati dopo il routing',
    );
  }

  final LiveTripStatus status;
  final String permissionLabel;
  final double distanceKm;
  final Duration elapsed;
  final List<Position> positions;
  final List<LiveTripStop> stops;
  final LiveTripStop? activeStop;
  final TripCostBreakdown costBreakdown;
  final bool tollDetected;
  final String tollMessage;
  final String? persistedTripId;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final double currentSpeedKmh;
  final String? lastError;

  bool get isTracking => status == LiveTripStatus.tracking;
  int get pointsCount => positions.length;
  int get visibleStopsCount => stops.length + (activeStop == null ? 0 : 1);

  LiveTripState copyWith({
    LiveTripStatus? status,
    String? permissionLabel,
    double? distanceKm,
    Duration? elapsed,
    List<Position>? positions,
    List<LiveTripStop>? stops,
    Object? activeStop = _unset,
    bool clearActiveStop = false,
    TripCostBreakdown? costBreakdown,
    bool? tollDetected,
    String? tollMessage,
    Object? persistedTripId = _unset,
    DateTime? startedAt,
    DateTime? endedAt,
    double? currentSpeedKmh,
    Object? lastError = _unset,
  }) {
    return LiveTripState(
      status: status ?? this.status,
      permissionLabel: permissionLabel ?? this.permissionLabel,
      distanceKm: distanceKm ?? this.distanceKm,
      elapsed: elapsed ?? this.elapsed,
      positions: positions ?? this.positions,
      stops: stops ?? this.stops,
      activeStop: clearActiveStop
          ? null
          : activeStop == _unset
              ? this.activeStop
              : activeStop as LiveTripStop?,
      costBreakdown: costBreakdown ?? this.costBreakdown,
      tollDetected: tollDetected ?? this.tollDetected,
      tollMessage: tollMessage ?? this.tollMessage,
      persistedTripId: persistedTripId == _unset
          ? this.persistedTripId
          : persistedTripId as String?,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      currentSpeedKmh: currentSpeedKmh ?? this.currentSpeedKmh,
      lastError: lastError == _unset ? this.lastError : lastError as String?,
    );
  }
}

class LiveTripController extends StateNotifier<LiveTripState> {
  LiveTripController({
    required TripCostEstimator estimator,
    required TripPersistenceService persistenceService,
    required Vehicle vehicle,
    RouteEnrichmentService? routeEnrichmentService,
  })  : _estimator = estimator,
        _persistenceService = persistenceService,
        _routeEnrichmentService =
            routeEnrichmentService ?? RouteEnrichmentService(),
        _vehicle = vehicle,
        super(
          LiveTripState.initial(
            estimator.estimate(
              vehicle: vehicle,
              distanceKm: 0,
              tollEstimatedAmount: 0,
            ),
          ),
        );

  final TripCostEstimator _estimator;
  final TripPersistenceService _persistenceService;
  final RouteEnrichmentService _routeEnrichmentService;
  final Vehicle _vehicle;

  StreamSubscription<Position>? _positionSubscription;
  Timer? _elapsedTimer;
  DateTime? _stationarySince;
  LiveTripStop? _openStop;

  Future<void> refreshPermissionStatus() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    final permission = await Geolocator.checkPermission();
    state = state.copyWith(
      permissionLabel: _permissionLabel(permission, serviceEnabled),
    );
  }

  Future<bool> requestTrackingPermissions() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      state = state.copyWith(
        status: LiveTripStatus.permissionDenied,
        permissionLabel: 'GPS disattivato',
        lastError: 'Attiva i servizi di localizzazione del telefono.',
      );
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      state = state.copyWith(
        status: LiveTripStatus.permissionDenied,
        permissionLabel: _permissionLabel(permission, serviceEnabled),
        lastError: 'Permesso posizione negato. Puoi usare il viaggio manuale.',
      );
      return false;
    }

    await permissions.Permission.activityRecognition.request();
    await permissions.Permission.bluetooth.request();

    state = state.copyWith(
      permissionLabel: _permissionLabel(permission, serviceEnabled),
      lastError: null,
    );
    return true;
  }

  Future<void> startTrip() async {
    final allowed = await requestTrackingPermissions();
    if (!allowed) return;

    await _positionSubscription?.cancel();
    _elapsedTimer?.cancel();
    _stationarySince = null;
    _openStop = null;

    final now = DateTime.now();
    final tripId = await _persistenceService.createTrip(
      vehicle: _vehicle,
      startedAt: now,
    );
    state = LiveTripState.initial(
      _estimator.estimate(
        vehicle: _vehicle,
        distanceKm: 0,
        tollEstimatedAmount: 0,
      ),
    ).copyWith(
      status: LiveTripStatus.tracking,
      permissionLabel: state.permissionLabel,
      startedAt: now,
      persistedTripId: tripId,
    );

    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final startedAt = state.startedAt;
      if (startedAt == null || !state.isTracking) return;
      state = state.copyWith(elapsed: DateTime.now().difference(startedAt));
    });

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: _activeTrackingSettings(),
    ).listen(
      _onPosition,
      onError: (Object error) {
        state = state.copyWith(
          status: LiveTripStatus.error,
          lastError: 'Tracking interrotto: $error',
        );
      },
    );
  }

  Future<void> stopTrip() async {
    await _positionSubscription?.cancel();
    _elapsedTimer?.cancel();
    _closeOpenStop(DateTime.now());

    final endedAt = DateTime.now();
    final route = await _routeEnrichmentService.enrich(
      positions: state.positions,
      gpsDistanceKm: state.distanceKm,
      averageSpeedKmh: _averageSpeedKmh(),
    );
    final tollDetected = route.tollDetected;
    final tripId = state.persistedTripId;
    if (tripId != null) {
      await _persistenceService.finishTrip(
        tripId: tripId,
        endedAt: endedAt,
        distanceKm: state.distanceKm,
        costBreakdown: state.costBreakdown,
        pointsCount: state.pointsCount,
        stopsCount: state.visibleStopsCount,
        tollDetected: tollDetected,
      );
    }

    state = state.copyWith(
      status: LiveTripStatus.completed,
      endedAt: endedAt,
      tollDetected: tollDetected,
      tollMessage:
          route.warning ?? _tollMessage(state.distanceKm, _averageSpeedKmh()),
    );
  }

  Future<void> discardTrip() async {
    await _positionSubscription?.cancel();
    _elapsedTimer?.cancel();
    final tripId = state.persistedTripId;
    if (tripId != null) {
      await _persistenceService.softDeleteTrip(tripId);
    }
    _stationarySince = null;
    _openStop = null;
    state = LiveTripState.initial(
      _estimator.estimate(
        vehicle: _vehicle,
        distanceKm: 0,
        tollEstimatedAmount: 0,
      ),
    ).copyWith(permissionLabel: state.permissionLabel);
  }

  Future<void> _onPosition(Position position) async {
    if (!state.isTracking) return;

    final previous = state.positions.isEmpty ? null : state.positions.last;
    final positions = [...state.positions, position];
    final addedMeters = previous == null
        ? 0
        : Geolocator.distanceBetween(
            previous.latitude,
            previous.longitude,
            position.latitude,
            position.longitude,
          );
    final distanceKm = state.distanceKm + addedMeters / 1000;
    final speedKmh = position.speed.isFinite && position.speed > 0
        ? position.speed * 3.6
        : 0.0;

    _updateStops(position, speedKmh);

    final costBreakdown = _estimator.estimate(
      vehicle: _vehicle,
      distanceKm: distanceKm,
      tollEstimatedAmount: 0,
    );
    final visibleStopsCount = state.stops.length + (_openStop == null ? 0 : 1);

    final tripId = state.persistedTripId;
    if (tripId != null) {
      await _persistenceService.appendPoint(
        tripId: tripId,
        userId: _vehicle.userId,
        position: position,
        speedKmh: speedKmh,
        distanceKm: distanceKm,
        costBreakdown: costBreakdown,
        pointsCount: positions.length,
        stopsCount: visibleStopsCount,
      );
    }

    state = state.copyWith(
      positions: positions,
      distanceKm: distanceKm,
      currentSpeedKmh: speedKmh,
      stops: state.stops,
      activeStop: _openStop,
      costBreakdown: costBreakdown,
      tollDetected: _possibleTollRoad(distanceKm, _averageSpeedKmh()),
      tollMessage: _tollMessage(distanceKm, _averageSpeedKmh()),
    );
  }

  void _updateStops(Position position, double speedKmh) {
    final now = DateTime.now();
    final isStationary = speedKmh < 2;

    if (isStationary) {
      _stationarySince ??= now;
      final stationaryFor = now.difference(_stationarySince!);
      if (stationaryFor.inMinutes >= 4 && _openStop == null) {
        _openStop = LiveTripStop(
          startedAt: _stationarySince!,
          endedAt: now,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } else if (_openStop != null) {
        _openStop = LiveTripStop(
          startedAt: _openStop!.startedAt,
          endedAt: now,
          latitude: _openStop!.latitude,
          longitude: _openStop!.longitude,
        );
      }
      return;
    }

    _closeOpenStop(now);
    _stationarySince = null;
  }

  void _closeOpenStop(DateTime endedAt) {
    final stop = _openStop;
    if (stop == null) return;
    state = state.copyWith(
      stops: [
        ...state.stops,
        LiveTripStop(
          startedAt: stop.startedAt,
          endedAt: endedAt,
          latitude: stop.latitude,
          longitude: stop.longitude,
        ),
      ],
      clearActiveStop: true,
    );
    _openStop = null;
  }

  double _averageSpeedKmh() {
    if (state.elapsed.inSeconds == 0) return 0;
    return state.distanceKm / (state.elapsed.inSeconds / 3600);
  }

  bool _possibleTollRoad(double distanceKm, double averageSpeedKmh) {
    return distanceKm >= 30 && averageSpeedKmh >= 65;
  }

  String _tollMessage(double distanceKm, double averageSpeedKmh) {
    if (_possibleTollRoad(distanceKm, averageSpeedKmh)) {
      return 'Possibile tratta autostradale: '
          'importo pedaggio da confermare con routing API.';
    }
    return 'Nessun pedaggio stimato dal fallback locale.';
  }

  String _permissionLabel(
    LocationPermission permission,
    bool serviceEnabled,
  ) {
    if (!serviceEnabled) return 'GPS disattivato';
    return switch (permission) {
      LocationPermission.always => 'Sempre consentita',
      LocationPermission.whileInUse => "Durante l'uso",
      LocationPermission.denied => 'Da richiedere',
      LocationPermission.deniedForever => 'Negata definitivamente',
      LocationPermission.unableToDetermine => 'Da verificare',
    };
  }

  LocationSettings _activeTrackingSettings() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 10,
        intervalDuration: const Duration(seconds: 5),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'TrackIVA sta tracciando il viaggio',
          notificationText: 'Km, durata e costi vengono salvati in locale.',
          notificationChannelName: 'Tracking viaggi TrackIVA',
          setOngoing: true,
          enableWakeLock: true,
        ),
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 10,
    );
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _elapsedTimer?.cancel();
    super.dispose();
  }
}
