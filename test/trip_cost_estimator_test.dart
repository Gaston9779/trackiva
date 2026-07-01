import 'package:flutter_test/flutter_test.dart';
import 'package:trackiva/src/domain/entities/vehicle.dart';
import 'package:trackiva/src/domain/services/trip_cost_estimator.dart';

void main() {
  test('estimates diesel fuel and reimbursement costs', () {
    const vehicle = Vehicle(
      id: 'vehicle-1',
      userId: 'user-1',
      plate: 'AB123CD',
      make: 'Volkswagen',
      model: 'Golf',
      fuelType: FuelType.diesel,
      consumptionPer100Km: 5.5,
      energyCostPerUnit: 1.8,
      manualCostPerKm: 0.42,
    );

    final result = const TripCostEstimator().estimate(
      vehicle: vehicle,
      distanceKm: 100,
      tollEstimatedAmount: 12.5,
    );

    expect(result.fuelOrEnergyEstimatedCost, 9.9);
    expect(result.reimbursementEstimatedAmount, 42);
    expect(result.totalTripEstimatedCost, 22.4);
  });
}
