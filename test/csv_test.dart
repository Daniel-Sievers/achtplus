import 'package:achtplus/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

const header = 'ID;Datum;Kategorie;Betrag;Währung;Zahlungsart;Notiz\n';
List<CsvImportRow> rows(String body) => parseFinanceImport('$header$body');

void main() {
  test(
    'CSV: UTF-8 BOM, semicolon, quoted multiline, decimal comma and roundtrip',
    () {
      final finance = FinanceState();
      final imported = parseFinanceImport(
        '\uFEFF${header}A1;2026-12-01;Essen;-12,50;EUR;Bar;"Käse; ""Bio""\r\nMarkt"\r\n',
      );
      expect(imported.single.error, isNull);
      expect(imported.single.cents, -1250);
      expect(imported.single.memo, 'Käse; "Bio"\r\nMarkt');
      applyFinanceImport(finance, imported, CsvImportMode.add, {1});
      final roundtrip = parseFinanceImport(
        exportFinanceCsv(finance, finance.bookings),
      );
      expect(roundtrip.single.id, 'A1');
      expect(roundtrip.single.memo, imported.single.memo);
      expect(roundtrip.single.cents, -1250);
    },
  );
  test(
    'CSV: malformed input, date, foreign currency, repeated IDs and invalid amount',
    () {
      expect(
        () => parseFinanceImport('falsche Kopfzeile\n'),
        throwsFormatException,
      );
      expect(
        () => rows('A;2026-12-01;Essen;-1;EUR;Bar;"offen'),
        throwsFormatException,
      );
      final parsed = rows(
        'A;2026-02-30;Essen;-1;EUR;Bar;\nB;2026-12-01;Essen;-1;USD;Bar;\nC;2026-12-01;Essen;-1.123;EUR;Bar;\nD;2026-12-01;Essen;-1;EUR;Bar;\nD;2026-12-02;Essen;-1;EUR;Bar;\n',
      );
      expect(parsed.every((r) => r.error != null), isTrue);
      expect(rows('A;2028-02-29;Essen;+1.23;EUR;Digital;').single.cents, 123);
    },
  );
  test(
    'CSV: preview is non-mutating and selected new category is created once',
    () {
      final finance = FinanceState();
      final parsed = rows(
        'A;2026-12-01;Reisen;-5;EUR;Bar;\nB;2026-12-02;reisen;-7;EUR;Digital;\nC;2026-12-01;Essen;-8;EUR;Bar;',
      );
      final preview = reviewFinanceImport(finance, parsed, CsvImportMode.add);
      expect(preview.map((r) => r.conflict), [true, true, false]);
      expect(finance.bookings, isEmpty);
      expect(finance.categories.length, 4);
      final applied = applyFinanceImport(finance, parsed, CsvImportMode.add, {
        1,
        2,
      });
      expect(applied.added, 2);
      expect(applied.categories, 1);
      expect(finance.bookings[0].categoryId, finance.bookings[1].categoryId);
    },
  );
  test(
    'CSV: replace by ID only after selection; add duplicate gets fresh ID',
    () {
      final f = FinanceState();
      f.addBooking(DateTime(2026, 12, 1), -100, 'food', 'Bar', 'Alt');
      final id = f.bookings.single.id;
      final parsed = rows('$id;2026-12-02;Essen;-2;EUR;Digital;Neu');
      final preview = reviewFinanceImport(f, parsed, CsvImportMode.replace);
      expect(preview.single.conflict, isTrue);
      expect(preview.single.target!.cents, -100);
      applyFinanceImport(f, parsed, CsvImportMode.replace, {});
      expect(f.bookings.single.cents, -100);
      expect(
        applyFinanceImport(f, parsed, CsvImportMode.replace, {1}).replaced,
        1,
      );
      expect(f.bookings.single.id, id);
      expect(f.bookings.single.cents, -200);
      expect(applyFinanceImport(f, parsed, CsvImportMode.add, {1}).added, 1);
      expect(f.bookings.map((b) => b.id).toSet().length, 2);
    },
  );
  test(
    'CSV: ambiguous replacements and double-target selection cannot alter data',
    () {
      final f = FinanceState();
      final day = DateTime(2026, 12, 1);
      f.addBooking(day, -100, 'food', 'Bar', 'Alt');
      final id = f.bookings.single.id;
      final doubleTarget = rows(
        '$id;2026-12-01;Essen;-2;EUR;Bar;\n;2026-12-01;Essen;-3;EUR;Bar;',
      );
      expect(
        () =>
            applyFinanceImport(f, doubleTarget, CsvImportMode.replace, {1, 2}),
        throwsFormatException,
      );
      expect(f.bookings.single.cents, -100);
      f.addBooking(day, -400, 'food', 'Bar', 'Zweiter');
      final ambiguous = rows(';2026-12-01;Essen;-5;EUR;Bar;');
      expect(
        reviewFinanceImport(f, ambiguous, CsvImportMode.replace).single.blocked,
        isTrue,
      );
      expect(
        () => applyFinanceImport(f, ambiguous, CsvImportMode.replace, {1}),
        throwsFormatException,
      );
      expect(f.bookings.length, 2);
    },
  );
  test(
    'CSV: exported formula-like memo is escaped and restores original; generated IDs stay unique',
    () {
      final f = FinanceState();
      final parsed = rows('booking-1;2026-12-01;Essen;-3;EUR;Bar;=1+1');
      applyFinanceImport(f, parsed, CsvImportMode.add, {1});
      f.addBooking(DateTime(2026, 12, 2), -100, 'food', 'Digital', 'Text');
      expect(f.bookings.map((b) => b.id).toSet().length, 2);
      final exported = exportFinanceCsv(f, f.bookings);
      expect(exported, contains("'=1+1"));
      expect(parseFinanceImport(exported).first.memo, '=1+1');
    },
  );
  testWidgets(
    'CSV preview cancel is non-mutating; conflict requires selection',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final finance = FinanceState();
      final parsed = rows(
        'A;2026-12-01;Essen;-5;EUR;Bar;\nB;2026-12-02;Reisen;-7;EUR;Digital;',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showDialog<CsvApplyResult>(
                    context: context,
                    builder: (_) => CsvImportPreview(
                      finance: finance,
                      rows: parsed,
                      filename: 'test.csv',
                    ),
                  ),
                  child: const Text('Vorschau öffnen'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Vorschau öffnen'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Checkbox>(find.byKey(const ValueKey('csv-record-1')))
            .value,
        true,
      );
      expect(
        tester
            .widget<Checkbox>(find.byKey(const ValueKey('csv-record-2')))
            .value,
        false,
      );
      await tester.tap(find.byTooltip('Import abbrechen'));
      await tester.pumpAndSettle();
      expect(finance.bookings, isEmpty);
      await tester.tap(find.text('Vorschau öffnen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Auswahl prüfen und übernehmen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Import übernehmen'));
      await tester.pumpAndSettle();
      expect(finance.bookings.length, 1);
      expect(finance.categories.length, 4);
      expect(tester.takeException(), isNull);
    },
  );
}
