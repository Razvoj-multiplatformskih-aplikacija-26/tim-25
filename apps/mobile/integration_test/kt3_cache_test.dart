import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frizeraj_ui/frizeraj_ui.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mobile/main.dart' as app;

const _runAgainstServer = bool.fromEnvironment('KT3_CACHE_CHECK');
const _runOutboxCheck = bool.fromEnvironment('KT3_OUTBOX_CHECK');
const _runConflictCheck = bool.fromEnvironment('KT3_CONFLICT_CHECK');

Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  int seconds = 25,
}) async {
  final deadline = DateTime.now().add(Duration(seconds: seconds));
  while (finder.evaluate().isEmpty && DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  expect(finder, findsAtLeastNWidgets(1));
}

Future<void> _login(WidgetTester tester, String username) async {
  final submit = find.byWidgetPredicate(
    (widget) => widget is FilledButton && widget.onPressed != null,
  );
  await _waitFor(tester, submit);
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), username);
  await tester.enterText(fields.at(1), 'FrizerajDemo26');
  await tester.tap(submit);
}

Finder _entry(String id) => find.byWidgetPredicate(
  (widget) => widget is QueueEntryCard && widget.entry.id.value == id,
);

Future<void> _openMyQueue(WidgetTester tester) async {
  final myQueue = find.text('Moj red').hitTestable();
  await _waitFor(tester, myQueue);
  await tester.tap(myQueue);
  await _waitFor(tester, find.text('Tvoje posete'));
}

Future<void> _openCancellationEntry(WidgetTester tester) async {
  await _openMyQueue(tester);
  final entry = _entry('active-0');
  await _waitFor(tester, entry);
  await tester.ensureVisible(entry);
  await tester.tap(find.descendant(of: entry, matching: find.byType(ListTile)));
  await _waitFor(tester, find.text('ID: active-0'));
}

Future<void> _requestCancellation(WidgetTester tester) async {
  await tester.tap(find.text('Otkaži prijavu').hitTestable());
  final confirm = find.text('Potvrdi').hitTestable();
  await _waitFor(tester, confirm);
  await tester.tap(confirm);
  await _waitFor(tester, find.text('Otkazivanje čeka slanje'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('KT3 Android puni lokalni red', (tester) async {
    app.main();
    await _login(tester, 'boris');
    await _openMyQueue(tester);
    await _waitFor(tester, _entry('active-2'));
    expect(find.textContaining('Poslednje osvežavanje:'), findsOneWidget);
  }, skip: !_runAgainstServer);

  testWidgets('KT3 Android restart i odjava bez servera', (tester) async {
    app.main();
    await _openMyQueue(tester);
    final entry = _entry('active-2');
    await _waitFor(tester, entry);
    await _waitFor(tester, find.textContaining('Nema veze sa serverom.'));
    expect(find.textContaining('Poslednje osvežavanje:'), findsOneWidget);
    await tester.tap(
      find.descendant(of: entry, matching: find.byType(ListTile)),
    );
    await _waitFor(tester, find.text('ID: active-2').hitTestable());
    await tester.pumpAndSettle();
    expect(find.textContaining('Nema veze sa serverom.'), findsOneWidget);
    await _openCancellationEntry(tester);
    await _requestCancellation(tester);
    await tester.tap(find.text('Profil').hitTestable());
    final logout = find.text('Odjavi se').hitTestable();
    await _waitFor(tester, logout);
    await tester.tap(logout);
    await _waitFor(tester, find.text('Prijavi se').hitTestable());
    expect(
      find.textContaining('Odjavljen si bez veze sa serverom.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Ako imaš neposlata otkazivanja, ostaju sačuvana.'),
      findsOneWidget,
    );
  }, skip: !_runAgainstServer);

  testWidgets('KT3 Android drugi nalog vidi samo svoj red', (tester) async {
    app.main();
    await _login(tester, 'filip');
    await _openMyQueue(tester);
    await _waitFor(tester, _entry('other-0'));
    expect(_entry('active-2'), findsNothing);
  }, skip: !_runAgainstServer);

  testWidgets('KT3 Android čuva otkazivanje dok server ne radi', (
    tester,
  ) async {
    app.main();
    await _login(tester, 'boris');
    await _openCancellationEntry(tester);
    debugPrint('KT3_OUTBOX_SEEDED');
    await _waitFor(
      tester,
      find.textContaining('Nema veze sa serverom.'),
      seconds: 90,
    );
    await _requestCancellation(tester);
  }, skip: !_runOutboxCheck);

  testWidgets('KT3 Android obnavlja zahtev i šalje ga automatski', (
    tester,
  ) async {
    app.main();
    await _openCancellationEntry(tester);
    await _waitFor(tester, find.text('Otkazivanje čeka slanje'));
    debugPrint('KT3_OUTBOX_RESTORED');
    final detail = find.byWidgetPredicate(
      (widget) => widget is EntryInfo && widget.entry.id.value == 'active-0',
    );
    await _waitFor(
      tester,
      find.descendant(of: detail, matching: find.text('Otkazan')),
      seconds: 100,
    );
    await tester.pumpAndSettle();
    expect(find.text('Otkazivanje čeka slanje'), findsNothing);
  }, skip: !_runOutboxCheck);

  testWidgets('KT3 Android prikazuje poziv posle odbijenog otkazivanja', (
    tester,
  ) async {
    app.main();
    await _login(tester, 'boris');
    await _openCancellationEntry(tester);
    final detail = find.byWidgetPredicate(
      (widget) => widget is EntryInfo && widget.entry.id.value == 'active-0',
    );
    expect(tester.widget<EntryInfo>(detail).entry.status, QueueStatus.waiting);
    debugPrint('KT3_CONFLICT_READY');

    await _waitFor(
      tester,
      find.textContaining('Nema veze sa serverom.'),
      seconds: 90,
    );
    await _requestCancellation(tester);
    debugPrint('KT3_CONFLICT_QUEUED');

    final reason = find.text(
      'Otkazivanje je odbijeno. Frizer te je u međuvremenu pozvao.',
    );
    await _waitFor(tester, reason, seconds: 110);
    await _waitFor(
      tester,
      find.descendant(of: detail, matching: find.text('Pozvan')),
    );
    expect(find.text('Otkazivanje čeka slanje'), findsNothing);
    expect(find.text('Otkaži prijavu'), findsNothing);
    await _openMyQueue(tester);
    final entry = _entry('active-0');
    await _waitFor(tester, entry);
    await tester.pumpAndSettle();
    expect(
      tester.widget<QueueEntryCard>(entry).entry.status,
      QueueStatus.called,
    );
    expect(reason, findsOneWidget);
  }, skip: !_runConflictCheck);
}
