part of '../main.dart';

class BudgetBar extends StatelessWidget {
  final int actual;
  final int? limit;
  const BudgetBar({super.key, required this.actual, required this.limit});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: SizedBox(
            height: 8,
            child: LayoutBuilder(builder: (context, constraints) {
              final cap = limit;
              if (cap == null || cap <= 0) return const ColoredBox(color: line);
              final total = actual > cap ? actual : cap;
              final inside = actual > cap ? cap : actual;
              final over = actual > cap ? actual - cap : 0;
              final width = constraints.maxWidth;
              return Stack(children: [
                const Positioned.fill(child: ColoredBox(color: line)),
                Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: width * inside / total,
                    child: const ColoredBox(color: green)),
                if (over > 0)
                  Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      width: width * over / total,
                      child: const ColoredBox(color: red)),
              ]);
            })),
      );
}

class CalculatorPad extends StatelessWidget {
  final BookingCalculator calculator;
  final VoidCallback onChanged;
  const CalculatorPad(
      {super.key, required this.calculator, required this.onChanged});
  @override
  Widget build(BuildContext context) => Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent && event is! KeyRepeatEvent)
          return KeyEventResult.ignored;
        final logical = event.logicalKey;
        final ch = event.character;
        final key = logical == LogicalKeyboardKey.backspace
            ? '⌫'
            : logical == LogicalKeyboardKey.enter ||
                    logical == LogicalKeyboardKey.numpadEnter
                ? '='
                : logical == LogicalKeyboardKey.delete
                    ? 'C'
                    : switch (ch) {
                        '.' => ',',
                        '*' => '×',
                        '/' => '÷',
                        '-' => '−',
                        _ => ch
                      };
        if (key == null || !RegExp(r'^[0-9,+=−×÷C⌫]$').hasMatch(key))
          return KeyEventResult.ignored;
        calculator.press(key);
        onChanged();
        return KeyEventResult.handled;
      },
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: surface, borderRadius: BorderRadius.circular(12)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(
                  calculator.left == null
                      ? 'EUR'
                      : '${centsInput(calculator.left!)} ${calculator.operation}',
                  style: const TextStyle(color: muted)),
              const SizedBox(height: 4),
              FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(calculator.entry.isEmpty ? '0' : calculator.entry,
                      style: const TextStyle(
                          fontSize: 30, fontWeight: FontWeight.bold))),
              if (calculator.error != null)
                Text(calculator.error!, style: const TextStyle(color: red)),
            ])),
        const SizedBox(height: 8),
        for (final keys in const [
          ['C', '⌫', '÷', '×'],
          ['7', '8', '9', '−'],
          ['4', '5', '6', '+'],
          ['1', '2', '3', '='],
          ['0', ',']
        ])
          Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(children: [
                for (final k in keys)
                  Expanded(
                      child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: OutlinedButton(
                              key: ValueKey('calc-$k'),
                              style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  padding: EdgeInsets.zero,
                                  foregroundColor:
                                      ['÷', '×', '−', '+', '='].contains(k)
                                          ? green
                                          : null),
                              onPressed: () {
                                calculator.press(k);
                                onChanged();
                              },
                              child: Text(k,
                                  style: const TextStyle(fontSize: 19)))))
              ])),
      ]));
}

class BudgetDraft {
  final int cents, months;
  final bool average;
  const BudgetDraft(this.cents, this.months, this.average);
}

class BudgetEditor extends StatefulWidget {
  final FinanceCategory category;
  const BudgetEditor({super.key, required this.category});
  @override
  State<BudgetEditor> createState() => _BudgetEditorState();
}

class _BudgetEditorState extends State<BudgetEditor> {
  final form = GlobalKey<FormState>();
  late bool average = widget.category.useAverage;
  late String amount = centsInput(widget.category.referenceCents);
  late String months = widget.category.averageMonths.toString();
  @override
  Widget build(BuildContext context) => AlertDialog(
          scrollable: true,
          title: Text('${widget.category.name} · Referenz'),
          content: Form(
              key: form,
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        value: false,
                        groupValue: average,
                        onChanged: (v) => setState(() => average = v!),
                        title: const Text('Manueller Monatswert')),
                    RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        value: true,
                        groupValue: average,
                        onChanged: (v) => setState(() => average = v!),
                        title: const Text('Historischer Durchschnitt')),
                    if (!average)
                      TextFormField(
                          initialValue: amount,
                          key: const ValueKey('budget-manual'),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                              labelText: 'Referenz in EUR / Monat',
                              hintText: '0 = keine Referenz'),
                          onChanged: (v) => amount = v,
                          validator: (v) => parseCents(v ?? '') == null
                              ? 'Gültigen Betrag eingeben'
                              : null),
                    if (average)
                      TextFormField(
                          initialValue: months,
                          key: const ValueKey('budget-months'),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Abgeschlossene Monate (1–120)'),
                          onChanged: (v) => months = v,
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            return n == null || n < 1 || n > 120
                                ? '1 bis 120 Monate eingeben'
                                : null;
                          }),
                    const SizedBox(height: 8),
                    Text(
                        average
                            ? 'Nur bekannte, vollständige Monate zählen. Fehlende Historie wird nicht als null angesetzt.'
                            : '0 deaktiviert die Referenz. Rollierende Zeiträume werden mit 30 Tagen pro Referenzmonat skaliert.',
                        style: const TextStyle(color: muted, fontSize: 12)),
                  ])),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  Navigator.pop(
                      context,
                      BudgetDraft(
                          average
                              ? widget.category.referenceCents
                              : parseCents(amount)!,
                          average
                              ? int.parse(months)
                              : widget.category.averageMonths,
                          average));
                },
                child: const Text('Übernehmen'))
          ]);
}

class PeriodDraft {
  final bool rolling;
  final int days;
  const PeriodDraft(this.rolling, this.days);
}

class PeriodEditor extends StatefulWidget {
  final bool rolling;
  final int days;
  const PeriodEditor({super.key, required this.rolling, required this.days});
  @override
  State<PeriodEditor> createState() => _PeriodEditorState();
}

class _PeriodEditorState extends State<PeriodEditor> {
  final form = GlobalKey<FormState>();
  late bool rolling = widget.rolling;
  late String days = widget.days.toString();
  @override
  Widget build(BuildContext context) => AlertDialog(
          scrollable: true,
          title: const Text('Ausgabenzeitraum'),
          content: Form(
              key: form,
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        value: false,
                        groupValue: rolling,
                        onChanged: (v) => setState(() => rolling = v!),
                        title: const Text('Kalendermonat')),
                    RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        value: true,
                        groupValue: rolling,
                        onChanged: (v) => setState(() => rolling = v!),
                        title: const Text('Rollierend bis heute')),
                    if (rolling)
                      TextFormField(
                          initialValue: days,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Anzahl Tage (1–3650)'),
                          onChanged: (v) => days = v,
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            return n == null || n < 1 || n > 3650
                                ? '1 bis 3650 Tage eingeben'
                                : null;
                          }),
                    const SizedBox(height: 8),
                    const Text(
                        'Der heutige Tag zählt mit. Ein Monatswechsel setzt nur im Kalendermodus den Zeitraum zurück.',
                        style: TextStyle(color: muted, fontSize: 12)),
                  ])),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  Navigator.pop(
                      context,
                      PeriodDraft(
                          rolling, rolling ? int.parse(days) : widget.days));
                },
                child: const Text('Übernehmen'))
          ]);
}
