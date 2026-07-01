import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackiva/src/domain/entities/app_setup.dart';
import 'package:trackiva/src/domain/entities/vehicle.dart';
import 'package:trackiva/src/infrastructure/local/app_setup_store.dart';

final appSetupStoreProvider = FutureProvider<AppSetupStore>((ref) async {
  final preferences = await SharedPreferences.getInstance();
  return AppSetupStore(preferences);
});

final appSetupControllerProvider =
    StateNotifierProvider<AppSetupController, AppSetup>((ref) {
  return AppSetupController(ref)..load();
});

class AppSetupController extends StateNotifier<AppSetup> {
  AppSetupController(this._ref) : super(AppSetup.loading());

  final Ref _ref;

  Future<void> load() async {
    final store = await _ref.read(appSetupStoreProvider.future);
    state = store.read();
  }

  Future<void> saveProfile(UserProfileSetup profile) async {
    final store = await _ref.read(appSetupStoreProvider.future);
    await store.saveProfile(profile);
    state = store.read();
  }

  Future<void> saveVehicle(Vehicle vehicle) async {
    final store = await _ref.read(appSetupStoreProvider.future);
    await store.saveVehicle(vehicle);
    state = store.read();
  }

  Future<void> complete() async {
    final store = await _ref.read(appSetupStoreProvider.future);
    await store.setCompleted();
    state = store.read().copyWith(isCompleted: true);
  }

  Future<void> reset() async {
    final store = await _ref.read(appSetupStoreProvider.future);
    await store.reset();
    state = AppSetup.empty();
  }
}
