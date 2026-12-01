part of '../main.dart';

class PlanDashboard extends StatefulWidget {
  final FinanceState finance;
  final Future<void> Function(FinanceCategory) onBudget;
  const PlanDashboard({
    super.key,
    required this.finance,
    required this.onBudget,
  });
  @override
  State<PlanDashboard> createState() => _PlanDashboardState();
}

class _PlanDashboardState extends State<PlanDashboard> {
  FinanceState get f => widget.finance;
  int get factor => f.annualPlan ? 12 : 1;
  Widget space([double h = 12]) => SizedBox(height: h);
  Widget note(String s) =>
      Text(s, style: const TextStyle(color: muted, fontSize: 12));
  Widget head(String s) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(
      s,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    ),
  );
  Widget card(Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    ),
  );
  Color resultColor(int n) => n < 0 ? red : green;
  Widget pair(String label, int actual, int target) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        space(3),
        Row(
          children: [
            Expanded(
              child: Text(
                money(actual),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Text(
                money(target),
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 12, color: blue),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  Widget comparison(
    String name,
    int actual,
    int target,
    Color color,
    int scale,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          pair(name, actual, target),
          space(2),
          LinearProgressIndicator(
            value: scale == 0 ? 0 : actual / scale,
            color: color,
            backgroundColor: line,
            minHeight: 7,
          ),
          space(4),
          LinearProgressIndicator(
            value: scale == 0 ? 0 : target / scale,
            color: blue,
            backgroundColor: line,
            minHeight: 4,
          ),
        ],
      ),
    );
  }

  Future<void> edit(String group, int? index) async {
    final rows = f.plan[group]!;
    final existing = index == null ? null : rows[index];
    final stock = group == 'Vermögensaufteilung' || group == 'Schulden';
    final fixedSlot =
        group == 'Vermögensaufteilung' && index != null && index < 2;
    final mapping = planMappedSections.any(
      (s) => planSections[s]!.contains(group),
    );
    final draft = await showDialog<PlanItem>(
      context: context,
      builder: (_) => _PlanItemEditor(
        existing: existing,
        stock: stock,
        fixedName: fixedSlot,
        categories: mapping ? f.categories : const <FinanceCategory>[],
      ),
    );
    if (!mounted || draft == null) return;
    setState(() {
      if (index == null) {
        rows.add(draft);
      } else {
        rows[index] = draft;
      }
    });
  }

  Future<void> remove(String group, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Planposition löschen?'),
        content: Text(
          '${f.plan[group]![index].name} entfernen? Historische Buchungen bleiben unverändert.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true)
      setState(() => f.plan[group]!.removeAt(index));
  }

  Widget groupBody(String group, bool stock) {
    final rows = f.plan[group]!;
    final multiplier = stock ? 1 : factor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        pair(
          group == 'Vermögensaufteilung' && f.linkPortfolioToPlan
              ? 'Manuelle Bestandswerte'
              : group,
          planGroupTotal(f.plan, group, target: false) * multiplier,
          planGroupTotal(f.plan, group, target: true) * multiplier,
        ),
        if (group == 'Vermögensaufteilung' && f.linkPortfolioToPlan)
          note(
            'Manuelle Investitionswerte unten bleiben gespeichert; Vermögensübersicht nutzt stattdessen K-Bilanz für IST.',
          ),
        for (var i = 0; i < rows.length; i++) ...[
          const Divider(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => edit(group, i),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      pair(
                        rows[i].name,
                        rows[i].actual * multiplier,
                        rows[i].target * multiplier,
                      ),
                      if (rows[i].categoryId != null)
                        note(
                          'Bilanz: ${f.categoryById(rows[i].categoryId!).name}',
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Position bearbeiten: ${rows[i].name}',
                onPressed: () => edit(group, i),
                icon: const Icon(Icons.edit_outlined, size: 18),
              ),
              if (group != 'Vermögensaufteilung' || i >= 2)
                IconButton(
                  tooltip: 'Position löschen: ${rows[i].name}',
                  onPressed: () => remove(group, i),
                  icon: const Icon(Icons.delete_outline, size: 18),
                ),
            ],
          ),
        ],
        TextButton.icon(
          onPressed: () => edit(group, null),
          icon: const Icon(Icons.add),
          label: const Text('Position hinzufügen'),
        ),
      ],
    );
  }

  Widget section(String name, IconData icon, Color color) {
    final stock = name == 'Schulden' || name == 'Vermögen';
    final multiplier = stock ? 1 : factor;
    final actual = planSectionTotal(f.plan, name, target: false) * multiplier;
    final target = planSectionTotal(f.plan, name, target: true) * multiplier;
    final linked = name == 'Vermögen' && f.linkPortfolioToPlan;
    final wealth = linked ? planWealth(f, target: false) : null;
    return card(
      ExpansionTile(
        key: PageStorageKey('plan-$name'),
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        leading: Icon(icon, color: color),
        title: Text(name),
        subtitle: Text(
          wealth != null
              ? '${wealth.unpriced > 0 ? 'Teilwert: ' : ''}${assetMoney(wealth.gross)} · K-Bilanz verknüpft'
              : '${money(actual)} / ${money(target)}',
          style: const TextStyle(fontSize: 12),
        ),
        children: [
          note(
            stock
                ? 'Bestandswerte · nicht hochgerechnet'
                : '${f.annualPlan ? 'Jahresprojektion (×12)' : 'Monatliche Werte'} · IST / SOLL',
          ),
          for (final group in planSections[name]!) groupBody(group, stock),
        ],
      ),
    );
  }

  Widget distribution(String label, BigInt value, BigInt total, Color color) {
    final ratio = total == BigInt.zero
        ? 0.0
        : ((value * BigInt.from(10000)) ~/ total).toInt() / 10000;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          Text(
            '${assetMoney(value)} · ${(ratio * 100).toStringAsFixed(1)} %',
            style: const TextStyle(color: muted, fontSize: 12),
          ),
          space(4),
          LinearProgressIndicator(
            value: ratio,
            color: color,
            backgroundColor: line,
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  Widget wealthCard() {
    final w = planWealth(f, target: false), t = planWealth(f, target: true);
    return card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          note(
            'Bestände · heute / manuelle Stichtagswerte · keine Jahreshochrechnung',
          ),
          space(6),
          Text(
            w.unpriced > 0 ? 'Bekannter Netto-Teilwert' : 'Nettovermögen IST',
            style: const TextStyle(color: muted),
          ),
          Text(
            assetMoney(w.net),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: w.net.isNegative ? red : green,
            ),
          ),
          Text(
            'SOLL: ${assetMoney(t.net)}',
            style: const TextStyle(color: blue),
          ),
          if (w.unpriced > 0)
            Text(
              '${w.unpriced} einbezogene Position(en) ohne Bewertung. Summe und Anteile sind unvollständig.',
              style: const TextStyle(color: gold, fontSize: 12),
            ),
          space(),
          distribution('Liquidität', w.cash, w.gross, blue),
          distribution('Investitionen', w.investments, w.gross, gold),
          if (w.other > BigInt.zero)
            distribution('Weitere Vermögenswerte', w.other, w.gross, violet),
          Text('Bruttovermögen: ${assetMoney(w.gross)}'),
          Text(
            'Abzüglich Schulden: ${assetMoney(w.debt)}',
            style: const TextStyle(color: red),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('K-Bilanz für Vermögens-IST'),
            subtitle: const Text(
              'Ersetzt manuellen Investitionsbestand, addiert ihn nicht.',
            ),
            value: f.linkPortfolioToPlan,
            onChanged: (v) => setState(() => f.linkPortfolioToPlan = v),
          ),
        ],
      ),
    );
  }

  Widget categoryCard(FinanceCategory c, DateTime now, FinancePeriod period) {
    final actual = expenseTotal(f.bookings, c.id, period);
    final target = mappedPlanTarget(f.plan, c.id);
    final ref = categoryReference(
      f,
      c,
      balancePeriod(now, now, rolling: false, days: 30),
      now,
      rolling: false,
      days: 30,
    );
    return card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, color: c.color, size: 12),
              const SizedBox(width: 8),
              Expanded(child: Text(c.name)),
              IconButton(
                tooltip: 'Referenz bearbeiten: ${c.name}',
                onPressed: () async {
                  await widget.onBudget(c);
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.settings_outlined, size: 20),
              ),
            ],
          ),
          Text('Gebucht bis heute: ${money(actual)}'),
          Text(
            'Zugeordnetes Monats-SOLL: ${target == null ? '—' : money(target)}',
            style: const TextStyle(color: blue),
          ),
          note(
            'Bilanz-Referenz pro Monat: ${ref.cents == null ? '—' : money(ref.cents!)}${c.useAverage ? ' · ${ref.coveredMonths}/${c.averageMonths} Monate' : ''}',
          ),
          if (target != null && target > 0)
            TextButton(
              onPressed: () => setState(() {
                c.referenceCents = target;
                c.useAverage = false;
              }),
              child: const Text('SOLL als manuelle Referenz übernehmen'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = summarizePlan(f.plan, target: false).projected(factor),
        t = summarizePlan(f.plan, target: true).projected(factor);
    final scale = [
      a.income,
      t.income,
      a.fixed,
      t.fixed,
      a.variable,
      t.variable,
      a.saving,
      t.saving,
    ].fold<int>(0, (s, n) => n > s ? n : s);
    final now = dayOnly(DateTime.now());
    final period = FinancePeriod(DateTime(now.year, now.month), now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        note(
          'Planwerte sind manuell. Historische Buchungen und Vermögenswerte werden getrennt ausgewertet.',
        ),
        space(),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Monat')),
            ButtonSegment(value: true, label: Text('Jahr ×12')),
          ],
          selected: {f.annualPlan},
          onSelectionChanged: (v) => setState(() => f.annualPlan = v.first),
        ),
        space(),
        card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              note('Verfügbar nach Sparrate · IST'),
              Text(
                money(a.available),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: resultColor(a.available),
                ),
              ),
              Text(
                'SOLL: ${money(t.available)}',
                style: const TextStyle(color: blue),
              ),
              space(),
              note('IST (oben) / SOLL (unten, blau) · gemeinsame Skala'),
              space(6),
              comparison('Einkommen', a.income, t.income, green, scale),
              comparison('Fixkosten', a.fixed, t.fixed, red, scale),
              comparison(
                'Variable Kosten',
                a.variable,
                t.variable,
                gold,
                scale,
              ),
              comparison('Sparrate', a.saving, t.saving, violet, scale),
            ],
          ),
        ),
        head('Planpositionen · antippen zum Öffnen'),
        section('Einkommen', Icons.arrow_downward, green),
        section('Fixkosten', Icons.calendar_month_outlined, red),
        section('Variable Kosten', Icons.shopping_bag_outlined, gold),
        section('Sparen / Investieren', Icons.savings_outlined, blue),
        section('Schulden', Icons.account_balance_outlined, red),
        section('Vermögen', Icons.pie_chart_outline, violet),
        head('Ausgabenstruktur · IST ohne Sparrate'),
        card(
          Column(
            children: [
              for (final s in planExpenseSections)
                for (final g in planSections[s]!)
                  distribution(
                    g,
                    BigInt.from(
                      planGroupTotal(f.plan, g, target: false) * factor,
                    ),
                    BigInt.from(a.expenses),
                    s == 'Fixkosten' ? blue : gold,
                  ),
              note('Fixkosten und variable Kosten; Sparen ist separat.'),
            ],
          ),
        ),
        head('Vermögen und Schulden'),
        wealthCard(),
        head('Bilanz-Abgleich · ${months[now.month - 1]} ${now.year}'),
        note(
          'Nur laufender Monat bis heute. Zugeordnete SOLL-Positionen werden je Kategorie einmal summiert. Referenzwerte werden nicht zusätzlich als Kosten gezählt.',
        ),
        space(),
        for (final c in f.activeCategories) categoryCard(c, now, period),
        note(
          'Nicht zugeordnete Planpositionen bleiben in der Planung enthalten. Archivierte Kategorien bleiben historisch erhalten.',
        ),
      ],
    );
  }
}

