part of '../main.dart';

Widget _assetPanel(Widget child) => Container(
  margin: const EdgeInsets.only(bottom: 8),
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: line),
  ),
  child: child,
);
Widget _assetHint(String text) =>
    Text(text, style: const TextStyle(color: muted, fontSize: 12));
Widget _assetMetric(String label, String value, {Color? color}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 5),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _assetHint(label),
      Text(
        value,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 18,
          color: color,
        ),
      ),
    ],
  ),
);
Color _assetGainColor(BigInt? value) => value == null
    ? muted
    : value.isNegative
    ? red
    : green;

class AssetDashboard extends StatefulWidget {
  final AssetPortfolio portfolio;
  final VoidCallback onSettings;
  final Future<void> Function(String, String) onExport;
  const AssetDashboard({
    super.key,
    required this.portfolio,
    required this.onSettings,
    required this.onExport,
  });
  @override
  State<AssetDashboard> createState() => _AssetDashboardState();
}

class _AssetDashboardState extends State<AssetDashboard> {
  String? selectedId;
  AssetPortfolio get p => widget.portfolio;
  Future<void> trade(PortfolioAsset a, AssetTradeType type) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AssetTradeEditor(portfolio: p, asset: a, type: type),
    );
    if (mounted && ok == true) setState(() {});
  }

  Future<void> quote(PortfolioAsset a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AssetQuoteEditor(portfolio: p, asset: a),
    );
    if (mounted && ok == true) setState(() {});
  }

  Future<void> remove(PortfolioAsset a, AssetTrade t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Transaktion löschen?'),
        content: const Text(
          'Die Bestands- und Gewinnberechnungen werden neu ausgeführt. Diese Änderung gilt nur in der laufenden Demo.',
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
    if (!mounted || ok != true) return;
    try {
      setState(() => p.removeTrade(a, t));
    } on StateError {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nicht löschbar: Ein späterer Verkauf benötigt diesen Bestand.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final available = p.visible.toList();
    final matches = available.where((a) => a.id == selectedId);
    final current = matches.isNotEmpty
        ? matches.first
        : available.isEmpty
        ? null
        : available.first;
    final totals = p.totals();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _assetPanel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Vermögensübersicht',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              _assetMetric(
                totals.unpriced == 0
                    ? 'Aktueller Wert (manuell)'
                    : 'Bekannter Teilwert (unvollständig)',
                assetMoney(totals.knownValue),
              ),
              if (totals.unpriced > 0)
                Text(
                  '${totals.unpriced} einbezogene Position(en) ohne Bewertung.',
                  style: const TextStyle(color: gold),
                ),
              _assetMetric(
                'Anschaffungskosten des Restbestands',
                assetMoney(totals.cost),
              ),
              _assetMetric('Netto investiert', assetMoney(totals.netInvested)),
              _assetMetric(
                'Realisierter Gewinn / Verlust',
                assetMoney(totals.realized),
                color: _assetGainColor(totals.realized),
              ),
              _assetHint(
                '${p.included.length} Positionen einbezogen · ausgeblendete Positionen können mitgerechnet sein.',
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: widget.onSettings,
          icon: const Icon(Icons.settings_outlined),
          label: const Text('Assets verwalten'),
        ),
        const SizedBox(height: 8),
        if (current == null)
          _assetHint(
            'Keine sichtbaren aktiven Assets. Lege in den Einstellungen ein Asset an oder blende eines wieder ein.',
          )
        else ...[
          DropdownButtonFormField<String>(
            key: ValueKey('asset-${current.id}'),
            initialValue: current.id,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Asset'),
            items: available
                .map(
                  (a) => DropdownMenuItem(
                    value: a.id,
                    child: Text(a.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => selectedId = v),
          ),
          const SizedBox(height: 10),
          _position(current),
          OutlinedButton.icon(
            onPressed: () => quote(current),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Bewertung bearbeiten'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => trade(current, AssetTradeType.buy),
                  child: const Text('+ Kauf'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: p.position(current).quantity == BigInt.zero
                      ? null
                      : () => trade(current, AssetTradeType.sell),
                  child: const Text('− Verkauf'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Transaktionshistorie',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (p.history(current).isEmpty)
            _assetHint('Noch keine Transaktionen.'),
          ...p.history(current).reversed.map((t) => _tradeTile(current, t)),
          OutlinedButton(
            onPressed: () => widget.onExport(
              'achtplus-asset-${current.id}.csv',
              exportAssetCsv(p, asset: current),
            ),
            child: const Text('Dieses Asset als CSV exportieren'),
          ),
        ],
        OutlinedButton(
          onPressed: () =>
              widget.onExport('achtplus-assets.csv', exportAssetCsv(p)),
          child: const Text('Alle Asset-Transaktionen exportieren'),
        ),
        _assetHint(
          'Export enthält auch archivierte und ausgeblendete Assets. Allgemeines CSV-Format, kein Steuer-Tool-Format. Keine Kurs-API aktiv. Keine automatische Übernahme in die Bilanz.',
        ),
      ],
    );
  }

  Widget _position(PortfolioAsset a) {
    final pos = p.position(a);
    final gain = pos.unrealized;
    return _assetPanel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            a.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          _assetHint(a.group),
          if (!a.included)
            const Text(
              'Von Vermögenssumme ausgeschlossen',
              style: TextStyle(color: gold),
            ),
          _assetMetric(
            'Bestand',
            '${assetDecimal(pos.quantity, a.decimals)} ${a.unit}',
          ),
          _assetMetric(
            'Aktueller Wert',
            pos.value == null ? 'Nicht bewertet' : assetMoney(pos.value!),
          ),
          _assetMetric(
            'Anschaffungskosten des Restbestands',
            assetMoney(pos.cost),
          ),
          _assetMetric('Netto investiert', assetMoney(pos.netInvested)),
          _assetMetric(
            'Unrealisierter Gewinn / Verlust',
            gain == null ? '—' : assetMoney(gain),
            color: _assetGainColor(gain),
          ),
          _assetMetric(
            'Realisierter Gewinn / Verlust',
            assetMoney(pos.realized),
            color: _assetGainColor(pos.realized),
          ),
          _assetHint(
            a.quote == null
                ? 'Keine Bewertung hinterlegt.'
                : 'Manuell: ${assetDecimal(a.quote!, 8)} EUR / ${a.unit} · ${dateLabel(a.quoteDate!)} · kein Live-Kurs',
          ),
          if (a.location.isNotEmpty) _assetHint('Verwahrung: ${a.location}'),
        ],
      ),
    );
  }

  Widget _tradeTile(PortfolioAsset a, AssetTrade t) => _assetPanel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '${t.type == AssetTradeType.buy ? 'Kauf' : 'Verkauf'} · ${dateLabel(t.date)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              tooltip: 'Transaktion löschen',
              onPressed: () => remove(a, t),
              icon: const Icon(Icons.delete_outline, size: 19),
            ),
          ],
        ),
        Text(
          assetMoney(t.amount),
          style: TextStyle(color: t.type == AssetTradeType.buy ? red : green),
        ),
        Text(
          '${assetDecimal(t.quantity, a.decimals)} ${a.unit} · Gebühren ${assetMoney(t.fee)}',
        ),
        if (t.venue.isNotEmpty) _assetHint('Anbieter: ${t.venue}'),
        if (t.receipt.isNotEmpty) _assetHint('Beleg: ${t.receipt}'),
        if (t.note.isNotEmpty) _assetHint(t.note),
      ],
    ),
  );
}

