part of '../main.dart';

class Workspace extends StatefulWidget {
  const Workspace({super.key});
  @override
  State<Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<Workspace> {
  Page page = Page.home;
  final history = <Page>[];
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selected = dayOnly(DateTime.now());
  late DateTime bookingDay = dayOnly(DateTime.now());
  DateTime overviewDay = dayOnly(DateTime.now());
  String selectedCategory = 'food';
  BookingCalculator calculator = BookingCalculator();
  final finance = FinanceState();
  List<Booking> get bookings => finance.bookings;
  Page settingsModule = Page.balance;
  String titleOf(Page p) => finance.modules[p]?.title ?? titles[p]!;
  Page? get currentFinanceModule {
    if (finance.modules.containsKey(page)) return page;
    if (page == Page.day ||
        page == Page.month ||
        page == Page.dayOverview ||
        page == Page.categoryDetail ||
        page == Page.amountEntry) {
      for (final p in history.reversed) {
        if (finance.modules.containsKey(p)) return p;
      }
      return Page.balance;
    }
    return null;
  }

  void openSettings() {
    final module = currentFinanceModule;
    if (module == null) {
      open(Page.settings);
      return;
    }
    settingsModule = module;
    open(Page.moduleSettings);
  }

  final memos = <Memo>[];
  final routines = [
    Routine('Finanzen nachtragen', 'Alle 7 Tage'),
    Routine('Dokumente überprüfen', 'Monatlich'),
  ];
  int nextId = 1;
  int noteFilter = 1;
  String asset = 'btc';
  String sync = 'Upload';
  String assistantType = 'Job';
  String assistantMode = 'Mit Freigabe';
  String payment = 'Digital';
  String category = 'food';
  bool income = false;
  final amount = TextEditingController(), bookingMemo = TextEditingController();
  final sources = <String, List<String>>{
    'Job': ['LinkedIn', 'XING'],
    'Wohnung': ['WG-Gesucht', 'ImmobilienScout24'],
  };
  final offers = const [
    Offer(
      'Job',
      'Projektkoordinator',
      'Beispielunternehmen · Göttingen',
      'Vollzeit · Hybrid. Organisation und Projektbetreuung.',
    ),
    Offer(
      'Job',
      'Mitarbeiter Verwaltung',
      'Beispielorganisation · Göttingen',
      'Vollzeit · Unbefristet. Administrative Aufgaben.',
    ),
    Offer(
      'Wohnung',
      '2-Zimmer-Wohnung',
      'Beispielangebot · Göttingen',
      '54 m² · 720 € warm · Balkon',
    ),
    Offer(
      'Wohnung',
      'WG-Zimmer',
      'Beispielangebot · Göttingen',
      '18 m² · 380 € warm',
    ),
  ];
  final decisions = <int, String>{};
  Map<String, List<PlanItem>> get plan => finance.plan;
  @override
  void initState() {
    super.initState();
    final now = dayOnly(DateTime.now());
    seedDemoBookings(finance, now);
    memos.addAll([
      Memo(nextId++, 'Finanznotizen nachtragen', now),
      Memo(nextId++, 'Lebenslauf überprüfen', shiftDay(now, 2)),
      Memo(nextId++, 'Quartalsplanung', shiftDay(now, 49)),
    ]);
  }

  @override
  void dispose() {
    amount.dispose();
    bookingMemo.dispose();
    super.dispose();
  }

  void open(Page p) {
    setState(() {
      history.add(page);
      page = p;
      if (p == Page.calendar &&
          (selected.year != month.year || selected.month != month.month)) {
        selected = DateTime(month.year, month.month);
      }
    });
  }

  void back() {
    setState(() {
      page = history.isEmpty ? Page.home : history.removeLast();
    });
  }

  void home() {
    setState(() {
      history.clear();
      page = Page.home;
    });
  }

  void notice(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  void moveMonth(int delta) => setState(() {
    month = DateTime(month.year, month.month + delta);
    if (page == Page.calendar) selected = month;
  });
  List<Booking> get monthly => bookings
      .where((b) => b.date.year == month.year && b.date.month == month.month)
      .toList();
  int sum(Iterable<Booking> list) => list.fold(0, (a, b) => a + b.cents);
  int planSum(String group, bool target) =>
      plan[group]!.fold(0, (a, b) => a + (target ? b.target : b.actual));
  int expensePlan(bool target) => plan.keys
      .where(
        (k) => ![
          'Einkommen',
          'Sparsumme',
          'Schulden',
          'Vermögensaufteilung',
        ].contains(k),
      )
      .fold(0, (a, k) => a + planSum(k, target));
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xff08090b),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxAppWidth),
        child: SizedBox.expand(
          child: PopScope(
            canPop: page == Page.home,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) back();
            },
            child: Scaffold(
              appBar: page == Page.amountEntry
                  ? null
                  : AppBar(
                      backgroundColor: bg,
                      leading: page == Page.home
                          ? null
                          : IconButton(
                              tooltip: 'Zurück',
                              onPressed: back,
                              icon: const Icon(Icons.arrow_back),
                            ),
                      title: Text(
                        page == Page.moduleSettings
                            ? '${titleOf(settingsModule)} · Einstellungen'
                            : titleOf(page),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      actions: [
                        if (page != Page.home)
                          IconButton(
                            tooltip: 'Startseite',
                            onPressed: home,
                            icon: const Icon(Icons.home_outlined),
                          ),
                        if (page != Page.settings &&
                            page != Page.moduleSettings)
                          IconButton(
                            tooltip: currentFinanceModule == null
                                ? 'Einstellungen'
                                : '${titleOf(currentFinanceModule!)}-Einstellungen',
                            onPressed: openSettings,
                            icon: Icon(
                              Icons.settings_outlined,
                              color:
                                  finance.modules[currentFinanceModule]?.accent,
                            ),
                          ),
                      ],
                    ),
              body: SafeArea(
                top: page == Page.amountEntry,
                child: SingleChildScrollView(
                  key: ValueKey(page),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (page != Page.amountEntry) ...[
                        const _DemoBanner(),
                        const SizedBox(height: 16),
                      ],
                      ...switch (page) {
                        Page.home => homeBody(),
                        Page.balance => balanceBody(),
                        Page.month => monthBody(),
                        Page.day => dayBody(),
                        Page.dayOverview => dayOverviewBody(),
                        Page.categoryDetail => categoryDetailBody(),
                        Page.amountEntry => amountEntryBody(),
                        Page.annual => annualBody(),
                        Page.crypto => cryptoBody(),
                        Page.plan => planBody(),
                        Page.calendar => calendarBody(),
                        Page.week => weekBody(),
                        Page.routines => routineBody(),
                        Page.docs => docsBody(),
                        Page.assistant => assistantBody(),
                        Page.settings => settingsBody(),
                        Page.moduleSettings => moduleSettingsBody(),
                      },
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget gap([double h = 12]) => SizedBox(height: h);
  Widget heading(String s) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 8),
    child: Text(
      s,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
  );
  Widget hint(String s) =>
      Text(s, style: const TextStyle(color: muted, fontSize: 12, height: 1.4));
  Widget panel(Widget child, {EdgeInsets padding = const EdgeInsets.all(14)}) =>
      Material(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      );
  Widget monthBar() => panel(
    Row(
      children: [
        IconButton(
          onPressed: () => moveMonth(-1),
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Vorheriger Monat',
        ),
        Expanded(
          child: Text(
            '${months[month.month - 1]} ${month.year}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          onPressed: () => moveMonth(1),
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Nächster Monat',
        ),
      ],
    ),
    padding: EdgeInsets.zero,
  );
  Widget tile(Page p, IconData icon, Color color, String subtitle) => Material(
    color: surface,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => open(p),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 8),
            Text(
              titleOf(p),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            Text(
              finance.modules[p]?.subtitle ?? subtitle,
              style: const TextStyle(color: muted, fontSize: 11),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ),
  );
  List<Widget> homeBody() => [
    monthBar(),
    gap(),
    heading('FINANZEN'),
    GridView.count(
      crossAxisCount: 2,
      mainAxisExtent: 148,
      mainAxisSpacing: 9,
      crossAxisSpacing: 9,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        tile(
          Page.balance,
          Icons.account_balance_wallet_outlined,
          green,
          'Tägliches Protokoll',
        ),
        tile(Page.annual, Icons.bar_chart, green, 'Jahresübersicht'),
        tile(Page.crypto, Icons.currency_bitcoin, green, 'Investitionen'),
        tile(Page.plan, Icons.compare_arrows, green, 'IST / SOLL'),
      ],
    ),
    heading('ORGANISATION'),
    GridView.count(
      crossAxisCount: 2,
      mainAxisExtent: 148,
      mainAxisSpacing: 9,
      crossAxisSpacing: 9,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        tile(Page.calendar, Icons.calendar_month_outlined, blue, 'Kalender'),
        tile(Page.week, Icons.sticky_note_2_outlined, blue, 'Schnellnotizen'),
        tile(Page.routines, Icons.repeat, violet, 'Wiederkehrendes'),
        tile(Page.docs, Icons.folder_open, gold, 'Unterlagen'),
      ],
    ),
    gap(),
    panel(
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.auto_awesome, color: violet),
        title: const Text(
          '+1 Assistent',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('Jobs · Wohnungen'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => open(Page.assistant),
      ),
    ),
    gap(),
    hint('Offline-Interface · Keine Konten verbunden'),
  ];
  Widget metric(String label, int value, {Color? color}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      hint(label),
      Text(
        money(value),
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    ],
  );
  FinancePeriod get currentPeriod => balancePeriod(
    month,
    DateTime.now(),
    rolling: finance.rollingBalance,
    days: finance.balanceDays,
  );
  BudgetReference referenceFor(FinanceCategory c) => categoryReference(
    finance,
    c,
    currentPeriod,
    dayOnly(DateTime.now()),
    rolling: finance.rollingBalance,
    days: finance.balanceDays,
  );
  String get periodLabel =>
      '${dateLabel(currentPeriod.start)} – ${dateLabel(currentPeriod.end)}';
  List<Widget> balanceBody() {
    final period = currentPeriod;
    final list = bookings.where((b) => period.contains(b.date)).toList();
    final ins = sum(list.where((b) => b.cents > 0));
    final outs = -sum(list.where((b) => b.cents < 0));
    return [
      if (!finance.rollingBalance)
        monthBar()
      else
        panel(
          Column(
            children: [
              Text(
                'Letzte ${finance.balanceDays} Tage',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              hint(periodLabel),
            ],
          ),
        ),
      gap(),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            metric(
              'Zeitraumsaldo (ohne Anfangsbestand)',
              ins - outs,
              color: ins >= outs ? green : red,
            ),
            gap(),
            Row(
              children: [
                Expanded(child: metric('Einnahmen', ins, color: green)),
                Expanded(child: metric('Abflüsse', outs, color: red)),
              ],
            ),
          ],
        ),
      ),
      heading('Kategorien'),
      hint('Weiß: Ausgaben · Blau: Referenzwert'),
      gap(6),
      ...finance.categories
          .where((c) => !c.archived || list.any((b) => b.categoryId == c.id))
          .map((c) {
            final out = expenseTotal(list, c.id, period);
            final ref = referenceFor(c);
            final limit = ref.cents;
            final percent = limit != null && limit > 0
                ? '${(out * 100 / limit).toStringAsFixed(0)} % der Referenz'
                : '';
            final excess = limit != null && limit > 0 && out > limit
                ? ' · ${money(out - limit)} darüber (+${((out - limit) * 100 / limit).toStringAsFixed(0)} %)'
                : '';
            return panel(
              InkWell(
                onTap: () {
                  selectedCategory = c.id;
                  open(Page.categoryDetail);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.circle, size: 12, color: c.color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            c.archived ? '${c.name} (archiviert)' : c.name,
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: muted),
                      ],
                    ),
                    gap(5),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        Text(money(out)),
                        const Text('/', style: TextStyle(color: muted)),
                        Text(
                          limit == null ? '—' : money(limit),
                          style: const TextStyle(color: blue),
                        ),
                      ],
                    ),
                    gap(8),
                    BudgetBar(actual: out, limit: limit),
                    gap(4),
                    if (limit != null && limit > 0)
                      Text(
                        '$percent$excess',
                        style: TextStyle(
                          fontSize: 11,
                          color: out > limit ? red : muted,
                        ),
                      )
                    else
                      hint('Keine positive Referenz gesetzt'),
                    if (c.useAverage)
                      hint(
                        'Durchschnitt: ${ref.coveredMonths}/${c.averageMonths} abgeschlossene Monate',
                      ),
                  ],
                ),
              ),
              padding: const EdgeInsets.all(12),
            );
          })
          .expand((w) => [w, gap(7)]),
      FilledButton.icon(
        onPressed: () => startBooking(dayOnly(DateTime.now())),
        icon: const Icon(Icons.add),
        label: const Text('Buchen'),
      ),
      OutlinedButton(
        onPressed: () {
          if (finance.rollingBalance) {
            final now = DateTime.now();
            month = DateTime(now.year, now.month);
          }
          open(Page.month);
        },
        child: const Text('Monatsdetails'),
      ),
      OutlinedButton(
        onPressed: () => open(Page.plan),
        child: const Text('Regelmäßige Kosten / Finanzplan'),
      ),
    ];
  }

  Widget bookingRow(Booking b, {bool showDate = false}) {
    final c = finance.categoryById(b.categoryId);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.circle, color: c.color, size: 12),
      title: Text(c.name),
      subtitle: Text(
        [
          if (showDate) dateLabel(b.date),
          b.channel,
          if (b.memo.isNotEmpty) b.memo,
        ].join(' · '),
      ),
      trailing: Text(
        money(b.cents),
        style: TextStyle(color: b.cents < 0 ? red : green),
      ),
    );
  }

  List<Widget> categoryDetailBody() {
    final c = finance.categoryById(selectedCategory);
    final list =
        bookings
            .where(
              (b) => b.categoryId == c.id && currentPeriod.contains(b.date),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final actual = expenseTotal(list, c.id, currentPeriod),
        limit = referenceFor(c).cents;
    final referenceLabel = limit == null ? '—' : money(limit);
    return [
      heading(c.name),
      hint(periodLabel),
      gap(),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            metric('Ausgaben', actual),
            gap(),
            Text(
              'Referenz: $referenceLabel',
              style: const TextStyle(color: blue),
            ),
            gap(),
            BudgetBar(actual: actual, limit: limit),
          ],
        ),
      ),
      OutlinedButton(
        onPressed: () => editBudget(c),
        child: const Text('Referenz bearbeiten'),
      ),
      heading('Buchungen'),
      if (list.isEmpty) hint('Keine Buchungen in diesem Zeitraum.'),
      ...list.map((b) => bookingRow(b, showDate: true)),
      if (!c.archived)
        FilledButton.icon(
          onPressed: () =>
              startBooking(dayOnly(DateTime.now()), categoryId: c.id),
          icon: const Icon(Icons.add),
          label: const Text('In dieser Kategorie buchen'),
        ),
    ];
  }

  List<Widget> monthBody() {
    final days = DateTime(month.year, month.month + 1, 0).day;
    return [
      monthBar(),
      gap(),
      hint('Datum · Tagesbewegung · kumulierter Monatssaldo (Demo)'),
      gap(),
      ...List.generate(days, (i) {
        final d = DateTime(month.year, month.month, i + 1);
        final entries = monthly.where((b) => b.date.day == i + 1);
        final delta = sum(entries);
        final running = sum(monthly.where((b) => b.date.day <= i + 1));
        return Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(dateLabel(d)),
              subtitle: entries.isEmpty
                  ? const Text('Keine Buchungen')
                  : Text(
                      entries
                          .map(
                            (b) => b.memo.isEmpty
                                ? finance.categoryById(b.categoryId).name
                                : '${finance.categoryById(b.categoryId).name}: ${b.memo}',
                          )
                          .join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    money(delta),
                    style: TextStyle(color: delta < 0 ? red : green),
                  ),
                  Text(
                    money(running),
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
              onTap: () {
                if (entries.isEmpty) {
                  startBooking(d);
                } else {
                  overviewDay = d;
                  open(Page.dayOverview);
                }
              },
            ),
            const Divider(height: 1),
          ],
        );
      }),
    ];
  }

  List<Widget> dayOverviewBody() {
    final entries = bookings
        .where((b) => dayOnly(b.date) == overviewDay)
        .toList();
    return [
      heading(dateLabel(overviewDay)),
      panel(
        metric(
          'Tagessaldo',
          sum(entries),
          color: sum(entries) < 0 ? red : green,
        ),
      ),
      heading('Kategorien'),
      ...finance.categories
          .where((c) => entries.any((b) => b.categoryId == c.id))
          .map(
            (c) => panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.circle, color: c.color, size: 12),
                      const SizedBox(width: 8),
                      Expanded(child: Text(c.name)),
                      Text(
                        money(sum(entries.where((b) => b.categoryId == c.id))),
                      ),
                    ],
                  ),
                  ...entries
                      .where((b) => b.categoryId == c.id)
                      .map((b) => bookingRow(b)),
                ],
              ),
            ),
          )
          .expand((w) => [w, gap(7)]),
      if (entries.isEmpty) hint('Keine Buchungen für diesen Tag.'),
      FilledButton.icon(
        onPressed: () => startBooking(overviewDay),
        icon: const Icon(Icons.add),
        label: const Text('Buchung hinzufügen'),
      ),
    ];
  }

  Future<DateTime?> chooseDate(DateTime initial) => showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(2000),
    lastDate: DateTime(2100, 12, 31),
  );
  void startBooking(DateTime date, {String? categoryId}) {
    amount.clear();
    bookingMemo.clear();
    income = false;
    payment = 'Digital';
    category = categoryId ?? finance.activeCategories.first.id;
    bookingDay = dayOnly(date);
    open(Page.day);
  }

  Widget bookingCategory() => DropdownButtonFormField<String>(
    key: ValueKey('booking-category-$category'),
    initialValue: category,
    decoration: InputDecoration(
      labelText: 'Kategorie',
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: finance.categoryById(category).color,
          width: 1.5,
        ),
      ),
    ),
    items: finance.activeCategories
        .map(
          (c) => DropdownMenuItem(
            value: c.id,
            child: Text(
              c.name,
              style: TextStyle(color: c.color),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList(),
    isExpanded: true,
    onChanged: (s) => setState(() => category = s!),
  );
  Widget bookingNote() => TextField(
    controller: bookingMemo,
    decoration: const InputDecoration(
      labelText: 'Notiz',
      hintText: 'Notiz hinzufügen',
    ),
    maxLines: 2,
    minLines: 1,
  );
  void openCalculator() {
    calculator = BookingCalculator(amount.text);
    open(Page.amountEntry);
  }

  List<Widget> dayBody() => [
    TweenAnimationBuilder<double>(
      key: ValueKey('date-${dateLabel(bookingDay)}'),
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 850),
      builder: (ctx, value, child) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          backgroundColor: Color.lerp(bg, blue, value * .28),
        ),
        onPressed: () async {
          final d = await chooseDate(bookingDay);
          if (d != null && mounted) setState(() => bookingDay = dayOnly(d));
        },
        icon: const Icon(Icons.calendar_today),
        label: Text(dateLabel(bookingDay)),
      ),
    ),
    gap(),
    SegmentedButton<bool>(
      segments: const [
        ButtonSegment(value: false, label: Text('Abziehen')),
        ButtonSegment(value: true, label: Text('Hinzufügen')),
      ],
      selected: {income},
      onSelectionChanged: (v) => setState(() => income = v.first),
    ),
    gap(),
    bookingCategory(),
    gap(),
    InkWell(
      key: const ValueKey('open-calculator'),
      onTap: openCalculator,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Betrag in EUR',
          suffixIcon: Icon(Icons.calculate_outlined),
        ),
        child: Text(
          amount.text.isEmpty ? '0,00 €' : money(parseCents(amount.text) ?? 0),
          style: TextStyle(color: amount.text.isEmpty ? muted : null),
        ),
      ),
    ),
    gap(),
    bookingNote(),
    gap(),
    SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'Bar', label: Text('Bar')),
        ButtonSegment(value: 'Digital', label: Text('Digital')),
      ],
      selected: {payment},
      onSelectionChanged: (v) => setState(() => payment = v.first),
    ),
    gap(),
    FilledButton(
      onPressed: () {
        final n = parseCents(amount.text);
        if (n == null || n == 0) {
          openCalculator();
          return;
        }
        setState(
          () => finance.addBooking(
            bookingDay,
            income ? n : -n,
            category,
            payment,
            bookingMemo.text,
          ),
        );
        final savedDay = bookingDay;
        amount.clear();
        bookingMemo.clear();
        setState(() {
          overviewDay = savedDay;
          if (history.isNotEmpty && history.last == Page.dayOverview) {
            page = history.removeLast();
          } else {
            page = Page.dayOverview;
          }
        });
        notice('Buchung hinzugefügt (Demo).');
      },
      child: const Text('Buchung hinzufügen'),
    ),
  ];
  List<Widget> amountEntryBody() => [
    Row(
      children: [
        IconButton(
          onPressed: back,
          tooltip: 'Zurück zur Buchung',
          icon: const Icon(Icons.arrow_back),
        ),
        const Expanded(
          child: Text(
            'Taschenrechner',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
    CalculatorPad(calculator: calculator, onChanged: () => setState(() {})),
    gap(),
    bookingCategory(),
    gap(),
    InputDecorator(
      decoration: const InputDecoration(labelText: 'Betrag in EUR'),
      child: Text(
        calculator.entry.isEmpty ? '0,00 €' : '${calculator.entry} €',
        style: TextStyle(color: calculator.entry.isEmpty ? muted : null),
      ),
    ),
    gap(),
    bookingNote(),
    gap(),
    FilledButton(
      onPressed: () {
        final n = calculator.review();
        if (n == null) {
          setState(() {});
          return;
        }
        amount.text = centsInput(n);
        back();
      },
      child: const Text('Buchung prüfen'),
    ),
  ];
  Future<void> editBudget(FinanceCategory c) async {
    final result = await showDialog<BudgetDraft>(
      context: context,
      builder: (ctx) => BudgetEditor(category: c),
    );
    if (!mounted || result == null) return;
    setState(() {
      c.referenceCents = result.cents;
      c.useAverage = result.average;
      c.averageMonths = result.months;
    });
  }

  Widget budgetRow(FinanceCategory c) {
    final now = dayOnly(DateTime.now());
    final ref = categoryReference(
      finance,
      c,
      balancePeriod(now, now, rolling: false, days: 30),
      now,
      rolling: false,
      days: 30,
    );
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.circle, color: c.color, size: 12),
      title: Text(c.name),
      subtitle: Text(
        c.useAverage
            ? 'Durchschnitt · ${ref.coveredMonths}/${c.averageMonths} Monate'
            : 'Manuell · Monatswert',
      ),
      trailing: Text(
        ref.cents == null ? '—' : money(ref.cents!),
        style: const TextStyle(color: blue),
      ),
      onTap: () => editBudget(c),
    );
  }

  Future<void> editPeriod() async {
    final result = await showDialog<PeriodDraft>(
      context: context,
      builder: (ctx) => PeriodEditor(
        rolling: finance.rollingBalance,
        days: finance.balanceDays,
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      finance.rollingBalance = result.rolling;
      finance.balanceDays = result.days;
    });
  }

  bool csvBusy = false;
  Future<void> showCsvPreview(String name, String content) async {
    final rows = parseFinanceImport(content);
    if (rows.isEmpty) {
      notice('Die Datei enthält keine Buchungen.');
      return;
    }
    final result = await showDialog<CsvApplyResult>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) =>
          CsvImportPreview(finance: finance, rows: rows, filename: name),
    );
    if (!mounted || result == null) return;
    setState(() {});
    notice(
      '${result.added} hinzugefügt, ${result.replaced} ersetzt, ${result.categories} neue Kategorien (Demo).',
    );
  }

  Future<void> importCsv({bool sample = false}) async {
    if (csvBusy) return;
    setState(() => csvBusy = true);
    try {
      if (sample) {
        final date = dayOnly(DateTime.now());
        final existingToday = bookings.where((b) => b.date == date);
        final existing = existingToday.isEmpty ? null : existingToday.first;
        final sampleText = financeCsvExample(date);
        final cleanDate = DateTime(date.year, date.month - 1, 28);
        final cleanRow =
            '${_csvLine(['', csvDate(cleanDate), 'Essen', '-8.90', 'EUR', 'Bar', 'CSV-Test: zusätzlicher Einkauf'])}\r\n';
        // The extra row matches a demo booking ID, to exercise both modes.
        final collision = existing == null
            ? ''
            : '${_csvLine([existing.id, csvDate(existing.date), _csvProtect(finance.categoryById(existing.categoryId).name), _csvAmount(existing.cents + 100), 'EUR', existing.channel, 'CSV-Test: geänderter Betrag'])}\r\n';
        await showCsvPreview(
          'Demo-Import.csv',
          '$sampleText$cleanRow$collision',
        );
      } else {
        final file = await FilePicker.pickFile(
          dialogTitle: 'CSV-Datei auswählen',
          type: FileType.custom,
          allowedExtensions: ['csv'],
        );
        if (file == null || !mounted) return;
        final length = await file.length();
        if (length != null && length > csvMaxBytes)
          throw const FormatException('Datei zu groß (maximal 2 MB).');
        final buffer = BytesBuilder(copy: false);
        await for (final chunk in file.readAsByteStream()) {
          if (buffer.length + chunk.length > csvMaxBytes)
            throw const FormatException('Datei zu groß (maximal 2 MB).');
          buffer.add(chunk);
        }
        if (!mounted) return;
        await showCsvPreview(file.name, utf8.decode(buffer.takeBytes()));
      }
    } on FormatException catch (e) {
      if (mounted) notice('CSV: ${e.message}');
    } catch (_) {
      if (mounted)
        notice(
          'CSV konnte nicht geöffnet werden. Dateizugriff und Format prüfen.',
        );
    } finally {
      if (mounted) setState(() => csvBusy = false);
    }
  }

  Future<void> saveCsv(String name, String content) async {
    if (csvBusy) return;
    setState(() => csvBusy = true);
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('CSV unverschlüsselt speichern?'),
          content: const Text(
            'Die Datei ist im Klartext lesbar. Bitte nur Demodaten exportieren und einen sicheren Speicherort wählen.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Speichern'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      final uri = await FilePicker.saveFile(
        fileName: name,
        bytes: Uint8List.fromList(utf8.encode(content)),
        mimeType: 'text/csv',
      );
      if (mounted && uri != null) notice('CSV-Datei gespeichert.');
    } catch (_) {
      if (mounted) notice('CSV konnte nicht gespeichert werden.');
    } finally {
      if (mounted) setState(() => csvBusy = false);
    }
  }

  List<Widget> csvActions() => [
    heading('CSV – Import / Export'),
    hint(
      'Nur EUR · UTF-8 · Semikolon · Importvorschau vor Übernahme. CSV-Dateien sind unverschlüsselt.',
    ),
    gap(),
    OutlinedButton.icon(
      onPressed: csvBusy ? null : () => importCsv(),
      icon: const Icon(Icons.file_upload_outlined),
      label: const Text('CSV importieren'),
    ),
    OutlinedButton.icon(
      onPressed: csvBusy
          ? null
          : () => saveCsv(
              'achtplus-${month.year}.csv',
              exportFinanceCsv(
                finance,
                bookings.where((b) => b.date.year == month.year),
              ),
            ),
      icon: const Icon(Icons.file_download_outlined),
      label: Text('CSV exportieren · ${month.year}'),
    ),
    OutlinedButton(
      onPressed: csvBusy
          ? null
          : () => saveCsv(
              'achtplus-alle-buchungen.csv',
              exportFinanceCsv(finance, bookings),
            ),
      child: const Text('Alle Buchungen exportieren'),
    ),
    OutlinedButton(
      onPressed: csvBusy
          ? null
          : () => saveCsv('achtplus-vorlage.csv', financeCsvTemplate()),
      child: const Text('Leere CSV-Vorlage speichern'),
    ),
    OutlinedButton(
      onPressed: csvBusy ? null : () => importCsv(sample: true),
      child: const Text('Demo-Import ausprobieren'),
    ),
    ExpansionTile(
      title: const Text('CSV-Format und Regeln'),
      children: [
        SelectableText(csvHeader.join(';')),
        gap(6),
        const SelectableText('B001;2026-12-01;Essen;-12.50;EUR;Bar;Supermarkt'),
        gap(6),
        hint(
          'ID darf leer bleiben. Datum JJJJ-MM-TT, Betrag mit Vorzeichen (Minus = Ausgabe), maximal zwei Dezimalstellen. Bar oder Digital. Text mit Semikolon/Zeilenumbruch in Anführungszeichen; doppelte Anführungszeichen verdoppeln. Maximal 5.000 Datensätze und 2 MB. Unbekannte Kategorien und Konflikte einzeln bestätigen.',
        ),
        gap(6),
        hint(
          'Ersetzen: eindeutige ID hat Vorrang. Ohne ID nur bei genau einer Buchung für Datum/Kategorie. Mehrere Kandidaten werden gesperrt. Kein Löschen ganzer Tage. Für historische Durchschnittswerte bleibt die bekannte Datenabdeckung unverändert.',
        ),
        gap(6),
        TextButton(
          onPressed: () async {
            await Clipboard.setData(
              ClipboardData(
                text: financeCsvTemplate().replaceFirst('\uFEFF', ''),
              ),
            );
            if (mounted) notice('CSV-Kopfzeile kopiert.');
          },
          child: const Text('Kopfzeile kopieren'),
        ),
      ],
    ),
  ];
  List<Widget> annualBody() {
    final list = bookings.where((b) => b.date.year == month.year);
    return [
      panel(
        Row(
          children: [
            IconButton(
              onPressed: () => moveMonth(-12),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${month.year}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: () => moveMonth(12),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
      gap(),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            metric('Jahresbewegung', sum(list), color: green),
            gap(),
            Row(
              children: [
                Expanded(
                  child: metric(
                    'Einnahmen',
                    sum(list.where((b) => b.cents > 0)),
                  ),
                ),
                Expanded(
                  child: metric(
                    'Abflüsse',
                    -sum(list.where((b) => b.cents < 0)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      heading('Monate'),
      ...List.generate(12, (i) {
        final v = sum(list.where((b) => b.date.month == i + 1));
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(months[i]),
          trailing: Text(
            money(v),
            style: TextStyle(color: v < 0 ? red : green),
          ),
          onTap: () {
            setState(() => month = DateTime(month.year, i + 1));
            open(Page.month);
          },
        );
      }),
      gap(),
      ...csvActions(),
    ];
  }

  List<Widget> cryptoBody() => [
    DropdownButtonFormField<String>(
      initialValue: asset,
      decoration: const InputDecoration(labelText: 'Asset'),
      items: finance.assets
          .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
          .toList(),
      onChanged: (v) => setState(() => asset = v!),
    ),
    gap(),
    panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          hint(
            'Bestand · ${finance.assets.firstWhere((a) => a.id == asset).name}',
          ),
          const Text(
            '—',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          hint('Noch keine Kurs-API oder echte Bestandsdaten'),
        ],
      ),
    ),
    gap(),
    panel(
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transaktionshistorie',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Datum · Typ · Menge · EUR-Wert · Gebühren · Beleg',
            style: TextStyle(color: muted),
          ),
        ],
      ),
    ),
    gap(),
    const OutlinedButton(
      onPressed: null,
      child: Text('Kauf / Verkauf erfassen'),
    ),
    const OutlinedButton(
      onPressed: null,
      child: Text('CSV für Steuer-Tools exportieren'),
    ),
    hint(
      'Platzhalter: Transaktionsmodell, Steuerlogik und CSV-Formate folgen.',
    ),
  ];
  Widget planRow(String name, int a, int t, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          flex: 5,
          child: Text(
            name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            money(a),
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            money(t),
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 11, color: muted),
          ),
        ),
      ],
    ),
  );
  List<Widget> planBody() {
    final a = planSum('Einkommen', false),
        t = planSum('Einkommen', true),
        ea = expensePlan(false),
        et = expensePlan(true);
    return [
      hint('Monatliche Planwerte · fiktive Beispiele, getrennt von Buchungen'),
      gap(),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: metric('Einkommen IST', a, color: green)),
                Expanded(child: metric('Ausgaben IST', ea, color: red)),
              ],
            ),
            gap(),
            metric(
              'Frei nach Sparrate',
              a - ea - planSum('Sparsumme', false),
              color: green,
            ),
            gap(),
            const Divider(),
            planRow('Einkommen', a, t),
            planRow('Ausgaben', ea, et),
            planRow(
              'Sparrate',
              planSum('Sparsumme', false),
              planSum('Sparsumme', true),
            ),
          ],
        ),
      ),
      heading('Buchungskategorien'),
      hint('Gemeinsame Referenzwerte aus der Bilanz · antippen zum Bearbeiten'),
      ...finance.activeCategories.map(budgetRow),
      heading('IST / SOLL · Kategorien'),
      Row(
        children: [
          const Expanded(
            flex: 5,
            child: Text(
              'Position',
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ),
          const Expanded(
            flex: 3,
            child: Text(
              'IST',
              textAlign: TextAlign.end,
              style: TextStyle(color: green, fontSize: 11),
            ),
          ),
          const Expanded(
            flex: 3,
            child: Text(
              'SOLL',
              textAlign: TextAlign.end,
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ),
          const SizedBox(width: 24),
        ],
      ),
      gap(5),
      ...plan.entries.map(
        (e) => Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: panel(
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 10),
              childrenPadding: const EdgeInsets.symmetric(horizontal: 10),
              shape: const Border(),
              collapsedShape: const Border(),
              title: planRow(
                e.key,
                planSum(e.key, false),
                planSum(e.key, true),
                bold: true,
              ),
              children: e.value
                  .map((p) => planRow(p.name, p.actual, p.target))
                  .toList(),
            ),
            padding: EdgeInsets.zero,
          ),
        ),
      ),
      heading('Ausgabenstruktur'),
      ...plan.keys
          .where(
            (k) => ![
              'Einkommen',
              'Sparsumme',
              'Schulden',
              'Vermögensaufteilung',
            ].contains(k),
          )
          .map(
            (k) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(k, style: const TextStyle(fontSize: 12)),
                      ),
                      Text(
                        money(planSum(k, false)),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  gap(5),
                  LinearProgressIndicator(
                    value: ea == 0 ? 0 : planSum(k, false) / ea,
                    color: gold,
                    backgroundColor: surface,
                  ),
                ],
              ),
            ),
          ),
    ];
  }

  Future<void> editMemo({Memo? memo, DateTime? date}) async {
    String draft = memo?.text ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(memo == null ? 'Neuer Notizzettel' : 'Notiz bearbeiten'),
        content: TextFormField(
          initialValue: draft,
          autofocus: true,
          maxLines: 4,
          onChanged: (s) => draft = s,
          decoration: const InputDecoration(hintText: 'Nur Testnotizen'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, draft),
            child: const Text('Übernehmen'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (memo != null) {
        if (result.trim().isEmpty) {
          memos.remove(memo);
        } else {
          memo.text = result.trim();
        }
      } else if (result.trim().isNotEmpty) {
        memos.add(
          Memo(nextId++, result.trim(), date ?? dayOnly(DateTime.now())),
        );
      }
    });
  }

  Widget memoCard(Memo m) => panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => editMemo(memo: m),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text(
              m.text,
              style: TextStyle(
                fontSize: 15,
                decoration: m.done ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ),
        Row(
          children: [
            Checkbox(
              value: m.done,
              onChanged: (v) => setState(() => m.done = v!),
            ),
            Expanded(child: hint(dateLabel(m.date))),
            IconButton(
              tooltip: 'Datum verschieben',
              onPressed: () async {
                final d = await chooseDate(m.date);
                if (d != null && mounted) setState(() => m.date = d);
              },
              icon: const Icon(Icons.event_available_outlined, color: blue),
            ),
            IconButton(
              tooltip: 'Notiz löschen',
              onPressed: () => setState(() => memos.remove(m)),
              icon: const Icon(Icons.delete_outline, color: muted),
            ),
          ],
        ),
      ],
    ),
  );
  List<Widget> calendarBody() {
    final first = DateTime(month.year, month.month);
    final offset = first.weekday - 1;
    final count = DateTime(month.year, month.month + 1, 0).day;
    final selectedNotes = memos.where((n) => n.date == selected);
    return [
      monthBar(),
      gap(),
      panel(
        Column(
          children: [
            Row(
              children: [
                'Mo',
                'Di',
                'Mi',
                'Do',
                'Fr',
                'Sa',
                'So',
              ].map((s) => Expanded(child: Center(child: hint(s)))).toList(),
            ),
            gap(),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 3,
                crossAxisSpacing: 3,
              ),
              itemCount: offset + count,
              itemBuilder: (ctx, i) {
                if (i < offset) return const SizedBox();
                final d = DateTime(month.year, month.month, i - offset + 1);
                final has = memos.any((n) => n.date == d);
                return InkWell(
                  onTap: () => setState(() => selected = d),
                  borderRadius: BorderRadius.circular(7),
                  child: Container(
                    decoration: BoxDecoration(
                      color: d == selected ? blue.withValues(alpha: .22) : bg,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${d.day}',
                          style: TextStyle(color: d == selected ? blue : null),
                        ),
                        if (has) const Icon(Icons.circle, size: 5, color: gold),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      heading(dateLabel(selected)),
      ...selectedNotes.map(memoCard).expand((w) => [w, gap(7)]),
      FilledButton.icon(
        onPressed: () => editMemo(date: selected),
        icon: const Icon(Icons.add),
        label: const Text('Notiz für diesen Tag'),
      ),
    ];
  }

  List<Widget> weekBody() {
    final today = dayOnly(DateTime.now());
    final start = shiftDay(today, -7), end = shiftDay(today, 7);
    final filtered =
        memos
            .where(
              (m) => switch (noteFilter) {
                0 => m.date.isBefore(today) && !m.date.isBefore(start),
                1 => !m.date.isAfter(today) && (!m.done || m.date == today),
                _ => m.date.isAfter(today) && !m.date.isAfter(end),
              },
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return [
      SegmentedButton<int>(
        segments: const [
          ButtonSegment(value: 0, label: Text('−7T')),
          ButtonSegment(value: 1, label: Text('Heute')),
          ButtonSegment(value: 2, label: Text('+7T')),
        ],
        selected: {noteFilter},
        onSelectionChanged: (v) => setState(() => noteFilter = v.first),
      ),
      gap(),
      hint(
        noteFilter == 1
            ? 'Heute und offene frühere Notizen'
            : noteFilter == 0
            ? 'Vergangene 7 Tage (ohne heute)'
            : 'Kommende 7 Tage',
      ),
      gap(),
      if (filtered.isEmpty)
        panel(const Text('Keine Notizen in dieser Ansicht.')),
      ...filtered.map(memoCard).expand((w) => [w, gap(8)]),
      FilledButton.icon(
        onPressed: () => editMemo(
          date: noteFilter == 2
              ? shiftDay(today, 1)
              : noteFilter == 0
              ? shiftDay(today, -1)
              : today,
        ),
        icon: const Icon(Icons.add),
        label: const Text('Neuer Notizzettel'),
      ),
      OutlinedButton(
        onPressed: () => open(Page.calendar),
        child: const Text('Jahreskalender öffnen'),
      ),
    ];
  }

  List<Widget> routineBody() => [
    hint(
      'Wiederkehrende persönliche Aufgaben · Demo ohne automatische Terminberechnung',
    ),
    gap(),
    ...routines.map(
      (r) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: panel(
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(r.name),
            subtitle: Text(r.rhythm),
            value: r.done,
            onChanged: (v) => setState(() => r.done = v!),
          ),
        ),
      ),
    ),
    OutlinedButton(
      onPressed: () =>
          notice('Routine-Editor ist für eine spätere Version vorgesehen.'),
      child: const Text('Routine hinzufügen'),
    ),
  ];
  List<Widget> docsBody() => [
    hint('Ordnerstruktur · keine echten Dateien eingebunden'),
    heading('Schnellzugriff'),
    panel(
      const ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.description_outlined, color: blue),
        title: Text('Lebenslauf'),
        subtitle: Text('Aktuelle Version · Platzhalter'),
      ),
    ),
    gap(),
    panel(
      const ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.folder_copy_outlined, color: gold),
        title: Text('Wohnungsmappe'),
        subtitle: Text('Aktuelle Version · Platzhalter'),
      ),
    ),
    heading('Ordner'),
    ...[
      'Beruf',
      'Wohnen',
      'Finanzen / Belege',
      'Persönlich',
      'Archiv / Versionen',
    ].map(
      (s) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: panel(
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.folder_outlined, color: gold),
            title: Text(s),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => notice('$s: Dateiverwaltung noch nicht angebunden.'),
          ),
        ),
      ),
    ),
  ];
  void decide(int i, bool yes) =>
      setState(() => decisions[i] = yes ? 'Entwurf (Demo)' : 'Abgelehnt');
  Future<void> editSource() async {
    String value = '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quelle ergänzen (Demo)'),
        content: TextField(
          onChanged: (v) => value = v,
          decoration: const InputDecoration(
            labelText: 'Portal oder URL',
            hintText: 'https://…',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, value.trim()),
            child: const Text('Übernehmen'),
          ),
        ],
      ),
    );
    if (mounted && result != null && result.isNotEmpty)
      setState(() => sources[assistantType]!.add(result));
  }

  List<Widget> assistantBody() {
    final available = List.generate(offers.length, (i) => i)
        .where(
          (i) => offers[i].type == assistantType && !decisions.containsKey(i),
        )
        .toList();
    final queue = decisions.entries.where(
      (e) => offers[e.key].type == assistantType && e.value != 'Abgelehnt',
    );
    return [
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'Job', label: Text('Beruf')),
          ButtonSegment(value: 'Wohnung', label: Text('Wohnen')),
        ],
        selected: {assistantType},
        onSelectionChanged: (s) => setState(() => assistantType = s.first),
      ),
      gap(),
      hint('Fiktive Angebote · links Nein, rechts Ja · kein Versand'),
      gap(),
      if (available.isNotEmpty) ...[
        GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() > 100) decide(available.first, v > 0);
          },
          child: panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  assistantType == 'Job'
                      ? Icons.work_outline
                      : Icons.house_outlined,
                  color: violet,
                  size: 42,
                ),
                gap(),
                Text(
                  offers[available.first].title,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  offers[available.first].subtitle,
                  style: const TextStyle(color: muted),
                ),
                gap(),
                Text(offers[available.first].details),
                gap(),
                hint('Nach links oder rechts wischen'),
              ],
            ),
          ),
        ),
        gap(),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => decide(available.first, false),
                icon: const Icon(Icons.close, color: red),
                label: const Text('Nein'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => decide(available.first, true),
                icon: const Icon(Icons.check),
                label: const Text('Ja'),
              ),
            ),
          ],
        ),
      ] else
        panel(const Text('Alle Beispielangebote gesichtet.')),
      heading('Bewerbungen zur Freigabe'),
      if (queue.isEmpty) hint('Noch keine Entwürfe.'),
      ...queue.map(
        (e) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offers[e.key].title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                hint(e.value),
                if (e.value == 'Entwurf (Demo)')
                  OutlinedButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Freigabe-Ansicht'),
                        content: const Text(
                          'Später: Empfänger, Anschreiben, Lebenslauf und Anhänge kontrollieren. Hier wird nichts versendet.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Schließen'),
                          ),
                          FilledButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(
                                () => decisions[e.key] =
                                    'Freigabe simuliert – nicht versendet',
                              );
                            },
                            child: const Text('Freigabe simulieren'),
                          ),
                        ],
                      ),
                    ),
                    child: const Text('Entwurf prüfen'),
                  ),
              ],
            ),
          ),
        ),
      ),
      heading('Suchquellen'),
      ...sources[assistantType]!.map(
        (s) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.link, color: muted),
          title: Text(s),
          subtitle: const Text('Nicht verbunden'),
        ),
      ),
      OutlinedButton.icon(
        onPressed: editSource,
        icon: const Icon(Icons.add),
        label: const Text('Quelle ergänzen'),
      ),
      hint(
        'Zugangsdaten werden noch nicht unterstützt. Automatische Verarbeitung erfordert erlaubte Schnittstellen und sichere Anbindung.',
      ),
    ];
  }

  List<Widget> settingsBody() => [
    heading('Darstellung'),
    panel(
      const ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Smartphone-Ansicht'),
        subtitle: Text('Maximal 400 logische Pixel · dunkler Außenrand'),
      ),
    ),
    heading('Währung'),
    panel(
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(finance.baseCurrency),
        subtitle: const Text('Basiswährung · Wechselkurse folgen später'),
      ),
    ),
    heading('Datensicherung – geplante Modi'),
    RadioGroup<String>(
      groupValue: sync,
      onChanged: (v) {
        if (v != null) setState(() => sync = v);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: ['Offline', 'Upload', 'Download', 'Beidseitig']
            .map(
              (s) => RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                value: s,
                title: Text(s),
                subtitle: Text(switch (s) {
                  'Offline' => 'Nur lokal',
                  'Upload' => 'Lokal → Dropbox (Backup)',
                  'Download' => 'Dropbox → lokal',
                  _ => 'Handy ↔ Laptop über Dropbox',
                }),
              ),
            )
            .toList(),
      ),
    ),
    hint('Nur Auswahlvorschau. Kein Upload oder Download implementiert.'),
    heading('Sicherheit'),
    panel(
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.lock_outline, color: gold),
            title: Text('App-Sperre'),
            subtitle: Text('Noch nicht implementiert'),
          ),
          Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.shield_outlined, color: gold),
            title: Text('Verschlüsselung'),
            subtitle: Text(
              'Noch nicht implementiert – keine echten Daten eingeben',
            ),
          ),
        ],
      ),
    ),
    heading('Assistent'),
    DropdownButtonFormField<String>(
      initialValue: assistantMode,
      decoration: const InputDecoration(labelText: 'Geplanter Freigabemodus'),
      items: [
        'Mit Freigabe',
        'Automatischer Versand (später)',
      ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: (v) => setState(() => assistantMode = v!),
    ),
    gap(),
    hint('Die Auswahl aktiviert keine Automatisierung.'),
    heading('Version 0.2.3 · Build 5'),
    hint(
      'Interface-Prototyp. Alles nur im Arbeitsspeicher; beim Neustart werden Änderungen verworfen.',
    ),
  ];
  List<Widget> moduleSettingsBody() => [
    ModuleEditor(
      key: ValueKey(settingsModule),
      preferences: finance.modules[settingsModule]!,
      onSaved: (title, subtitle) => setState(() {
        final pref = finance.modules[settingsModule]!;
        pref.title = title;
        pref.subtitle = subtitle;
      }),
    ),
    if (settingsModule == Page.balance) ...[
      heading('Buchungskategorien'),
      hint(
        'Namen und Farben gelten in allen Finanzansichten. Archivieren erhält die historischen Buchungen.',
      ),
      gap(),
      ...finance.categories
          .map(
            (c) => panel(
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.circle, color: c.color),
                title: Text(c.name),
                subtitle: Text(c.archived ? 'Archiviert' : 'Aktiv'),
                onTap: () => editCategory(c),
                trailing: IconButton(
                  tooltip: c.archived
                      ? 'Kategorie aktivieren'
                      : 'Kategorie archivieren',
                  icon: Icon(
                    c.archived
                        ? Icons.unarchive_outlined
                        : Icons.archive_outlined,
                  ),
                  onPressed: () {
                    if (!finance.setArchived(c, !c.archived)) {
                      notice('Mindestens eine aktive Kategorie erforderlich.');
                      return;
                    }
                    setState(() {
                      if (finance.categoryById(category).archived) {
                        category = finance.activeCategories.first.id;
                      }
                    });
                  },
                ),
              ),
            ),
          )
          .expand((w) => [w, gap(7)]),
      OutlinedButton.icon(
        onPressed: () => editCategory(),
        icon: const Icon(Icons.add),
        label: const Text('Kategorie hinzufügen'),
      ),
      heading('Zeitraum und Referenzen'),
      panel(
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Ausgabenzeitraum'),
          subtitle: Text(
            finance.rollingBalance
                ? 'Letzte ${finance.balanceDays} Tage'
                : 'Kalendermonat',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: editPeriod,
        ),
      ),
      ...finance.activeCategories.map(budgetRow),
      heading('Bankimport (geplant)'),
      const ListTile(
        enabled: false,
        leading: Icon(Icons.account_balance_outlined),
        title: Text('Bankdaten automatisch erfassen'),
        subtitle: Text('Noch keine Bankverbindung oder KI-Anbindung aktiv.'),
      ),
    ],
    if (settingsModule == Page.annual) ...[...csvActions()],
    if (settingsModule == Page.crypto) ...[
      heading('Geplant'),
      hint(
        'Erweiterter Asset-Katalog, eigene Assets, Sichtbarkeit und Kurse folgen separat.',
      ),
    ],
    if (settingsModule == Page.plan) ...[
      heading('Buchungskategorien'),
      ...finance.activeCategories.map(budgetRow),
      hint(
        'Referenzwerte gelten gemeinsam mit der Bilanz. Weitere Diagramme folgen separat.',
      ),
    ],
    gap(),
    OutlinedButton.icon(
      onPressed: () => open(Page.settings),
      icon: const Icon(Icons.settings_outlined),
      label: const Text('Allgemeine Einstellungen'),
    ),
    hint('Alpha: Änderungen gelten nur bis zum Neustart.'),
  ];

  Future<void> editCategory([FinanceCategory? existing]) async {
    final result = await showDialog<CategoryDraft>(
      context: context,
      builder: (ctx) => CategoryEditor(
        existing: existing,
        isNameAvailable: (name) =>
            finance.nameAvailable(name, exceptId: existing?.id),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (existing == null) {
        finance.addCategory(result.name, result.color);
      } else {
        existing.name = result.name;
        existing.color = result.color;
      }
    });
  }
}
