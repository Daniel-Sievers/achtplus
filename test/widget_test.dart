import 'package:achtplus/main.dart';
import 'package:material_ui/material_ui.dart';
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
  testWidgets('Startseite bleibt auf Desktopbreite smartphonebreit', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const AchtPlus());
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Scaffold)).width, maxAppWidth);
    expect(find.text('Bilanz'), findsOneWidget);
    await tester.tap(find.text('Bilanz'));
    await tester.pumpAndSettle();
    expect(find.text('Buchen'), findsOneWidget);
    await tester.ensureVisible(find.text('Buchen'));
    await tester.tap(find.text('Buchen'));
    await tester.pumpAndSettle();
    expect(find.text('Buchung hinzufügen'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Android-typische schmale Ansicht und Notizdialog', (
    tester,
  ) async {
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
    expect(
      finance.bookings.map((b) => b.id).toSet().length,
      finance.bookings.length,
    );
    expect(finance.bookings.every((b) => !b.date.isAfter(today)), isTrue);
    expect(
      finance.bookings
          .map((b) => '${b.date.year}-${b.date.month}')
          .toSet()
          .length,
      25,
    );
    expect(finance.bookings.every((b) => b.currency == 'EUR'), isTrue);
  });
  test(
    'Umbenennung und Archivierung behalten Buchungs-ID und Kategorie-ID',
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
      expect(
        finance.setArchived(finance.activeCategories.single, true),
        isFalse,
      );
    },
  );
  testWidgets('Moduleinstellungen ändern Titel auf der Startseite', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const AchtPlus());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bilanz'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bilanz-Einstellungen'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('module-title')),
      'Meine Finanzen',
    );
    await tester.ensureVisible(find.text('Darstellung übernehmen'));
    await tester.tap(find.text('Darstellung übernehmen'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Startseite'));
    await tester.pumpAndSettle();
    expect(find.text('Meine Finanzen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'Rollierender Zeitraum zählt heute mit, Monatsgrenzen bleiben exakt',
    () {
      final now = DateTime(2026, 12, 1);
      final rolling = balancePeriod(now, now, rolling: true, days: 30);
      expect(rolling.start, DateTime(2026, 11, 2));
      expect(rolling.contains(DateTime(2026, 11, 1)), isFalse);
      expect(rolling.contains(now), isTrue);
      final feb = balancePeriod(
        DateTime(2024, 2),
        now,
        rolling: false,
        days: 30,
      );
      expect(feb.end, DateTime(2024, 2, 29));
    },
  );
  test('Grenzwerte: Ausgaben, bekannte Monate und 30-Tage-Skalierung', () {
    final f = FinanceState();
    final now = DateTime(2026, 12, 1);
    final c = f.categoryById('food');
    f.coverageStart = DateTime(2026, 10);
    f.addBooking(DateTime(2026, 10, 5), -10000, c.id, 'Bar', 'Test');
    f.addBooking(DateTime(2026, 10, 5), 5000, c.id, 'Bar', 'Einnahme');
    f.addBooking(now, -90000, c.id, 'Bar', 'Laufender Monat');
    final p = balancePeriod(now, now, rolling: false, days: 30);
    expect(expenseTotal(f.bookings, c.id, p), 90000);
    expect(
      categoryReference(f, c, p, now, rolling: true, days: 60).cents,
      60000,
    );
    c.useAverage = true;
    final ref = categoryReference(f, c, p, now, rolling: false, days: 30);
    expect(ref.coveredMonths, 2);
    expect(ref.cents, 5000);
    f.coverageStart = null;
    expect(
      categoryReference(f, c, p, now, rolling: false, days: 30).cents,
      isNull,
    );
  });
  test('Taschenrechner rechnet exakt und verhindert ungültige Beträge', () {
    final c = BookingCalculator();
    for (final k in ['0', ',', '1', '+', '0', ',', '2', '=']) {
      c.press(k);
    }
    expect(c.review(), 30);
    for (final k in ['C', '1', '÷', '3', '=']) {
      c.press(k);
    }
    expect(c.review(), 33);
    for (final k in ['C', '1', '÷', '0', '=']) {
      c.press(k);
    }
    expect(c.review(), isNull);
    expect(c.error, contains('null'));
    for (final k in ['C', '1', '−', '2', '=']) {
      c.press(k);
    }
    expect(c.review(), isNull);
    for (final k in ['C', '2', '×', '3']) {
      c.press(k);
    }
    expect(c.review(), 600);
  });
  testWidgets('Buchungsprüfung übernimmt Betrag und behält Entwurf', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const AchtPlus());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bilanz'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Buchen'));
    await tester.tap(find.text('Buchen'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('open-calculator')));
    await tester.tap(find.byKey(const ValueKey('open-calculator')));
    await tester.pumpAndSettle();
    expect(find.text('Taschenrechner'), findsOneWidget);
    expect(find.byTooltip('Startseite'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('calc-7')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('calc-+')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('calc-3')));
    await tester.pump();
    await tester.ensureVisible(find.text('Buchung prüfen'));
    await tester.tap(find.text('Buchung prüfen'));
    await tester.pumpAndSettle();
    expect(find.text('10,00 €'), findsOneWidget);
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Buchung hinzufügen'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Buchung hinzufügen'));
    await tester.pumpAndSettle();
    expect(find.text('Tagesübersicht'), findsOneWidget);
    expect(find.text('−10,00 €'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Monatsdetails führen bei Buchungen zur Übersicht, sonst zur Eingabe',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const AchtPlus());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bilanz'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Monatsdetails'));
      await tester.tap(find.text('Monatsdetails'));
      await tester.pumpAndSettle();
      final now = DateTime.now();
      final first = dateLabel(DateTime(now.year, now.month, 1));
      await tester.ensureVisible(find.text(first));
      await tester.tap(find.text(first));
      await tester.pumpAndSettle();
      expect(find.text('Tagesübersicht'), findsOneWidget);
      await tester.tap(find.byTooltip('Zurück'));
      await tester.pumpAndSettle();
      // Day 28 or 29 is not used by the demo generator (except today).
      final empty = dateLabel(
        DateTime(now.year, now.month, now.day == 28 ? 26 : 28),
      );
      await tester.ensureVisible(find.text(empty));
      await tester.tap(find.text(empty));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('open-calculator')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