class AssetSettings extends StatefulWidget {
  final AssetPortfolio portfolio;
  const AssetSettings({super.key, required this.portfolio});
  @override
  State<AssetSettings> createState() => _AssetSettingsState();
}

class _AssetSettingsState extends State<AssetSettings> {
  AssetPortfolio get p => widget.portfolio;
  Future<void> edit({PortfolioAsset? existing, AssetTemplate? template}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) =>
          AssetEditor(portfolio: p, existing: existing, template: template),
    );
    if (mounted && ok == true) setState(() {});
  }

  Future<void> catalog() async {
    final t = await showDialog<AssetTemplate>(
      context: context,
      builder: (_) => const AssetCatalogDialog(),
    );
    if (mounted && t != null) await edit(template: t);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Asset-Verwaltung',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      _assetHint(
        '203 Vorlagen · 16 Anlageklassen. Vorlagen sind keine tatsächlichen Bestände.',
      ),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: catalog,
        icon: const Icon(Icons.search),
        label: const Text('Asset-Katalog öffnen'),
      ),
      OutlinedButton.icon(
        onPressed: () => edit(),
        icon: const Icon(Icons.add),
        label: const Text('Eigenes Asset anlegen'),
      ),
      const SizedBox(height: 12),
      _assetHint(
        'Sichtbarkeit und Berechnung sind getrennt. Archivieren entfernt das Asset aus beiden Ansichten, behält aber die Historie.',
      ),
      const SizedBox(height: 8),
      ...p.assets.map(
        (a) => _assetPanel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(a.name),
                subtitle: Text('${a.group} · ${a.unit}'),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => edit(existing: a),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Anzeigen'),
                value: !a.hidden && !a.archived,
                onChanged: a.archived
                    ? null
                    : (v) => setState(() => a.hidden = !v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('In Vermögen einrechnen'),
                value: a.included && !a.archived,
                onChanged: a.archived
                    ? null
                    : (v) => setState(() => a.included = v),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() => a.archived = !a.archived),
                icon: Icon(
                  a.archived
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined,
                ),
                label: Text(a.archived ? 'Reaktivieren' : 'Archivieren'),
              ),
            ],
          ),
        ),
      ),
      _assetHint(
        'Aktivierte Assets und Transaktionen existieren nur im Arbeitsspeicher. Basiswährung EUR. Automatische Kursquellen und Währungsumrechnung folgen später.',
      ),
    ],
  );
}

