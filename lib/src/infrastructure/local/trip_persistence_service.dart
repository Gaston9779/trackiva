import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:trackiva/src/domain/entities/vehicle.dart' as domain;
import 'package:trackiva/src/domain/services/trip_cost_estimator.dart';
import 'package:trackiva/src/infrastructure/local/app_database.dart';
import 'package:trackiva/src/infrastructure/local/database_provider.dart';
import 'package:uuid/uuid.dart';

final tripPersistenceServiceProvider = Provider<TripPersistenceService>((ref) {
  return TripPersistenceService(ref.watch(appDatabaseProvider));
});

final storedTripsCountProvider = StreamProvider<int>((ref) {
  return ref.watch(tripPersistenceServiceProvider).watchStoredTripsCount();
});

class TripPersistenceService {
  TripPersistenceService(this._database);

  final AppDatabase _database;
  final _uuid = const Uuid();

  Future<String> createTrip({
    required domain.Vehicle vehicle,
    required DateTime startedAt,
  }) async {
    await _upsertVehicle(vehicle);
    final tripId = _uuid.v4();
    await _database.into(_database.trips).insert(
          TripsCompanion.insert(
            id: tripId,
            userId: vehicle.userId,
            vehicleId: vehicle.id,
            startedAt: startedAt,
          ),
        );
    return tripId;
  }

  Future<void> appendPoint({
    required String tripId,
    required String userId,
    required Position position,
    required double speedKmh,
    required double distanceKm,
    required TripCostBreakdown costBreakdown,
    required int pointsCount,
    required int stopsCount,
  }) async {
    await _database.into(_database.tripPoints).insert(
          TripPointsCompanion.insert(
            id: _uuid.v4(),
            userId: userId,
            tripId: tripId,
            capturedAt: position.timestamp,
            lat: position.latitude,
            lng: position.longitude,
            accuracyM: Value(position.accuracy),
            speedKmh: Value(speedKmh),
            heading: Value(position.heading),
          ),
        );

    await (_database.update(_database.trips)
          ..where((trip) => trip.id.equals(tripId)))
        .write(
      TripsCompanion(
        distanceGpsKm: Value(distanceKm),
        fuelOrEnergyEstimatedCost:
            Value(costBreakdown.fuelOrEnergyEstimatedCost),
        reimbursementEstimatedAmount:
            Value(costBreakdown.reimbursementEstimatedAmount),
        pointsCount: Value(pointsCount),
        stopsCount: Value(stopsCount),
        updatedAt: Value(DateTime.now()),
        clientUpdatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> finishTrip({
    required String tripId,
    required DateTime endedAt,
    required double distanceKm,
    required TripCostBreakdown costBreakdown,
    required int pointsCount,
    required int stopsCount,
    required bool tollDetected,
  }) async {
    await (_database.update(_database.trips)
          ..where((trip) => trip.id.equals(tripId)))
        .write(
      TripsCompanion(
        endedAt: Value(endedAt),
        distanceGpsKm: Value(distanceKm),
        fuelOrEnergyEstimatedCost:
            Value(costBreakdown.fuelOrEnergyEstimatedCost),
        reimbursementEstimatedAmount:
            Value(costBreakdown.reimbursementEstimatedAmount),
        tollEstimatedAmount: Value(tollDetected ? 0 : null),
        pointsCount: Value(pointsCount),
        stopsCount: Value(stopsCount),
        updatedAt: Value(DateTime.now()),
        clientUpdatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> softDeleteTrip(String tripId) async {
    await (_database.update(_database.trips)
          ..where((trip) => trip.id.equals(tripId)))
        .write(
      TripsCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        clientUpdatedAt: Value(DateTime.now()),
      ),
    );
  }

  Stream<int> watchStoredTripsCount() {
    return (_database.select(_database.trips)
          ..where((trip) => trip.deletedAt.isNull()))
        .watch()
        .map((rows) => rows.length);
  }

  Future<void> _upsertVehicle(domain.Vehicle vehicle) async {
    await _database.into(_database.vehicles).insertOnConflictUpdate(
          VehiclesCompanion.insert(
            id: vehicle.id,
            userId: vehicle.userId,
            plate: vehicle.plate,
            make: vehicle.make,
            model: vehicle.model,
            fuelType: vehicle.fuelType.name,
            year: Value(vehicle.year),
            consumptionPer100Km: Value(vehicle.consumptionPer100Km),
            manualCostPerKm: Value(vehicle.manualCostPerKm),
            tollClass: Value(vehicle.tollClass),
            bluetoothDeviceId: Value(vehicle.bluetoothDeviceId),
          ),
        );
  }
}
