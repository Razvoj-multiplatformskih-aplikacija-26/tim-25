import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mobile/main.dart' as app;
import 'package:mobile/widgets/discovery_salon_card.dart';

const _expectedNearest = String.fromEnvironment('KT3_NEAREST_SALON_ID');
const _expectedDenial = bool.fromEnvironment('KT3_LOCATION_DENIED');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('KT3 Kotlin lokacija i pretraga salona', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Najbliži').hitTestable());
    await tester.pumpAndSettle();
    final locating = find.text('Tražimo tvoju lokaciju…');
    final deadline = DateTime.now().add(const Duration(seconds: 14));
    while (locating.evaluate().isNotEmpty &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await tester.pump();
    }
    expect(locating, findsNothing);
    if (_expectedDenial) {
      expect(find.text('Dozvola za lokaciju je odbijena.'), findsOneWidget);
    } else {
      final cards = tester.widgetList<DiscoverySalonCard>(
        find.byType(DiscoverySalonCard),
      );
      expect(cards.first.salon.id.value, _expectedNearest);
    }

    await tester.enterText(find.byType(TextField), 'njegoseva');
    await tester.pumpAndSettle();
    expect(find.byType(DiscoverySalonCard), findsOneWidget);
    expect(find.text('Studio Vračar'), findsOneWidget);
  }, skip: _expectedNearest.isEmpty && !_expectedDenial);
}
