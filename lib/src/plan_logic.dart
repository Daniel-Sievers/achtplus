part of '../main.dart';

// Plan values are monthly for flows and point-in-time for stocks.
const planSections = <String, List<String>>{
  'Einkommen': ['Einkommen'],
  'Fixkosten': [
    'Wohnen',
    'Mobilität',
    'Versicherung / Berufliches',
    'Abos / Verträge',
  ],
  'Variable Kosten': ['Lebensmittel / Gesundheit', 'Variable Kosten'],
  'Sparen / Investieren': ['Sparsumme'],
  'Schulden': ['Schulden'],
  'Vermögen': ['Vermögensaufteilung'],
};
const planExpenseSections = ['Fixkosten', 'Variable Kosten'];
const planMappedSections = [
  'Fixkosten',
  'Variable Kosten',
  'Sparen / Investieren',
];

Map<String, List<PlanItem>> newDemoPlan() => {
  for (final entry in demoPlan.entries)
    entry.key: List<PlanItem>.of(entry.value),
};

class PlanSummary {
  final int income, fixed, variable, saving;
  const PlanSummary(this.income, this.fixed, this.variable, this.saving);
  int get expenses => fixed + variable;
  int get available => income - expenses - saving;
  PlanSummary projected(int months) => PlanSummary(
    income * months,
    fixed * months,
    variable * months,
    saving * months,
  );
}

int planGroupTotal(
  Map<String, List<PlanItem>> plan,
  String group, {
  required bool target,
}) => (plan[group] ?? const <PlanItem>[]).fold<int>(
  0,
  (s, p) => s + (target ? p.target : p.actual),
);

int planSectionTotal(
  Map<String, List<PlanItem>> plan,
  String section, {
  required bool target,
}) => planSections[section]!.fold<int>(
  0,
  (s, g) => s + planGroupTotal(plan, g, target: target),
);

PlanSummary summarizePlan(
  Map<String, List<PlanItem>> plan, {
  required bool target,
}) => PlanSummary(
  planSectionTotal(plan, 'Einkommen', target: target),
  planSectionTotal(plan, 'Fixkosten', target: target),
  planSectionTotal(plan, 'Variable Kosten', target: target),
  planSectionTotal(plan, 'Sparen / Investieren', target: target),
);

// Each plan row is assigned to at most one booking category. The category
// totals are a separate comparison, never added again to the plan summary.
int? mappedPlanTarget(Map<String, List<PlanItem>> plan, String categoryId) {
  final rows = planMappedSections
      .expand((s) => planSections[s]!)
      .expand((g) => plan[g] ?? const <PlanItem>[])
      .where((p) => p.categoryId == categoryId)
      .toList();
  return rows.isEmpty ? null : rows.fold<int>(0, (s, p) => s + p.target);
}

class PlanWealth {
  final BigInt cash, investments, other, debt;
  final int unpriced;
  const PlanWealth(
    this.cash,
    this.investments,
    this.other,
    this.debt,
    this.unpriced,
  );
  BigInt get gross => cash + investments + other;
  BigInt get net => gross - debt;
}

PlanWealth planWealth(FinanceState finance, {required bool target}) {
  final rows = finance.plan['Vermögensaufteilung']!;
  // The two original rows are fixed semantic slots; edits do not rename or delete them.
  final cash = BigInt.from(target ? rows[0].target : rows[0].actual);
  final manual = BigInt.from(target ? rows[1].target : rows[1].actual);
  final other = rows
      .skip(2)
      .fold(
        BigInt.zero,
        (s, p) => s + BigInt.from(target ? p.target : p.actual),
      );
  final totals = !target && finance.linkPortfolioToPlan
      ? finance.portfolio.totals()
      : null;
  return PlanWealth(
    cash,
    totals?.knownValue ?? manual,
    other,
    BigInt.from(planSectionTotal(finance.plan, 'Schulden', target: target)),
    totals?.unpriced ?? 0,
  );
}
