part of '../main.dart';

// A period uses inclusive local calendar dates, avoiding DST-hour arithmetic.
class FinancePeriod {
  final DateTime start, end;
  const FinancePeriod(this.start, this.end);
  bool contains(DateTime date) =>
      !dayOnly(date).isBefore(start) && !dayOnly(date).isAfter(end);
}

FinancePeriod balancePeriod(
  DateTime month,
  DateTime today, {
  required bool rolling,
  required int days,
}) {
  final now = dayOnly(today);
  return rolling
      ? FinancePeriod(shiftDay(now, 1 - days), now)
      : FinancePeriod(
          DateTime(month.year, month.month),
          DateTime(month.year, month.month + 1, 0),
        );
}

int expenseTotal(
  Iterable<Booking> bookings,
  String categoryId,
  FinancePeriod period,
) => bookings
    .where(
      (b) =>
          b.categoryId == categoryId && b.cents < 0 && period.contains(b.date),
    )
    .fold<int>(0, (total, b) => total - b.cents);

// Reference averages use known complete months only. A covered month with no
// transactions counts as zero, but months before coverage do not.
class BudgetReference {
  final int? cents;
  final int coveredMonths;
  const BudgetReference(this.cents, this.coveredMonths);
}

BudgetReference categoryReference(
  FinanceState finance,
  FinanceCategory category,
  FinancePeriod period,
  DateTime today, {
  required bool rolling,
  required int days,
}) {
  int? monthly = category.referenceCents;
  var covered = 0;
  if (category.useAverage) {
    final anchor = period.end.isBefore(today) ? period.end : today;
    final end = DateTime(anchor.year, anchor.month);
    final coverage = finance.coverageStart;
    var total = 0;
    for (var i = 1; i <= category.averageMonths; i++) {
      final start = DateTime(end.year, end.month - i);
      if (coverage == null ||
          start.isBefore(coverage) ||
          (category.createdOn != null && start.isBefore(category.createdOn!)))
        continue;
      total += expenseTotal(
        finance.bookings,
        category.id,
        FinancePeriod(start, DateTime(start.year, start.month + 1, 0)),
      );
      covered++;
    }
    monthly = covered == 0 ? null : (total + covered ~/ 2) ~/ covered;
  }
  if (monthly == null || monthly == 0) return BudgetReference(null, covered);
  final scaled = rolling ? (monthly * days + 15) ~/ 30 : monthly;
  return BudgetReference(scaled > 0 ? scaled : null, covered);
}

// Exact cents for calculator operations, including intermediate negative values.
// Multiplication and division round to the nearest cent, ties away from zero.
int? signedCents(String input) {
  final negative = input.startsWith('-');
  var unsigned = negative ? input.substring(1) : input;
  if (unsigned.endsWith(',') || unsigned.endsWith('.')) unsigned += '0';
  final n = parseCents(unsigned);
  return n == null ? null : (negative ? -n : n);
}

String centsInput(int cents) =>
    '${cents < 0 ? '-' : ''}${cents.abs() ~/ 100},${(cents.abs() % 100).toString().padLeft(2, '0')}';

class BookingCalculator {
  String entry;
  int? left;
  String? operation;
  bool fresh = false;
  String? error;
  BookingCalculator([this.entry = '']);
  static const maxCents = 99999999999;
  static BigInt rounded(BigInt n, BigInt d) {
    final negative = n.isNegative != d.isNegative;
    final a = n.abs(), b = d.abs();
    final q = (a * BigInt.from(2) + b) ~/ (b * BigInt.from(2));
    return negative ? -q : q;
  }

  bool evaluate() {
    if (error != null) return false;
    if (left == null || operation == null) return signedCents(entry) != null;
    if (fresh) {
      error = 'Zweiten Betrag eingeben.';
      return false;
    }
    final right = signedCents(entry);
    if (right == null) {
      error = 'Ungültiger Betrag.';
      return false;
    }
    final a = BigInt.from(left!), b = BigInt.from(right);
    if (operation == '÷' && b == BigInt.zero) {
      error = 'Division durch null.';
      return false;
    }
    final result = switch (operation) {
      '+' => a + b,
      '−' => a - b,
      '×' => rounded(a * b, BigInt.from(100)),
      '÷' => rounded(a * BigInt.from(100), b),
      _ => b,
    };
    if (result.abs() > BigInt.from(maxCents)) {
      error = 'Betrag zu groß.';
      return false;
    }
    entry = centsInput(result.toInt());
    left = null;
    operation = null;
    fresh = true;
    return true;
  }

  void press(String key) {
    error = null;
    if (key == 'C') {
      entry = '';
      left = null;
      operation = null;
      fresh = false;
      return;
    }
    if (key == '⌫') {
      entry = fresh
          ? ''
          : (entry.isEmpty ? '' : entry.substring(0, entry.length - 1));
      fresh = false;
      return;
    }
    if (key == '=') {
      evaluate();
      return;
    }
    if (['+', '−', '×', '÷'].contains(key)) {
      if (left != null && fresh) {
        operation = key;
        return;
      }
      if (left != null && !evaluate()) return;
      final value = signedCents(entry);
      if (value == null) {
        error = 'Zuerst einen Betrag eingeben.';
        return;
      }
      left = value;
      operation = key;
      fresh = true;
      return;
    }
    final base = fresh ? '' : entry;
    final candidate = key == ',' && base.isEmpty ? '0,' : '$base$key';
    if (RegExp(r'^-?\d{1,9}([,.]\d{0,2})?$').hasMatch(candidate)) {
      entry = candidate;
      fresh = false;
    }
  }

  int? review() {
    if (entry.endsWith(',') || entry.endsWith('.')) entry += '0';
    if (!evaluate()) {
      error ??= 'Bitte einen gültigen Betrag eingeben.';
      return null;
    }
    final value = signedCents(entry);
    if (value == null || value <= 0) {
      error = 'Bitte einen positiven Betrag eingeben.';
      return null;
    }
    return value;
  }
}
