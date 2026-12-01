part of '../main.dart';

enum Page {
  home,
  balance,
  annual,
  crypto,
  plan,
  calendar,
  week,
  routines,
  docs,
  assistant,
  settings,
  day,
  month,
  moduleSettings,
  dayOverview,
  categoryDetail,
  amountEntry,
}

const titles = {
  Page.home: '8+1',
  Page.balance: 'Bilanz',
  Page.annual: 'Jahresbilanz',
  Page.crypto: 'K-Bilanz',
  Page.plan: 'EK / AG',
  Page.calendar: 'Jahresnotizen',
  Page.week: '7T-Notizen',
  Page.routines: 'Routinen',
  Page.docs: 'Dokumente',
  Page.assistant: 'Assistent',
  Page.settings: 'Einstellungen',
  Page.day: 'Buchung hinzufügen',
  Page.month: 'Monatsdetails',
  Page.moduleSettings: 'Moduleinstellungen',
  Page.dayOverview: 'Tagesübersicht',
  Page.categoryDetail: 'Kategorie',
  Page.amountEntry: 'Betrag eingeben',
};

class Booking {
  final String id, categoryId, channel, memo, currency;
  final DateTime date;
  final int cents;
  const Booking({
    required this.id,
    required this.date,
    required this.cents,
    required this.categoryId,
    required this.channel,
    required this.memo,
    this.currency = 'EUR',
  });
}

class FinanceCategory {
  final String id;
  String name;
  Color color;
  bool archived;
  int referenceCents;
  bool useAverage = false;
  int averageMonths = 12;
  DateTime? createdOn;
  FinanceCategory(
    this.id,
    this.name,
    this.color,
    this.referenceCents, {
    this.archived = false,
  });
}

class ModulePreferences {
  String title, subtitle;
  final Color accent;
  ModulePreferences(this.title, this.subtitle, this.accent);
}

class AssetDefinition {
  final String id, name, group, unit;
  final int decimals;
  const AssetDefinition(
    this.id,
    this.name,
    this.group,
    this.unit,
    this.decimals,
  );
}

/// Shared in-memory data. No persistence or network in this alpha.
class FinanceState {
  final bookings = <Booking>[];
  final plan = demoPlan;
  final String baseCurrency = 'EUR';
  bool rollingBalance = false;
  int balanceDays = 30;
  DateTime? coverageStart;
  final categories = <FinanceCategory>[
    FinanceCategory('food', 'Essen', gold, 30000),
    FinanceCategory('general', 'Allgemein', blue, 75000),
    FinanceCategory('luxury', 'Luxus', violet, 12000),
    FinanceCategory('invest', 'Investieren', green, 20000),
  ];
  final modules = <Page, ModulePreferences>{
    Page.balance: ModulePreferences('Bilanz', 'Tägliches Protokoll', green),
    Page.annual: ModulePreferences('Jahresbilanz', 'Jahresübersicht', blue),
    Page.crypto: ModulePreferences('K-Bilanz', 'Investitionen', gold),
    Page.plan: ModulePreferences('EK / AG', 'IST / SOLL', violet),
  };
  final assets = const <AssetDefinition>[
    AssetDefinition('btc', 'Bitcoin', 'Kryptowährungen', 'BTC', 8),
    AssetDefinition('ltc', 'Litecoin', 'Kryptowährungen', 'LTC', 8),
    AssetDefinition('eth', 'Ethereum', 'Kryptowährungen', 'ETH', 18),
    AssetDefinition('fund', 'ETF / Aktien', 'Wertpapiere', 'Stück', 6),
    AssetDefinition('gold', 'Gold', 'Edelmetalle', 'Gramm', 3),
    AssetDefinition('silver', 'Silber', 'Edelmetalle', 'Gramm', 3),
  ];
  int _nextBooking = 1, _nextCategory = 1;
  Iterable<FinanceCategory> get activeCategories =>
      categories.where((c) => !c.archived);
  FinanceCategory categoryById(String id) =>
      categories.firstWhere((c) => c.id == id);
  bool nameAvailable(String name, {String? exceptId}) =>
      name.trim().isNotEmpty &&
      !categories.any(
        (c) =>
            c.id != exceptId &&
            c.name.toLowerCase() == name.trim().toLowerCase(),
      );
  FinanceCategory addCategory(String name, Color color) {
    if (!nameAvailable(name))
      throw ArgumentError('Kategoriename bereits vergeben oder leer');
    final c = FinanceCategory(
      'custom-${_nextCategory++}',
      name.trim(),
      color,
      0,
    );
    c.createdOn = dayOnly(DateTime.now());
    categories.add(c);
    return c;
  }

  bool setArchived(FinanceCategory c, bool value) {
    if (value && !c.archived && activeCategories.length <= 1) return false;
    c.archived = value;
    return true;
  }

  void addBooking(
    DateTime date,
    int cents,
    String categoryId,
    String channel,
    String memo,
  ) {
    categoryById(categoryId); // reject unknown IDs
    String id;
    do {
      id = 'booking-${_nextBooking++}';
    } while (bookings.any((b) => b.id == id));
    bookings.add(
      Booking(
        id: id,
        date: dayOnly(date),
        cents: cents,
        categoryId: categoryId,
        channel: channel,
        memo: memo,
      ),
    );
  }
}

class Memo {
  final int id;
  String text;
  DateTime date;
  bool done;
  Memo(this.id, this.text, this.date, {this.done = false});
}

class Routine {
  final String name, rhythm;
  bool done;
  Routine(this.name, this.rhythm, {this.done = false});
}

class PlanItem {
  final String name;
  final int actual, target;
  const PlanItem(this.name, this.actual, this.target);
}

class Offer {
  final String type, title, subtitle, details;
  const Offer(this.type, this.title, this.subtitle, this.details);
}