class AssetCatalogDialog extends StatefulWidget {
  const AssetCatalogDialog({super.key});
  @override
  State<AssetCatalogDialog> createState() => _AssetCatalogDialogState();
}

class _AssetCatalogDialogState extends State<AssetCatalogDialog> {
  String query = '', group = '';
  @override
  Widget build(BuildContext context) {
    final groups = assetCatalog.map((t) => t.group).toSet().toList();
    final q = query.trim().toLowerCase();
    final results = assetCatalog
        .where(
          (t) =>
              (group.isEmpty || t.group == group) &&
              '${t.name} ${t.symbol} ${t.group}'.toLowerCase().contains(q),
        )
        .toList();
    return AlertDialog(
      scrollable: true,
      title: const Text('Asset-Katalog'),
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('asset-search'),
              onChanged: (v) => setState(() => query = v),
              decoration: const InputDecoration(
                labelText: 'Suchen',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: group,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Anlageklasse'),
              items: ['', ...groups]
                  .map(
                    (g) => DropdownMenuItem(
                      value: g,
                      child: Text(
                        g.isEmpty ? 'Alle Anlageklassen' : g,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => group = v ?? ''),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: _assetHint('${results.length} Vorlagen'),
            ),
            SizedBox(
              height: 260,
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (_, i) {
                  final t = results[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.name),
                    subtitle: Text(t.group),
                    trailing: const Icon(Icons.add),
                    onTap: () => Navigator.pop(context, t),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Schließen'),
        ),
      ],
    );
  }
}

class AssetEditor extends StatefulWidget {
  final AssetPortfolio portfolio;
  final PortfolioAsset? existing;
  final AssetTemplate? template;
  const AssetEditor({
    super.key,
    required this.portfolio,
    this.existing,
    this.template,
  });
  @override
  State<AssetEditor> createState() => _AssetEditorState();
}

class _AssetEditorState extends State<AssetEditor> {
  late final TextEditingController name, unit, decimals, symbol, location;
  late String group;
  String? error;
  @override
  void initState() {
    super.initState();
    final a = widget.existing;
    final t = widget.template;
    name = TextEditingController(text: a?.name ?? t?.name ?? '');
    unit = TextEditingController(text: a?.unit ?? t?.unit ?? 'Stück');
    decimals = TextEditingController(
      text: '${a?.decimals ?? t?.decimals ?? 0}',
    );
    symbol = TextEditingController(text: a?.symbol ?? t?.symbol ?? '');
    location = TextEditingController(text: a?.location ?? '');
    group = a?.group ?? t?.group ?? 'Sonstige';
  }

  @override
  void dispose() {
    for (final c in [name, unit, decimals, symbol, location]) {
      c.dispose();
    }
    super.dispose();
  }

  void save() {
    final a = widget.existing;
    final n = name.text.trim();
    final d = int.tryParse(decimals.text.trim());
    if (n.isEmpty ||
        n.length > 80 ||
        widget.portfolio.assets.any(
          (x) => x != a && x.name.toLowerCase() == n.toLowerCase(),
        )) {
      setState(() => error = 'Eindeutigen Namen mit 1–80 Zeichen eingeben.');
      return;
    }
    if (a == null) {
      if (unit.text.trim().isEmpty ||
          unit.text.trim().length > 20 ||
          d == null ||
          d < 0 ||
          d > 18) {
        setState(() => error = 'Einheit und 0–18 Nachkommastellen eingeben.');
        return;
      }
      widget.portfolio.addAsset(
        name: n,
        group: group,
        unit: unit.text,
        decimals: d,
        symbol: symbol.text,
        location: location.text,
        templateId: widget.template?.id ?? '',
      );
    } else {
      a.name = n;
      a.location = location.text.trim();
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing != null;
    final groups = ['Sonstige', ...assetCatalog.map((t) => t.group).toSet()];
    return AlertDialog(
      title: Text(existing ? 'Asset bearbeiten' : 'Asset anlegen'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              maxLength: 80,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            DropdownButtonFormField<String>(
              initialValue: group,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Anlageklasse'),
              items: groups
                  .map(
                    (g) => DropdownMenuItem(
                      value: g,
                      child: Text(g, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: existing ? null : (v) => setState(() => group = v!),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: symbol,
              enabled: !existing,
              maxLength: 20,
              decoration: const InputDecoration(labelText: 'Kürzel (optional)'),
            ),
            TextField(
              controller: unit,
              enabled: !existing,
              maxLength: 20,
              decoration: const InputDecoration(labelText: 'Mengeneinheit'),
            ),
            TextField(
              controller: decimals,
              enabled: !existing,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nachkommastellen (0–18)',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: location,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Verwahrort (optional)',
              ),
            ),
            if (existing)
              _assetHint(
                'Anlageklasse, Kürzel, Einheit und Präzision bleiben nach dem Anlegen unverändert, damit die Historie eindeutig bleibt.',
              ),
            if (error != null) Text(error!, style: const TextStyle(color: red)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(onPressed: save, child: const Text('Speichern')),
      ],
    );
  }
}

class AssetTradeEditor extends StatefulWidget {
  final AssetPortfolio portfolio;
  final PortfolioAsset asset;
  final AssetTradeType type;
  const AssetTradeEditor({
    super.key,
    required this.portfolio,
    required this.asset,
    required this.type,
  });
  @override
  State<AssetTradeEditor> createState() => _AssetTradeEditorState();
}

class _AssetTradeEditorState extends State<AssetTradeEditor> {
  final quantity = TextEditingController(),
      amount = TextEditingController(),
      fee = TextEditingController(),
      venue = TextEditingController(),
      receipt = TextEditingController(),
      note = TextEditingController();
  DateTime date = dayOnly(DateTime.now());
  String? error;
  @override
  void dispose() {
    for (final c in [quantity, amount, fee, venue, receipt, note]) {
      c.dispose();
    }
    super.dispose();
  }

  void save() {
    final q = parseAssetDecimal(quantity.text, widget.asset.decimals),
        a = parseAssetDecimal(amount.text, 2),
        f = parseAssetDecimal(fee.text.trim().isEmpty ? '0' : fee.text, 2);
    if (q == null ||
        a == null ||
        f == null ||
        q <= BigInt.zero ||
        a <= BigInt.zero ||
        (widget.type == AssetTradeType.sell && f > a)) {
      setState(
        () => error =
            'Positive Menge und Betrag sowie gültige Gebühren eingeben.',
      );
      return;
    }
    try {
      widget.portfolio.addTrade(
        widget.asset,
        date,
        widget.type,
        q,
        a,
        f,
        venue: venue.text.trim(),
        receipt: receipt.text.trim(),
        note: note.text.trim(),
      );
    } on StateError {
      setState(
        () => error = 'Nicht genug Bestand am Verkaufstag oder ein späterer Verkauf wäre ungültig.',
      );
      return;
    } on ArgumentError {
      setState(() => error = 'Eingaben prüfen.');
      return;
    }
    Navigator.pop(context, true);
  }

  Widget field(
    TextEditingController c,
    String label, {
    bool numeric = false,
    int? max,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextField(
      controller: c,
      maxLength: max,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(labelText: label),
    ),
  );
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.type == AssetTradeType.buy ? 'Kauf erfassen' : 'Verkauf erfassen',
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.asset.name),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: date,
                firstDate: DateTime(2000),
                lastDate: dayOnly(DateTime.now()),
              );
              if (mounted && d != null) setState(() => date = d);
            },
            icon: const Icon(Icons.calendar_today),
            label: Text(dateLabel(date)),
          ),
          const SizedBox(height: 8),
          field(quantity, 'Menge in ${widget.asset.unit}', numeric: true),
          _assetHint('Bis zu ${widget.asset.decimals} Nachkommastellen.'),
          const SizedBox(height: 8),
          field(amount, 'Gesamtbetrag vor Gebühren (EUR)', numeric: true),
          field(fee, 'Gebühren (EUR, optional)', numeric: true),
          field(venue, 'Börse / Anbieter', max: 100),
          field(receipt, 'Belegreferenz / Dateiname', max: 150),
          field(note, 'Notiz', max: 300),
          _assetHint(
            'Belegreferenz ist nur Text. Es werden keine Dateien kopiert. Kein automatischer Eintrag in die Bilanz.',
          ),
          if (error != null) Text(error!, style: const TextStyle(color: red)),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Abbrechen'),
      ),
      FilledButton(onPressed: save, child: const Text('Transaktion speichern')),
    ],
  );
}

