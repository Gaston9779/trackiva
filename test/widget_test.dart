import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trackiva/src/presentation/app/trackiva_app.dart';

void main() {
  testWidgets('renders onboarding when setup is missing', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const ProviderScope(child: TrackIvaApp()),
    );

    await tester.pump();

    expect(find.text('TrackIVA'), findsWidgets);
    expect(find.text('Inizia'), findsOneWidget);
    expect(
      find.text('Il compagno intelligente per i tuoi viaggi di lavoro.'),
      findsOneWidget,
    );
  });
}
