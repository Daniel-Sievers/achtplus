part of '../main.dart';

const demoPlan = <String, List<PlanItem>>{
  'Einkommen': [
    PlanItem('Angestelltentätigkeit', 235000, 250000),
    PlanItem('Sonstiges', 10000, 0),
  ],
  'Wohnen': [
    PlanItem('Miete', 62000, 60000, categoryId: 'general'),
    PlanItem('Strom / Internet', 6500, 6000, categoryId: 'general'),
  ],
  'Lebensmittel / Gesundheit': [
    PlanItem('Essen', 34000, 30000, categoryId: 'food'),
    PlanItem('Gesundheit', 1500, 2000, categoryId: 'general'),
  ],
  'Mobilität': [PlanItem('ÖPNV', 6300, 6300, categoryId: 'general')],
  'Versicherung / Berufliches': [
    PlanItem('Versicherungen', 1600, 1600, categoryId: 'general'),
  ],
  'Abos / Verträge': [
    PlanItem('Abonnements', 4300, 3000, categoryId: 'general'),
  ],
  'Variable Kosten': [PlanItem('Freizeit', 8000, 6000, categoryId: 'luxury')],
  'Sparsumme': [PlanItem('Investitionen', 10000, 20000, categoryId: 'invest')],
  'Schulden': [PlanItem('Offener Kreditbestand', 50000, 0)],
  'Vermögensaufteilung': [
    PlanItem('Liquidität', 240000, 300000),
    PlanItem('Investitionen', 750000, 1000000),
  ],
};

/// Deterministic fictional history relative to the device date. All past dates
/// are genuine calendar dates; the current month has no future bookings.
void seedDemoBookings(FinanceState finance, DateTime today) {
  final now = dayOnly(today);
  finance.coverageStart = DateTime(now.year, now.month - 24);
  for (var offset = 24; offset >= 0; offset--) {
    final m = DateTime(now.year, now.month - offset);
    void add(int day, int cents, String category, String channel, String memo) {
      final date = DateTime(m.year, m.month, day);
      if (date.isAfter(now)) return;
      finance.addBooking(date, cents, category, channel, 'Demo: $memo');
    }

    final variation = (offset % 5) * 170;
    add(1, 235000 + variation * 10, 'general', 'Digital', 'Gehalt');
    add(1, -62000, 'general', 'Digital', 'Miete');
    add(2, -6800, 'general', 'Digital', 'Verkehr');
    add(3, -4380 - variation, 'food', 'Digital', 'Supermarkt');
    add(5, -1790, 'luxury', 'Bar', 'Café');
    add(6, -14500, 'invest', 'Digital', 'Sparrate');
    add(8, -6350 - variation, 'food', 'Digital', 'Wocheneinkauf');
    add(10, -5900, 'general', 'Digital', 'Internet');
    add(12, -3850, 'food', 'Bar', 'Markt');
    add(14, -2200 - variation, 'luxury', 'Digital', 'Kino');
    add(16, -7100 - variation, 'food', 'Digital', 'Lebensmittel');
    add(19, -2100, 'general', 'Digital', 'Haushalt');
    add(21, -4950, 'food', 'Bar', 'Einkauf');
    add(23, -1500, 'luxury', 'Bar', 'Buch');
    add(25, -6800 - variation, 'food', 'Digital', 'Supermarkt');
    add(27, -4500, 'invest', 'Digital', 'Zusatzsparrate');
  }
  finance.addBooking(now, -1250, 'food', 'Bar', 'Demo: Bäckerei');
  finance.addBooking(now, -890, 'luxury', 'Digital', 'Demo: Kaffee');
  if (now.day < 6) {
    finance.addBooking(now, -4500, 'invest', 'Digital', 'Demo: Sparbetrag');
  }
}
