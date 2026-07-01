import 'package:drift/drift.dart';

part 'app_database.g.dart';

class Vehicles extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get plate => text()();
  TextColumn get make => text()();
  TextColumn get model => text()();
  IntColumn get year => integer().nullable()();
  TextColumn get fuelType => text()();
  RealColumn get consumptionPer100Km => real().nullable()();
  RealColumn get manualCostPerKm => real().nullable()();
  TextColumn get tollClass => text().withDefault(const Constant('A'))();
  TextColumn get bluetoothDeviceId => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get clientUpdatedAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Trips extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get vehicleId => text()();
  TextColumn get clientId => text().nullable()();
  TextColumn get mandateId => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  RealColumn get distanceGpsKm => real().withDefault(const Constant(0))();
  RealColumn get distanceRoutingKm => real().nullable()();
  TextColumn get polyline => text().nullable()();
  TextColumn get classification =>
      text().withDefault(const Constant('needs_review'))();
  TextColumn get originLabel => text().nullable()();
  TextColumn get destinationLabel => text().nullable()();
  TextColumn get notes => text().nullable()();
  RealColumn get tollEstimatedAmount => real().nullable()();
  RealColumn get fuelOrEnergyEstimatedCost => real().nullable()();
  RealColumn get reimbursementEstimatedAmount => real().nullable()();
  IntColumn get pointsCount => integer().withDefault(const Constant(0))();
  IntColumn get stopsCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get clientUpdatedAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class TripPoints extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get tripId => text()();
  DateTimeColumn get capturedAt => dateTime()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get accuracyM => real().nullable()();
  RealColumn get speedKmh => real().nullable()();
  RealColumn get heading => real().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get clientUpdatedAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get tripId => text().nullable()();
  TextColumn get receiptId => text().nullable()();
  TextColumn get category => text()();
  RealColumn get amount => real()();
  TextColumn get paymentMethod =>
      text().withDefault(const Constant('unknown'))();
  TextColumn get merchantName => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  RealColumn get confidence => real().withDefault(const Constant(1))();
  BoolColumn get reimbursable => boolean().withDefault(const Constant(true))();
  BoolColumn get documented => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get clientUpdatedAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Vehicles, Trips, TripPoints, Expenses])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;
}
