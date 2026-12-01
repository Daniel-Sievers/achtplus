part of '../main.dart';

class CsvImportPreview extends StatefulWidget {
  final FinanceState finance;
  final List<CsvImportRow> rows;
  final String filename;
  const CsvImportPreview({
    super.key,
    required this.finance,
    required this.rows,
    required this.filename,
  });
  @override
  State<CsvImportPreview> createState() => _CsvImportPreviewState();
}

class _CsvImportPreviewState extends State<CsvImportPreview> {
  CsvImportMode mode = CsvImportMode.add;
  late List<CsvReviewRow> reviews;
  final selected = <int>{};
  bool conflictsOnly = false;
  String? error;
  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    reviews = reviewFinanceImport(widget.finance, widget.rows, mode);
    selected
      ..clear()
      ..addAll(
        reviews
            .where((r) => !r.conflict && !r.blocked)
            .map((r) => r.row.record),
      );
    error = null;
  }

  Future<void> confirm() async {
    final count = selected.length;
    final replaced = reviews
        .where((r) => selected.contains(r.row.record) && r.target != null)
        .length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import verbindlich übernehmen?'),
        content: Text(
          '$count ausgewählte Datensätze · $replaced Ersetzungen. Alle Änderungen gelten nur bis zum Neustart. Nicht ausgewählte Buchungen bleiben unverändert.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Zurück'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Import übernehmen'),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    try {
      final result = applyFinanceImport(
        widget.finance,
        widget.rows,
        mode,
        selected,
      );
      Navigator.pop(context, result);
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible =
        reviews.where((r) => !conflictsOnly || r.conflict || r.blocked).toList()
          ..sort((a, b) {
            final ad = a.row.date, bd = b.row.date;
            if (ad == null)
              return bd == null ? a.row.record.compareTo(b.row.record) : 1;
            if (bd == null) return -1;
            final c = ad.compareTo(bd);
            return c != 0 ? c : a.row.record.compareTo(b.row.record);
          });
    final conflictCount = reviews.where((r) => r.conflict).length;
    final invalid = reviews.where((r) => r.blocked).length;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384, maxHeight: 840),
        child: SizedBox(
          width: 384,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'CSV-Importvorschau',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Import abbrechen',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    Text(
                      widget.filename,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<CsvImportMode>(
                      segments: const [
                        ButtonSegment(
                          value: CsvImportMode.add,
                          label: Text('Hinzufügen'),
                        ),
                        ButtonSegment(
                          value: CsvImportMode.replace,
                          label: Text('Ersetzen'),
                        ),
                      ],
                      selected: {mode},
                      onSelectionChanged: (v) => setState(() {
                        mode = v.first;
                        reset();
                      }),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      mode == CsvImportMode.add
                          ? 'Vorhandene Buchungen bleiben bestehen. Bestätigte Duplikate werden als neue Buchung hinzugefügt.'
                          : 'Ersetzen nach ID oder eindeutigem Datum/Kategorie. Mehrdeutige Zeilen bleiben gesperrt.',
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${reviews.length} Datensätze · $conflictCount Konflikte · $invalid ungültig',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Wrap(
                      spacing: 4,
                      runSpacing: 0,
                      children: [
                        FilterChip(
                          label: const Text('Nur Konflikte'),
                          selected: conflictsOnly,
                          onSelected: (v) => setState(() => conflictsOnly = v),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            reset();
                          }),
                          child: const Text('Sichere wählen'),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            selected.clear();
                            error = null;
                          }),
                          child: const Text('Alle abwählen'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: visible.isEmpty
                    ? const Center(
                        child: Text('Keine Datensätze in dieser Ansicht.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        itemCount: visible.length,
                        itemBuilder: (ctx, i) {
                          final r = visible[i], data = r.row;
                          final firstDay =
                              i == 0 || data.date != visible[i - 1].row.date;
                          final day = data.date;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (firstDay)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 10,
                                    bottom: 4,
                                    left: 3,
                                  ),
                                  child: Text(
                                    day == null
                                        ? 'Ungültiges Datum / Format'
                                        : '${months[day.month - 1]} ${day.year} · ${dateLabel(day)}',
                                    style: const TextStyle(
                                      color: blue,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              Card(
                                margin: const EdgeInsets.only(bottom: 5),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Checkbox(
                                        key: ValueKey(
                                          'csv-record-${data.record}',
                                        ),
                                        value: selected.contains(data.record),
                                        onChanged: r.blocked
                                            ? null
                                            : (v) => setState(() {
                                                if (v == true) {
                                                  selected.add(data.record);
                                                } else {
                                                  selected.remove(data.record);
                                                }
                                                error = null;
                                              }),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    data.category.isEmpty
                                                        ? 'Datensatz ${data.record}'
                                                        : data.category,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                if (data.cents != null)
                                                  Text(
                                                    money(data.cents!),
                                                    style: TextStyle(
                                                      color: data.cents! < 0
                                                          ? red
                                                          : green,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            Text(
                                              'Nr. ${data.record}${data.id.isEmpty ? '' : ' · ${data.id}'} · ${data.channel}',
                                              style: const TextStyle(
                                                color: muted,
                                                fontSize: 11,
                                              ),
                                            ),
                                            if (data.memo.isNotEmpty)
                                              Text(
                                                data.memo,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            Text(
                                              r.status,
                                              style: TextStyle(
                                                color: r.blocked
                                                    ? red
                                                    : r.conflict
                                                    ? gold
                                                    : green,
                                                fontSize: 12,
                                              ),
                                            ),
                                            if (r.target != null)
                                              Text(
                                                'Bisher: ${dateLabel(r.target!.date)} · ${widget.finance.categoryById(r.target!.categoryId).name} · ${money(r.target!.cents)} · ${r.target!.channel}${r.target!.memo.isEmpty ? '' : ' · ${r.target!.memo}'}',
                                                style: const TextStyle(
                                                  color: muted,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            if (r.conflict)
                                              Text(
                                                selected.contains(data.record)
                                                    ? 'Bestätigt / OK'
                                                    : 'Nicht übernehmen',
                                                style: const TextStyle(
                                                  color: muted,
                                                  fontSize: 11,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (error != null)
                      Text(
                        error!,
                        style: const TextStyle(color: red, fontSize: 12),
                      ),
                    Text(
                      '${selected.length} von ${reviews.length} ausgewählt · kein Import bisher',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    FilledButton(
                      onPressed: selected.isEmpty ? null : confirm,
                      child: const Text('Auswahl prüfen und übernehmen'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
