import 'package:trackiva/src/domain/entities/vehicle.dart';

class TripCostBreakdown {
  const TripCostBreakdown({
    required this.distanceKm,
    required this.fuelOrEnergyEstimatedCost,
    required this.reimbursementEstimatedAmount,
    required this.tollEstimatedAmount,
  });

  final double distanceKm;
  final double fuelOrEnergyEstimatedCost;
  final double reimbursementEstimatedAmount;
  final double tollEstimatedAmount;

  double get totalTripEstimatedCost =>
      fuelOrEnergyEstimatedCost + tollEstimatedAmount;
}

class TripCostEstimator {
  const TripCostEstimator();

  TripCostBreakdown estimate({
    required Vehicle vehicle,
    required double distanceKm,
    required double tollEstimatedAmount,
    double? mandateCostPerKm,
  }) {
    final manualRate = mandateCostPerKm ?? vehicle.manualCostPerKm;
    final reimbursement = manualRate == null ? 0 : distanceKm * manualRate;
    final consumption = vehicle.consumptionPer100Km;
    final unitCost = vehicle.energyCostPerUnit;
    final variableCost = consumption == null || unitCost == null
        ? 0
        : distanceKm * consumption / 100 * unitCost;

    return TripCostBreakdown(
      distanceKm: distanceKm,
      fuelOrEnergyEstimatedCost: _roundMoney(variableCost.toDouble()),
      reimbursementEstimatedAmount: _roundMoney(reimbursement.toDouble()),
      tollEstimatedAmount: _roundMoney(tollEstimatedAmount),
    );
  }

  double _roundMoney(double value) => (value * 100).roundToDouble() / 100;
}
