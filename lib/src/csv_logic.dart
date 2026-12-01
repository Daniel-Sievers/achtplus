part of '../main.dart';

const csvHeader = [
  'ID',
  'Datum',
  'Kategorie',
  'Betrag',
  'Währung',
  'Zahlungsart',
  'Notiz',
];
const csvMaxBytes = 2 * 1024 * 1024;
const csvMaxRows = 5000;

// Strict semicolon CSV, with quoted fields, doubled quotes, LF/CRLF and BOM.
List<List<String>> readFinanceCsv(String input) {
  if (input.startsWith('\uFEFF')) input = input.substring(1);
  final rows = <List<String>>[];
  var row = <String>[];
  var field = StringBuffer();
  var quoted = false, closed = false, started = false;
  void finishField() {
    row.add(field.toString());
    field = StringBuffer();
    closed = false;
    started = false;
  }

  void finishRow() {
    finishField();
    if (row.any((v) => v.trim().isNotEmpty)) rows.add(row);
    row = <String>[];
    if (rows.length > csvMaxRows + 1)
      throw const FormatException('Maximal 5.000 Datensätze pro Import.');
  }

  for (var i = 0; i < input.length; i++) {
    final c = input[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < input.length && input[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          quoted = false;
          closed = true;
        }
      } else {
        field.write(c);
      }
      continue;
    }
    if (c == ';') {
      finishField();
      continue;
    }
    if (c == '\r' || c == '\n') {
      if (c == '\r' && i + 1 < input.length && input[i + 1] == '\n') i++;
      finishRow();
      continue;
    }
    if (closed)
      throw const FormatException(
        'Unerwartetes Zeichen nach einem Anführungszeichen.',
      );
    if (c == '"') {
      if (started)
        throw const FormatException(
          'Anführungszeichen in einem ungeschützten Feld.',
        );
      quoted = true;
      started = true;
    } else {
      field.write(c);
      started = true;
    }
  }
  if (quoted)
    throw const FormatException('Nicht geschlossenes Anführungszeichen.');
  if (started || closed || row.isNotEmpty) finishRow();
  if (rows.isEmpty) throw const FormatException('Die CSV-Datei ist leer.');
  final h = rows.removeAt(0);
  if (h.length != csvHeader.length ||
      !List.generate(
        h.length,
        (i) => h[i].trim() == csvHeader[i],
      ).every((v) => v)) {
    throw const FormatException(
      'Kopfzeile stimmt nicht mit der Vorlage überein. UTF-8 und Semikolon verwenden.',
    );
  }
  return rows;
}

String csvDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime? parseCsvDate(String raw) {
  final s = raw.trim();
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return null;
  final p = s.split('-').map(int.parse).toList();
  if (p[0] < 2000 || p[0] > 2100) return null;
  final d = DateTime(p[0], p[1], p[2]);
  return csvDate(d) == s ? d : null;
}

// Protect spreadsheet users from formulas in arbitrary text cells. Apostrophes
// are escaped as well, so an export followed by import restores original text.
bool _formulaLike(String s) => RegExp(r'^\s*[=+\-@]|^[\t\r\n]').hasMatch(s);
String _csvProtect(String s) =>
    s.startsWith("'") || _formulaLike(s) ? "'$s" : s;
String _csvUnprotect(String s) {
  if (s.startsWith("'")) {
    final rest = s.substring(1);
    if (rest.startsWith("'") || _formulaLike(rest)) return rest;
  }
  return s;
}

String _csvCell(String s) => '"${s.replaceAll('"', '""')}"';
String _csvLine(List<String> cells) => cells.map(_csvCell).join(';');
String _csvAmount(int cents) => centsInput(cents).replaceAll(',', '.');
String exportFinanceCsv(FinanceState finance, Iterable<Booking> source) {
  final sorted = source.toList()
    ..sort((a, b) {
      final c = a.date.compareTo(b.date);
      return c != 0 ? c : a.id.compareTo(b.id);
    });
  return '\uFEFF${[
    csvHeader.join(';'),
    ...sorted.map((b) => _csvLine([b.id, csvDate(b.date), _csvProtect(finance.categoryById(b.categoryId).name), _csvAmount(b.cents), b.currency, b.channel, _csvProtect(b.memo)])),
  ].join('\r\n')}\r\n';
}

