import 'package:achtplus/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Euro-Beträge werden als ganze Cent verarbeitet', () {
    expect(parseCents('12,50'), 1250);
    expect(parseCents('1.2'), 120);
    expect(parseCents('12,345'), isNull);
    expect(parseCents('-2'), isNull);
    expect(money(-123456), '−1.234,56 €');
  });
  test('Kalendertage wechseln auch über Jahresgrenzen', () {
    expect(shiftDay(DateTime(2026, 12, 31), 1), DateTime(2027, 1, 1));
  });
  testWidgets('Startseite bleibt auf Desktopbreite smartphonebreit',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const AchtPlus());
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Scaffold)).width, maxAppWidth);
    expect(find.text('Bilanz'), findsOneWidget);
    await tester.tap(find.text('Bilanz'));
    await tester.pumpAndSettle();
    expect(find.text('Heute buchen'), findsOneWidget);
    await tester.tap(find.text('Heute buchen'));
    await tester.pumpAndSettle();
    expect(find.text('Buchung hinzufügen'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Android-typische schmale Ansicht und Notizdialog',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const AchtPlus());
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Scaffold)).width, 360);
    await tester.ensureVisible(find.text('7T-Notizen'));
    await tester.tap(find.text('7T-Notizen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neuer Notizzettel'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Testnotiz');
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    expect(find.text('Testnotiz'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
