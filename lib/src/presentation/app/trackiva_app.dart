import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:trackiva/src/application/setup/setup_controller.dart';
import 'package:trackiva/src/presentation/home/home_screen.dart';
import 'package:trackiva/src/presentation/onboarding/onboarding_screen.dart';
import 'package:trackiva/src/presentation/theme/app_theme.dart';

class TrackIvaApp extends StatelessWidget {
  const TrackIvaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TrackIVA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const _AppGate(),
    );
  }
}

class _AppGate extends ConsumerWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(appSetupControllerProvider);
    if (setup.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!setup.isCompleted) return const OnboardingScreen();
    return const HomeScreen();
  }
}