String financeCsvTemplate() => '\uFEFF${csvHeader.join(';')}\r\n';
String financeCsvExample(DateTime date) =>
    '${financeCsvTemplate()}${_csvLine(['', csvDate(date), 'Essen', '-12.50', 'EUR', 'Bar', 'CSV-Test: Einkauf'])}\r\n${_csvLine(['', csvDate(date), 'Reisen', '-42.00', 'EUR', 'Digital', 'CSV-Test: Neue Kategorie'])}\r\n';

class CsvImportRow {
  final int record;
  final String id, category, channel, memo;
  final DateTime? date;
  final int? cents;
  final String? error;
  const CsvImportRow(
    this.record, {
    this.id = '',
    this.category = '',
    this.channel = '',
    this.memo = '',
    this.date,
    this.cents,
    this.error,
  });
}

List<CsvImportRow> parseFinanceImport(String text) {
  final raw = readFinanceCsv(text);
  final counts = <String, int>{};
  for (final fields in raw) {
    if (fields.length == 7 && fields[0].trim().isNotEmpty) {
      final id = fields[0].trim();
      counts[id] = (counts[id] ?? 0) + 1;
    }
  }
  return List.generate(raw.length, (i) {
    final f = raw[i];
    if (f.length != 7)
      return CsvImportRow(
        i + 1,
        error: 'Erwartet: 7 Spalten, gefunden: ${f.length}.',
      );
    final id = f[0].trim(),
        date = parseCsvDate(f[1]),
        category = _csvUnprotect(f[2]).trim();
    final amount = f[3].trim();
    final cents = RegExp(r'^[+-]?\d{1,9}([,.]\d{1,2})?$').hasMatch(amount)
        ? signedCents(amount.startsWith('+') ? amount.substring(1) : amount)
        : null;
    final channel = f[5].trim();
    final memo = _csvUnprotect(f[6]);
    String? error;
    if (id.isNotEmpty &&
        !RegExp(r'^[A-Za-z0-9][A-Za-z0-9_.:-]{0,99}$').hasMatch(id)) {
      error = 'Ungültige ID.';
    } else if ((counts[id] ?? 0) > 1) {
      error = 'ID kommt mehrfach in der Datei vor.';
    } else if (date == null) {
      error = 'Ungültiges Datum (JJJJ-MM-TT, 2000–2100).';
    } else if (category.isEmpty ||
        category.length > 32 ||
        RegExp(r'[\r\n\x00]').hasMatch(category)) {
      error = 'Kategorie: 1–32 Zeichen, ohne Zeilenumbruch.';
    } else if (cents == null || cents == 0) {
      error = 'Ungültiger Betrag: ungleich null, maximal 2 Nachkommastellen.';
    } else if (f[4].trim() != 'EUR') {
      error = 'Nur EUR wird derzeit unterstützt.';
    } else if (channel != 'Bar' && channel != 'Digital') {
      error = 'Zahlungsart muss Bar oder Digital sein.';
    } else if (memo.length > 4000 || memo.contains('\u0000')) {
      error = 'Notiz zu lang oder ungültig (max. 4.000 Zeichen).';
    }
    return CsvImportRow(
      i + 1,
      id: id,
      date: date,
      category: category,
      cents: cents,
      channel: channel,
      memo: memo,
      error: error,
    );
  });
}

enum CsvImportMode { add, replace }

class CsvReviewRow {
  final CsvImportRow row;
  final Booking? target;
  final String status;
  final bool conflict, blocked;
  const CsvReviewRow(
    this.row,
    this.status, {
    this.target,
    this.conflict = false,
    this.blocked = false,
  });
}

String _categoryKey(String s) => s.trim().toLowerCase();
FinanceCategory? _findCsvCategory(FinanceState f, String name) {
  for (final c in f.categories) {
    if (_categoryKey(c.name) == _categoryKey(name)) return c;
  }
  return null;
}

