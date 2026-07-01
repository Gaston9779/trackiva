import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trackiva/src/application/setup/setup_controller.dart';
import 'package:trackiva/src/application/tracking/live_trip_controller.dart';
import 'package:trackiva/src/domain/entities/app_setup.dart';
import 'package:trackiva/src/infrastructure/local/trip_persistence_service.dart';
import 'package:trackiva/src/presentation/receipts/receipt_scan_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(liveTripControllerProvider.notifier)
          .refreshPermissionStatus(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(liveTripControllerProvider);
    final setup = ref.watch(appSetupControllerProvider);
    final storedTrips = ref.watch(storedTripsCountProvider);
    final controller = ref.read(liveTripControllerProvider.notifier);
    final color = Theme.of(context).colorScheme;
    final fuelCostLabel =
        '€ ${trip.costBreakdown.fuelOrEnergyEstimatedCost.toStringAsFixed(2)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('TrackIVA'),
        actions: [
          IconButton(
            tooltip: 'Reimposta onboarding',
            onPressed: () {
              ref.read(appSetupControllerProvider.notifier).reset();
            },
            icon: const Icon(Icons.manage_accounts_outlined),
          ),
          IconButton(
            tooltip: 'Stato sync',
            onPressed: () => _showInfo(
              context,
              title: 'Sync locale',
              body: 'Viaggi e punti GPS vengono salvati in SQLite/Drift. '
                  'La sync Supabase resta lo step successivo.',
            ),
            icon: const Icon(Icons.cloud_queue_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _TrackingHero(trip: trip),
            const SizedBox(height: 12),
            _StorageSummary(storedTrips: storedTrips),
            if (setup.profile != null || setup.vehicle != null) ...[
              const SizedBox(height: 12),
              _SetupSummary(setup: setup),
            ],
            if (trip.lastError != null) ...[
              const SizedBox(height: 12),
              _ErrorBanner(message: trip.lastError!),
            ],
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                _MetricTile(
                  label: 'Km viaggio',
                  value: '${trip.distanceKm.toStringAsFixed(2)} km',
                ),
                _MetricTile(
                  label: 'Carburante stimato',
                  value: fuelCostLabel,
                ),
                _MetricTile(
                  label: 'Punti GPS',
                  value: '${trip.pointsCount}',
                ),
                _MetricTile(
                  label: 'Stop rilevati',
                  value: '${trip.visibleStopsCount}',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _TripLivePanel(trip: trip),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ReceiptScanScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.receipt_long_rounded),
              label: const Text('Scansiona scontrino'),
            ),
            const SizedBox(height: 8),
            if (trip.isTracking)
              FilledButton.tonalIcon(
                onPressed: controller.stopTrip,
                icon: const Icon(Icons.stop_rounded),
                label: const Text('Termina viaggio'),
              )
            else
              FilledButton.tonalIcon(
                onPressed: controller.startTrip,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Avvia viaggio'),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: controller.requestTrackingPermissions,
              icon: Icon(Icons.my_location_rounded, color: color.secondary),
              label: const Text('Attiva permessi tracking'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _showInfo(
                context,
                title: 'Report mensile',
                body: 'Prossimo step: generazione PDF/XLSX dai viaggi salvati '
                    'in locale. Ora il viaggio completato mostra gia km '
                    'e costi stimati.',
              ),
              icon: Icon(Icons.picture_as_pdf_rounded, color: color.secondary),
              label: const Text('Report mensile'),
            ),
            if (trip.status == LiveTripStatus.completed) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: controller.discardTrip,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Scarta viaggio corrente'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showInfo(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );
  }
}

class _StorageSummary extends StatelessWidget {
  const _StorageSummary({required this.storedTrips});

  final AsyncValue<int> storedTrips;

  @override
  Widget build(BuildContext context) {
    final count = storedTrips.valueOrNull;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(
              Icons.storage_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                count == null
                    ? 'Archivio locale in preparazione'
                    : '$count viaggi salvati in locale',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetupSummary extends StatelessWidget {
  const _SetupSummary({required this.setup});

  final AppSetup setup;

  @override
  Widget build(BuildContext context) {
    final profile = setup.profile;
    final vehicle = setup.vehicle;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configurazione',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (profile != null)
              Text('${profile.role.label} · ${profile.taxRegime.label}'),
            if (vehicle != null)
              Text(
                '${vehicle.plate} · ${vehicle.make} ${vehicle.model} · '
                '${vehicle.fuelType.label}',
              ),
          ],
        ),
      ),
    );
  }
}

class _TrackingHero extends StatelessWidget {
  const _TrackingHero({required this.trip});

  final LiveTripState trip;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: trip.isTracking ? color.primary : color.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              trip.isTracking ? Icons.navigation_rounded : Icons.route_rounded,
              color: trip.isTracking ? color.onPrimary : color.primary,
              size: 32,
            ),
            const SizedBox(height: 20),
            Text(
              _statusLabel(trip.status),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: trip.isTracking ? color.onPrimary : color.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Permesso posizione: ${trip.permissionLabel}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: trip.isTracking
                        ? color.onPrimary
                        : color.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(LiveTripStatus status) {
    return switch (status) {
      LiveTripStatus.idle => 'Pronto',
      LiveTripStatus.permissionDenied => 'Permessi da sistemare',
      LiveTripStatus.tracking => 'Viaggio in corso',
      LiveTripStatus.completed => 'Viaggio completato',
      LiveTripStatus.error => 'Tracking interrotto',
    };
  }
}

class _TripLivePanel extends StatelessWidget {
  const _TripLivePanel({required this.trip});

  final LiveTripState trip;

  @override
  Widget build(BuildContext context) {
    final reimbursementAmount =
        trip.costBreakdown.reimbursementEstimatedAmount.toStringAsFixed(2);
    final reimbursementLabel = '€ $reimbursementAmount';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Viaggio', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _FactRow(label: 'Tempo', value: _formatDuration(trip.elapsed)),
            _FactRow(
              label: 'Velocita',
              value: '${trip.currentSpeedKmh.toStringAsFixed(0)} km/h',
            ),
            _FactRow(
              label: 'Rimborso stimato',
              value: reimbursementLabel,
            ),
            _FactRow(label: 'Pedaggi', value: trip.tollMessage),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(message, style: TextStyle(color: color.onErrorContainer)),
      ),
    );
  }
}
