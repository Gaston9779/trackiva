import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackiva/src/domain/entities/app_setup.dart';
import 'package:trackiva/src/domain/entities/vehicle.dart';

class AppSetupStore {
  const AppSetupStore(this._preferences);

  final SharedPreferences _preferences;

  static const _completed = 'setup.completed';
  static const _fullName = 'setup.profile.fullName';
  static const _email = 'setup.profile.email';
  static const _role = 'setup.profile.role';
  static const _taxRegime = 'setup.profile.taxRegime';
  static const _vatNumber = 'setup.profile.vatNumber';
  static const _fiscalCode = 'setup.profile.fiscalCode';
  static const _accountantEmail = 'setup.profile.accountantEmail';
  static const _vehicleId = 'setup.vehicle.id';
  static const _vehiclePlate = 'setup.vehicle.plate';
  static const _vehicleMake = 'setup.vehicle.make';
  static const _vehicleModel = 'setup.vehicle.model';
  static const _vehicleFuelType = 'setup.vehicle.fuelType';
  static const _vehicleConsumption = 'setup.vehicle.consumption';
  static const _vehicleManualCost = 'setup.vehicle.manualCost';
  static const _vehicleEnergyCost = 'setup.vehicle.energyCost';
  static const _vehicleTollClass = 'setup.vehicle.tollClass';

  AppSetup read() {
    final roleName = _preferences.getString(_role);
    final taxRegimeName = _preferences.getString(_taxRegime);
    final fullName = _preferences.getString(_fullName);
    final email = _preferences.getString(_email);

    final profile = fullName == null || email == null || roleName == null
        ? null
        : UserProfileSetup(
            fullName: fullName,
            email: email,
            role: _enumByName(
              ProfessionalRole.values,
              roleName,
              ProfessionalRole.vatProfessional,
            ),
            taxRegime: _enumByName(
              TaxRegime.values,
              taxRegimeName,
              TaxRegime.unknown,
            ),
            vatNumber: _preferences.getString(_vatNumber),
            fiscalCode: _preferences.getString(_fiscalCode),
            accountantEmail: _preferences.getString(_accountantEmail),
          );

    final vehicle = _readVehicle();

    return AppSetup(
      isLoading: false,
      isCompleted: _preferences.getBool(_completed) ??
          profile != null && vehicle != null,
      profile: profile,
      vehicle: vehicle,
    );
  }

  Future<void> saveProfile(UserProfileSetup profile) async {
    await _preferences.setString(_fullName, profile.fullName);
    await _preferences.setString(_email, profile.email);
    await _preferences.setString(_role, profile.role.name);
    await _preferences.setString(_taxRegime, profile.taxRegime.name);
    await _setOptionalString(_vatNumber, profile.vatNumber);
    await _setOptionalString(_fiscalCode, profile.fiscalCode);
    await _setOptionalString(_accountantEmail, profile.accountantEmail);
  }

  Future<void> saveVehicle(Vehicle vehicle) async {
    await _preferences.setString(_vehicleId, vehicle.id);
    await _preferences.setString(_vehiclePlate, vehicle.plate);
    await _preferences.setString(_vehicleMake, vehicle.make);
    await _preferences.setString(_vehicleModel, vehicle.model);
    await _preferences.setString(_vehicleFuelType, vehicle.fuelType.name);
    await _preferences.setString(_vehicleTollClass, vehicle.tollClass);
    await _setOptionalDouble(_vehicleConsumption, vehicle.consumptionPer100Km);
    await _setOptionalDouble(_vehicleManualCost, vehicle.manualCostPerKm);
    await _setOptionalDouble(_vehicleEnergyCost, vehicle.energyCostPerUnit);
  }

  Future<void> setCompleted() {
    return _preferences.setBool(_completed, true);
  }

  Future<void> reset() async {
    final keys =
        _preferences.getKeys().where((key) => key.startsWith('setup.'));
    for (final key in keys) {
      await _preferences.remove(key);
    }
  }

  Vehicle? _readVehicle() {
    final plate = _preferences.getString(_vehiclePlate);
    final make = _preferences.getString(_vehicleMake);
    final model = _preferences.getString(_vehicleModel);
    if (plate == null || make == null || model == null) return null;

    return Vehicle(
      id: _preferences.getString(_vehicleId) ?? 'primary-vehicle',
      userId: 'local-user',
      plate: plate,
      make: make,
      model: model,
      fuelType: _enumByName(
        FuelType.values,
        _preferences.getString(_vehicleFuelType),
        FuelType.diesel,
      ),
      consumptionPer100Km: _preferences.getDouble(_vehicleConsumption),
      manualCostPerKm: _preferences.getDouble(_vehicleManualCost),
      energyCostPerUnit: _preferences.getDouble(_vehicleEnergyCost),
      tollClass: _preferences.getString(_vehicleTollClass) ?? 'A',
    );
  }

  T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
    if (name == null) return fallback;
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () => fallback,
    );
  }

  Future<void> _setOptionalString(String key, String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return _preferences.remove(key);
    }
    return _preferences.setString(key, normalized);
  }

  Future<void> _setOptionalDouble(String key, double? value) {
    if (value == null) return _preferences.remove(key);
    return _preferences.setDouble(key, value);
  }
}
