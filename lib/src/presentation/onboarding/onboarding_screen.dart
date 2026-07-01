import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trackiva/src/application/setup/setup_controller.dart';
import 'package:trackiva/src/application/tracking/live_trip_controller.dart';
import 'package:trackiva/src/domain/entities/app_setup.dart';
import 'package:trackiva/src/domain/entities/vehicle.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _profileFormKey = GlobalKey<FormState>();
  final _vehicleFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _vatController = TextEditingController();
  final _fiscalCodeController = TextEditingController();
  final _accountantController = TextEditingController();
  final _plateController = TextEditingController(text: 'AB123CD');
  final _makeController = TextEditingController(text: 'Toyota');
  final _modelController = TextEditingController(text: 'Corolla');
  final _consumptionController = TextEditingController(text: '5.8');
  final _fuelPriceController = TextEditingController(text: '1.82');
  final _costKmController = TextEditingController(text: '0.45');
  final _energyCostController = TextEditingController(text: '0.35');

  var _page = 0;
  var _role = ProfessionalRole.salesAgent;
  var _taxRegime = TaxRegime.flatRate;
  var _fuelType = FuelType.diesel;
  var _isSaving = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _vatController.dispose();
    _fiscalCodeController.dispose();
    _accountantController.dispose();
    _plateController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _consumptionController.dispose();
    _fuelPriceController.dispose();
    _costKmController.dispose();
    _energyCostController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TrackIVA')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (value) => setState(() => _page = value),
                children: [
                  _SplashStep(onNext: _next),
                  _RoleStep(
                    selectedRole: _role,
                    onChanged: (role) => setState(() => _role = role),
                    onNext: _next,
                  ),
                  _ProfileStep(
                    formKey: _profileFormKey,
                    nameController: _nameController,
                    emailController: _emailController,
                    vatController: _vatController,
                    fiscalCodeController: _fiscalCodeController,
                    accountantController: _accountantController,
                    taxRegime: _taxRegime,
                    onTaxRegimeChanged: (value) {
                      setState(() => _taxRegime = value);
                    },
                    onNext: _saveProfileAndNext,
                  ),
                  _VehicleStep(
                    formKey: _vehicleFormKey,
                    plateController: _plateController,
                    makeController: _makeController,
                    modelController: _modelController,
                    consumptionController: _consumptionController,
                    fuelPriceController: _fuelPriceController,
                    costKmController: _costKmController,
                    energyCostController: _energyCostController,
                    fuelType: _fuelType,
                    onFuelTypeChanged: (value) {
                      setState(() => _fuelType = value);
                    },
                    onNext: _saveVehicleAndNext,
                  ),
                  _PermissionStep(
                    isSaving: _isSaving,
                    onFinish: _requestPermissionsAndFinish,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
              child: _ProgressDots(current: _page, count: 5),
            ),
          ],
        ),
      ),
    );
  }

  void _next() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _saveProfileAndNext() async {
    if (!_profileFormKey.currentState!.validate()) return;
    final profile = UserProfileSetup(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      role: _role,
      taxRegime: _taxRegime,
      vatNumber: _vatController.text.trim(),
      fiscalCode: _fiscalCodeController.text.trim(),
      accountantEmail: _accountantController.text.trim(),
    );
    await ref.read(appSetupControllerProvider.notifier).saveProfile(profile);
    _next();
  }

  Future<void> _saveVehicleAndNext() async {
    if (!_vehicleFormKey.currentState!.validate()) return;
    final vehicle = Vehicle(
      id: 'primary-vehicle',
      userId: 'local-user',
      plate: _plateController.text.trim().toUpperCase(),
      make: _makeController.text.trim(),
      model: _modelController.text.trim(),
      fuelType: _fuelType,
      consumptionPer100Km: _parseDouble(_consumptionController.text),
      manualCostPerKm: _parseDouble(_costKmController.text),
      energyCostPerUnit: _fuelType == FuelType.electric
          ? _parseDouble(_energyCostController.text)
          : _parseDouble(_fuelPriceController.text),
    );
    await ref.read(appSetupControllerProvider.notifier).saveVehicle(vehicle);
    _next();
  }

  Future<void> _requestPermissionsAndFinish() async {
    setState(() => _isSaving = true);
    await ref
        .read(liveTripControllerProvider.notifier)
        .requestTrackingPermissions();
    await ref.read(appSetupControllerProvider.notifier).complete();
    if (mounted) setState(() => _isSaving = false);
  }

  double? _parseDouble(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }
}