class _PlanItemEditor extends StatefulWidget {
  final PlanItem? existing;
  final bool stock, fixedName;
  final List<FinanceCategory> categories;
  const _PlanItemEditor({
    required this.existing,
    required this.stock,
    required this.fixedName,
    required this.categories,
  });
  @override
  State<_PlanItemEditor> createState() => _PlanItemEditorState();
}

class _PlanItemEditorState extends State<_PlanItemEditor> {
  final form = GlobalKey<FormState>();
  late String name = widget.existing?.name ?? '';
  late String actual = centsInput(widget.existing?.actual ?? 0);
  late String target = centsInput(widget.existing?.target ?? 0);
  late String selected = widget.existing?.categoryId ?? '';
  String? amountError(String? v) => parseCents(v ?? '') == null
      ? 'Betrag ab 0 mit bis zu 2 Nachkommastellen eingeben.'
      : null;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.existing == null
          ? 'Planposition hinzufügen'
          : 'Planposition bearbeiten',
    ),
    content: SingleChildScrollView(
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.stock
                  ? 'Bestandswert in EUR'
                  : 'Monatlicher Betrag in EUR',
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('plan-name'),
              initialValue: name,
              readOnly: widget.fixedName,
              decoration: const InputDecoration(labelText: 'Name'),
              onChanged: (v) => name = v,
              validator: (v) =>
                  (v ?? '').trim().isEmpty || (v ?? '').trim().length > 80
                  ? 'Name mit 1–80 Zeichen eingeben.'
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('plan-actual'),
              initialValue: actual,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'IST'),
              onChanged: (v) => actual = v,
              validator: amountError,
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('plan-target'),
              initialValue: target,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'SOLL'),
              onChanged: (v) => target = v,
              validator: amountError,
            ),
            if (widget.categories.isNotEmpty) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: selected,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Bilanz-Kategorie (optional)',
                ),
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('Keine Zuordnung'),
                  ),
                  for (final c in widget.categories)
                    DropdownMenuItem(
                      value: c.id,
                      child: Text(
                        c.archived ? '${c.name} (archiviert)' : c.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => selected = v ?? ''),
              ),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Abbrechen'),
      ),
      FilledButton(
        onPressed: () {
          if (form.currentState!.validate())
            Navigator.pop(
              context,
              PlanItem(
                name.trim(),
                parseCents(actual)!,
                parseCents(target)!,
                categoryId: selected.isEmpty ? null : selected,
              ),
            );
        },
        child: const Text('Übernehmen'),
      ),
    ],
  );
}
