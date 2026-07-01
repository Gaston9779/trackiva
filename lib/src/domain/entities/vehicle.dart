enum FuelType { petrol, diesel, lpg, methane, hybrid, electric }

class Vehicle {
  const Vehicle({
    required this.id,
    required this.userId,
    required this.plate,
    required this.make,
    required this.model,
    required this.fuelType,
    this.year,
    this.consumptionPer100Km,
    this.manualCostPerKm,
    this.energyCostPerUnit,
    this.tollClass = 'A',
    this.bluetoothDeviceId,
  });

  final String id;
  final String userId;
  final String plate;
  final String make;
  final String model;
  final FuelType fuelType;
  final int? year;
  final double? consumptionPer100Km;
  final double? manualCostPerKm;
  final double? energyCostPerUnit;
  final String tollClass;
  final String? bluetoothDeviceId;
}