class AssetQuoteEditor extends StatefulWidget {
  final AssetPortfolio portfolio;
  final PortfolioAsset asset;
  const AssetQuoteEditor({
    super.key,
    required this.portfolio,
    required this.asset,
  });
  @override
  State<AssetQuoteEditor> createState() => _AssetQuoteEditorState();
}

class _AssetQuoteEditorState extends State<AssetQuoteEditor> {
  late final TextEditingController price;
  late DateTime date;
  String? error;
  @override
  void initState() {
    super.initState();
    price = TextEditingController(
      text: widget.asset.quote == null
          ? ''
          : assetDecimal(widget.asset.quote!, 8),
    );
    date = widget.asset.quoteDate ?? dayOnly(DateTime.now());
  }

  @override
  void dispose() {
    price.dispose();
    super.dispose();
  }

  void save() {
    final v = parseAssetDecimal(price.text, 8);
    if (v == null) {
      setState(
        () => error =
            'Nichtnegativen Preis mit höchstens 8 Nachkommastellen eingeben.',
      );
      return;
    }
    widget.portfolio.setQuote(widget.asset, v, date);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Manuelle Bewertung'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.asset.name),
          const SizedBox(height: 8),
          TextField(
            controller: price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'EUR je ${widget.asset.unit}',
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: date,
                firstDate: DateTime(2000),
                lastDate: dayOnly(DateTime.now()),
              );
              if (mounted && d != null) setState(() => date = d);
            },
            icon: const Icon(Icons.calendar_today),
            label: Text(dateLabel(date)),
          ),
          _assetHint(
            'Bewertung eines einzelnen Stücks bzw. einer Mengeneinheit. Kein automatischer Kursabruf.',
          ),
          if (error != null) Text(error!, style: const TextStyle(color: red)),
          TextButton(
            onPressed: () {
              widget.portfolio.setQuote(widget.asset, null, date);
              Navigator.pop(context, true);
            },
            child: const Text('Bewertung entfernen'),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Abbrechen'),
      ),
      FilledButton(onPressed: save, child: const Text('Speichern')),
    ],
  );
}
