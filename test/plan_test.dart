import 'package:achtplus/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Planwerte sind je FinanceState unabhängig editierbar', () {
    final a = FinanceState(), b = FinanceState();
    a.plan['Wohnen']![0] = const PlanItem(
      'Miete',
      100,
      200,
      categoryId: 'general',
    );
    expect(b.plan['Wohnen']!.first.actual, 62000);
    expect(demoPlan['Wohnen']!.first.actual, 62000);
  });
  test('Plan enthält jede Untergruppe genau einmal', () {
    final groups = planSections.values.expand((x) => x).toList();
    expect(groups.length, groups.toSet().length);
    expect(groups.toSet(), demoPlan.keys.toSet());
  });
  test('Laufende Kosten, Sparrate und Restbetrag getrennt', () {
    final f = FinanceState();
    final a = summarizePlan(f.plan, target: false),
        t = summarizePlan(f.plan, target: true);
    expect(a.income, 245000);
    expect(a.fixed, 80700);
    expect(a.variable, 43500);
    expect(a.expenses, 124200);
    expect(a.saving, 10000);
    expect(a.available, 110800);
    expect(t.expenses, 114900);
    expect(t.available, 115100);
  });
  test('Jahresprojektion betrifft nur laufende Werte', () {
    final f = FinanceState();
    final a = summarizePlan(f.plan, target: false);
    expect(a.projected(12).available, a.available * 12);
    final w = planWealth(f, target: false);
    f.annualPlan = true;
    expect(planWealth(f, target: false).net, w.net);
    expect(w.net, BigInt.from(940000));
  });
  test(
    'Zuordnung summiert Soll je Kategorie einmal und bleibt bei Umbenennung',
    () {
      final f = FinanceState();
      expect(mappedPlanTarget(f.plan, 'general'), 78900);
      expect(mappedPlanTarget(f.plan, 'food'), 30000);
      expect(mappedPlanTarget(f.plan, 'invest'), 20000);
      f.categoryById('food').name = 'Lebensmittel';
      expect(mappedPlanTarget(f.plan, 'food'), 30000);
      expect(mappedPlanTarget(f.plan, 'missing'), isNull);
      expect(summarizePlan(f.plan, target: false).expenses, 124200);
    },
  );
  test(
    'Verknüpfung ersetzt manuellen Wert und kennzeichnet fehlende Kurse',
    () {
      final f = FinanceState();
      seedDemoAssets(f.portfolio, dayOnly(DateTime.now()));
      final manual = planWealth(f, target: false),
          target = planWealth(f, target: true);
      expect(manual.investments, BigInt.from(750000));
      f.linkPortfolioToPlan = true;
      final w = planWealth(f, target: false), p = f.portfolio.totals();
      expect(w.investments, p.knownValue);
      expect(w.unpriced, 1);
      expect(w.net, manual.net - manual.investments + p.knownValue);
      expect(planWealth(f, target: true).net, target.net);
      expect(f.plan['Vermögensaufteilung']![1].actual, 750000);
    },
  );
  test(
    'Zusätzliches Vermögen und Schulden sind Bestände, keine laufenden Kosten',
    () {
      final f = FinanceState();
      f.plan['Vermögensaufteilung']!.add(
        const PlanItem('Sonstiges', 12300, 20000),
      );
      f.plan['Schulden']!.add(const PlanItem('Kredit', 5000, 0));
      final w = planWealth(f, target: false);
      expect(w.other, BigInt.from(12300));
      expect(w.debt, BigInt.from(55000));
      expect(w.net, BigInt.from(947300));
      expect(summarizePlan(f.plan, target: false).expenses, 124200);
    },
  );
  testWidgets(
    'Finanzplan ist auf 360px nutzbar und Jahresumschaltung funktioniert',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final f = FinanceState();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PlanDashboard(finance: f, onBudget: (_) async {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(money(110800)), findsOneWidget);
      await tester.tap(find.text('Jahr ×12'));
      await tester.pumpAndSettle();
      expect(f.annualPlan, isTrue);
      expect(find.text(money(110800 * 12)), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Planposition bearbeiten aktualisiert die gemeinsame Planung', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final f = FinanceState();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PlanDashboard(finance: f, onBudget: (_) async {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final section = find.byKey(const PageStorageKey('plan-Fixkosten'));
    await tester.ensureVisible(section);
    await tester.tap(section);
    await tester.pumpAndSettle();
    final edit = find.byTooltip('Position bearbeiten: Miete');
    await tester.ensureVisible(edit);
    await tester.tap(edit);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('plan-actual')), '650,00');
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    expect(f.plan['Wohnen']!.first.actual, 65000);
    expect(summarizePlan(f.plan, target: false).available, 107800);
    expect(tester.takeException(), isNull);
  });
}