String _fingerprint(CsvImportRow row) => jsonEncode([
  csvDate(row.date!),
  _categoryKey(row.category),
  row.cents,
  row.channel,
  row.memo,
]);
List<CsvReviewRow> reviewFinanceImport(
  FinanceState finance,
  List<CsvImportRow> rows,
  CsvImportMode mode,
) {
  final seen = <String>{};
  return rows.map((r) {
    if (r.error != null) return CsvReviewRow(r, r.error!, blocked: true);
    final category = _findCsvCategory(finance, r.category);
    final sameDay = finance.bookings
        .where((b) => b.categoryId == category?.id && b.date == r.date)
        .toList();
    final sameData = sameDay.any(
      (b) => b.cents == r.cents && b.channel == r.channel && b.memo == r.memo,
    );
    final byId = finance.bookings
        .where((b) => r.id.isNotEmpty && b.id == r.id)
        .toList();
    final repeated = !seen.add(_fingerprint(r));
    Booking? target;
    final reasons = <String>[];
    if (mode == CsvImportMode.replace) {
      if (byId.length == 1) {
        target = byId.single;
      } else if (r.id.isEmpty && sameDay.length == 1) {
        target = sameDay.single;
      } else if (r.id.isEmpty && sameDay.length > 1) {
        return CsvReviewRow(
          r,
          'Mehrere Buchungen am Tag in dieser Kategorie. Eindeutige ID erforderlich.',
          blocked: true,
        );
      }
      if (target != null) reasons.add('Ersetzen: ${target.id}');
      if (target == null && r.id.isNotEmpty && sameDay.isNotEmpty)
        reasons.add('ID unbekannt, aber Tag/Kategorie vorhanden');
    } else {
      if (byId.isNotEmpty)
        reasons.add('ID vorhanden – als neue Buchung kopieren');
      else if (sameData)
        reasons.add('Mögliches Duplikat');
      else if (sameDay.isNotEmpty)
        reasons.add('Tag und Kategorie bereits vorhanden');
    }
    if (category == null) reasons.add('Neue Kategorie anlegen');
    if (category?.archived == true)
      reasons.add('Archivierte Kategorie verwenden');
    if (repeated) reasons.add('Gleiche Daten mehrfach in Datei');
    return CsvReviewRow(
      r,
      reasons.isEmpty ? 'Neue Buchung' : reasons.join(' · '),
      target: target,
      conflict: reasons.isNotEmpty,
    );
  }).toList();
}

class CsvApplyResult {
  final int added, replaced, categories;
  const CsvApplyResult(this.added, this.replaced, this.categories);
}

// Preview is non-mutating. Apply stages a complete new list and only commits
// after checking every selected row and ensuring unique replacement targets.
CsvApplyResult applyFinanceImport(
  FinanceState finance,
  List<CsvImportRow> rows,
  CsvImportMode mode,
  Set<int> selectedRecords,
) {
  final reviews = reviewFinanceImport(finance, rows, mode);
  final selected = reviews
      .where((r) => selectedRecords.contains(r.row.record))
      .toList();
  if (selected.length != selectedRecords.length ||
      selected.any((r) => r.blocked)) {
    throw const FormatException('Ungültige Auswahl. Bitte Vorschau prüfen.');
  }
  final targets = <String>{};
  for (final r in selected) {
    if (r.target != null && !targets.add(r.target!.id))
      throw const FormatException(
        'Mehrere Zeilen würden dieselbe Buchung ersetzen. Bitte nur eine auswählen.',
      );
  }
  final staged = List<Booking>.of(finance.bookings);
  final cats = List<FinanceCategory>.of(finance.categories);
  var nextCategory = finance._nextCategory, nextBooking = finance._nextBooking;
  final occupied = staged.map((b) => b.id).toSet();
  // Reserve imported IDs even if a generated ID is needed earlier in the file.
  final reserved = selected
      .map((r) => r.row.id)
      .where((id) => id.isNotEmpty)
      .toSet();
  var added = 0, replaced = 0;
  for (final review in selected) {
    final r = review.row;
    FinanceCategory? category;
    for (final c in cats) {
      if (_categoryKey(c.name) == _categoryKey(r.category)) {
        category = c;
        break;
      }
    }
    if (category == null) {
      category = FinanceCategory(
        'custom-${nextCategory++}',
        r.category,
        muted,
        0,
      )..createdOn = dayOnly(DateTime.now());
      cats.add(category);
    }
    String id;
    if (review.target != null) {
      id = review.target!.id;
    } else if (r.id.isNotEmpty && !occupied.contains(r.id)) {
      id = r.id;
    } else {
      do {
        id = 'booking-${nextBooking++}';
      } while (occupied.contains(id) || reserved.contains(id));
    }
    final booking = Booking(
      id: id,
      date: r.date!,
      cents: r.cents!,
      categoryId: category.id,
      channel: r.channel,
      memo: r.memo,
    );
    if (review.target != null) {
      staged[staged.indexWhere((b) => b.id == id)] = booking;
      replaced++;
    } else {
      staged.add(booking);
      occupied.add(id);
      added++;
    }
  }
  final newCategories = cats.length - finance.categories.length;
  finance.categories
    ..clear()
    ..addAll(cats);
  finance.bookings
    ..clear()
    ..addAll(staged);
  finance._nextCategory = nextCategory;
  finance._nextBooking = nextBooking;
  return CsvApplyResult(added, replaced, newCategories);
}