class _SplashStep extends StatelessWidget {
  const _SplashStep({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _StepShell(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.route_rounded,
            color: Theme.of(context).colorScheme.primary,
            size: 76,
          ),
          const SizedBox(height: 28),
          Text('TrackIVA', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 16),
          Text(
            'Il compagno intelligente per i tuoi viaggi di lavoro.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 64),
          _PrimaryAction(label: 'Inizia', onPressed: onNext),
        ],
      ),
    );
  }
}

class _RoleStep extends StatelessWidget {
  const _RoleStep({
    required this.selectedRole,
    required this.onChanged,
    required this.onNext,
  });

  final ProfessionalRole selectedRole;
  final ValueChanged<ProfessionalRole> onChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _StepShell(
      step: '2',
      title: 'Seleziona il tuo ruolo',
      subtitle: 'Scegli il profilo che meglio descrive la tua attivita',
      child: Column(
        children: [
          for (final role in ProfessionalRole.values)
            _RoleTile(
              role: role,
              selected: role == selectedRole,
              onTap: () => onChanged(role),
            ),
          const Spacer(),
          _PrimaryAction(label: 'Continua', onPressed: onNext),
        ],
      ),
    );
  }
}

class _ProfileStep extends StatelessWidget {
  const _ProfileStep({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.vatController,
    required this.fiscalCodeController,
    required this.accountantController,
    required this.taxRegime,
    required this.onTaxRegimeChanged,
    required this.onNext,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController vatController;
  final TextEditingController fiscalCodeController;
  final TextEditingController accountantController;
  final TaxRegime taxRegime;
  final ValueChanged<TaxRegime> onTaxRegimeChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return _StepShell(
      step: '3',
      title: 'Profilo e attivita',
      subtitle: 'Inserisci i dati che finiranno nei report',
      child: Form(
        key: formKey,
        child: ListView(
          children: [
            _TextField(
              controller: nameController,
              label: 'Nome e cognome',
              validator: _required,
            ),
            _TextField(
              controller: emailController,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              validator: _email,
            ),
            DropdownButtonFormField<TaxRegime>(
              initialValue: taxRegime,
              decoration: const InputDecoration(labelText: 'Regime fiscale'),
              items: [
                for (final value in TaxRegime.values)
                  DropdownMenuItem(value: value, child: Text(value.label)),
              ],
              onChanged: (value) {
                if (value != null) onTaxRegimeChanged(value);
              },
            ),
            _TextField(controller: vatController, label: 'Partita IVA'),
            _TextField(
              controller: fiscalCodeController,
              label: 'Codice fiscale',
            ),
            _TextField(
              controller: accountantController,
              label: 'Email commercialista',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            _PrimaryAction(label: 'Continua', onPressed: onNext),
          ],
        ),
      ),
    );
  }
}

class _VehicleStep extends StatelessWidget {
  const _VehicleStep({
    required this.formKey,
    required this.plateController,
    required this.makeController,
    required this.modelController,
    required this.consumptionController,
    required this.fuelPriceController,
    required this.costKmController,
    required this.energyCostController,
    required this.fuelType,
    required this.onFuelTypeChanged,
    required this.onNext,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController plateController;
  final TextEditingController makeController;
  final TextEditingController modelController;
  final TextEditingController consumptionController;
  final TextEditingController fuelPriceController;
  final TextEditingController costKmController;
  final TextEditingController energyCostController;
  final FuelType fuelType;
  final ValueChanged<FuelType> onFuelTypeChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isElectric = fuelType == FuelType.electric;
    return _StepShell(
      step: '4',
      title: 'Impostazione veicolo',
      subtitle: 'Serve per calcolare carburante, energia, km e pedaggi',
      child: Form(
        key: formKey,
        child: ListView(
          children: [
            _TextField(
              controller: plateController,
              label: 'Targa',
              validator: _required,
            ),
            _TextField(
              controller: makeController,
              label: 'Marca',
              validator: _required,
            ),
            _TextField(
              controller: modelController,
              label: 'Modello',
              validator: _required,
            ),
            DropdownButtonFormField<FuelType>(
              initialValue: fuelType,
              decoration: const InputDecoration(labelText: 'Alimentazione'),
              items: [
                for (final value in FuelType.values)
                  DropdownMenuItem(value: value, child: Text(value.label)),
              ],
              onChanged: (value) {
                if (value != null) onFuelTypeChanged(value);
              },
            ),
            _TextField(
              controller: consumptionController,
              label: isElectric ? 'Consumo kWh/100 km' : 'Consumo l/100 km',
              keyboardType: TextInputType.number,
              validator: _positiveNumber,
            ),
            _TextField(
              controller:
                  isElectric ? energyCostController : fuelPriceController,
              label: isElectric ? 'Costo €/kWh' : 'Prezzo carburante €/l',
              keyboardType: TextInputType.number,
              validator: _positiveNumber,
            ),
            _TextField(
              controller: costKmController,
              label: 'Rimborso manuale €/km',
              keyboardType: TextInputType.number,
              validator: _positiveNumber,
            ),
            const SizedBox(height: 20),
            _PrimaryAction(label: 'Salva veicolo', onPressed: onNext),
          ],
        ),
      ),
    );
  }
}

class _PermissionStep extends StatelessWidget {
  const _PermissionStep({required this.isSaving, required this.onFinish});

  final bool isSaving;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return _StepShell(
      step: '5',
      title: 'Permessi di tracking',
      subtitle: 'TrackIVA usa segnali leggeri e GPS solo quando serve',
      child: Column(
        children: [
          const _PermissionTile(
            icon: Icons.my_location_rounded,
            title: 'Posizione',
            subtitle: 'Calcola km, durata e percorso',
          ),
          const _PermissionTile(
            icon: Icons.bluetooth_rounded,
            title: 'Bluetooth auto',
            subtitle: 'Avvio viaggio piu preciso in futuro',
          ),
          const _PermissionTile(
            icon: Icons.directions_run_rounded,
            title: 'Riconoscimento attivita',
            subtitle: 'Riduce falsi positivi e consumo batteria',
          ),
          const _PermissionTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy',
            subtitle: 'Viaggi privati e zone sensibili restano oscurabili',
          ),
          const Spacer(),
          _PrimaryAction(
            label: isSaving ? 'Attivazione...' : 'Attiva tracking',
            onPressed: isSaving ? null : onFinish,
          ),
        ],
      ),
    );
  }
}

class _StepShell extends StatelessWidget {
  const _StepShell({
    required this.child,
    this.step,
    this.title,
    this.subtitle,
  });

