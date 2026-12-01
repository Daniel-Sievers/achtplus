import 'package:achtplus/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Referenzdialog wechselt zwischen manuell und Durchschnitt', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final category = FinanceState().categories.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BudgetEditor(category: category)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('budget-manual')), findsOneWidget);
    await tester.tap(find.text('Historischer Durchschnitt'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('budget-months')), findsOneWidget);
    expect(find.byKey(const ValueKey('budget-manual')), findsNothing);
    await tester.tap(find.text('Manueller Monatswert'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('budget-manual')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Zeitraumdialog wechselt zwischen Monat und rollierend', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: PeriodEditor(rolling: false, days: 30)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNothing);
    await tester.tap(find.text('Rollierend bis heute'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsOneWidget);
    await tester.tap(find.text('Kalendermonat'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Deutsche Material-Lokalisierung bleibt verfügbar', (
    tester,
  ) async {
    await tester.pumpWidget(const AchtPlus());
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold));
    expect(Localizations.localeOf(context).languageCode, 'de');
    expect(
      MaterialLocalizations.of(context).cancelButtonLabel.toLowerCase(),
      'abbrechen',
    );
    expect(tester.takeException(), isNull);
  });
}
