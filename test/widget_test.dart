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
    await tester.ensureVisible(find.text('Heute buchen'));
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
    await tester.ensureVisible(find.text('Neuer Notizzettel'));
    await tester.tap(find.text('Neuer Notizzettel'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Testnotiz');
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    expect(find.text('Testnotiz'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  test('Demo-Historie enthält 24 volle Monate und keine Zukunftsbuchungen', () {
    final finance = FinanceState();
    final today = DateTime(2026, 12, 1);
    seedDemoBookings(finance, today);
    expect(finance.bookings.length, greaterThan(380));
    expect(finance.bookings.map((b) => b.id).toSet().length,
        finance.bookings.length);
    expect(finance.bookings.every((b) => !b.date.isAfter(today)), isTrue);
    expect(
        finance.bookings
            .map((b) => '${b.date.year}-${b.date.month}')
            .toSet()
            .length,
        25);
    expect(finance.bookings.every((b) => b.currency == 'EUR'), isTrue);
  });
  test('Umbenennung und Archivierung behalten Buchungs-ID und Kategorie-ID',
      () {
    final finance = FinanceState();
    finance.addBooking(DateTime(2026, 12, 1), -1200, 'food', 'Bar', 'Test');
    final booking = finance.bookings.single;
    final category = finance.categoryById('food');
    category.name = 'Lebensmittel';
    expect(finance.categoryById(booking.categoryId).name, 'Lebensmittel');
    expect(finance.setArchived(category, true), isTrue);
    expect(finance.activeCategories.any((c) => c.id == 'food'), isFalse);
    expect(finance.bookings.single, same(booking));
    expect(finance.setArchived(category, false), isTrue);
    expect(finance.nameAvailable(' lebensmittel '), isFalse);
    expect(finance.addCategory('Reisen', blue).id, startsWith('custom-'));
    for (final c in finance.activeCategories.toList().skip(1)) {
      expect(finance.setArchived(c, true), isTrue);
    }
    expect(finance.setArchived(finance.activeCategories.single, true), isFalse);
  });
  testWidgets('Moduleinstellungen ändern Titel auf der Startseite',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const AchtPlus());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bilanz'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bilanz-Einstellungen'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('module-title')), 'Meine Finanzen');
    await tester.ensureVisible(find.text('Darstellung übernehmen'));
    await tester.tap(find.text('Darstellung übernehmen'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Startseite'));
    await tester.pumpAndSettle();
    expect(find.text('Meine Finanzen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