  final Widget child;
  final String? step;
  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (step != null)
                  CircleAvatar(
                    radius: 12,
                    child: Text(step!, style: const TextStyle(fontSize: 12)),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title!,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
            ],
            const SizedBox(height: 18),
          ],
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final ProfessionalRole role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Card(
      color: selected ? color.primaryContainer : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(_iconForRole(role), color: color.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      role.label,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(role.description),
                  ],
                ),
              ),
              if (selected) const Icon(Icons.check_circle_rounded),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForRole(ProfessionalRole role) {
    return switch (role) {
      ProfessionalRole.salesAgent => Icons.person_pin_circle_outlined,
      ProfessionalRole.vatProfessional => Icons.business_center_outlined,
      ProfessionalRole.accountant => Icons.calculate_outlined,
      ProfessionalRole.driver => Icons.drive_eta_outlined,
    };
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  Text(subtitle),
                ],
              ),
            ),
            const Icon(Icons.check_circle_outline_rounded),
          ],
        ),
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(onPressed: onPressed, child: Text(label)),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.current, required this.count});

  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < count; index++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: index == current ? 18 : 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              color: index == current ? color.primary : color.outlineVariant,
            ),
          ),
      ],
    );
  }
}

String? _required(String? value) {
  if (value == null || value.trim().isEmpty) return 'Campo richiesto';
  return null;
}

String? _email(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty) return 'Campo richiesto';
  if (!normalized.contains('@')) return 'Email non valida';
  return null;
}

String? _positiveNumber(String? value) {
  final number = double.tryParse((value ?? '').replaceAll(',', '.'));
  if (number == null || number <= 0) return 'Inserisci un numero valido';
  return null;
}
