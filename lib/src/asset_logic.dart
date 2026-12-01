part of '../main.dart';

// Amounts in minor units; quantities and quotes use explicit decimal scales.
BigInt assetScale(int digits) => BigInt.from(10).pow(digits);
BigInt? parseAssetDecimal(String input, int digits) {
  if (digits < 0 || digits > 18) return null;
  final s = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,12}(\.\d{1,18})?$').hasMatch(s)) return null;
  final p = s.split('.');
  final fraction = p.length == 2 ? p[1] : '';
  if (fraction.length > digits) return null;
  return BigInt.parse(p.first) * assetScale(digits) +
      BigInt.parse(
        fraction.padRight(digits, '0').isEmpty
            ? '0'
            : fraction.padRight(digits, '0'),
      );
}

String assetDecimal(BigInt value, int digits, {bool trim = true}) {
  final scale = assetScale(digits);
  final abs = value.abs();
  var fraction = (abs % scale).toString().padLeft(digits, '0');
  if (trim) fraction = fraction.replaceFirst(RegExp(r'0+$'), '');
  if (digits == 0) fraction = '';
  return '${value.isNegative ? '-' : ''}${abs ~/ scale}${fraction.isEmpty ? '' : ',$fraction'}';
}

String assetMoney(BigInt cents) {
  final abs = cents.abs();
  final whole = (abs ~/ BigInt.from(100)).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${cents.isNegative ? '−' : ''}$whole,${(abs % BigInt.from(100)).toString().padLeft(2, '0')} €';
}

BigInt _assetRound(BigInt numerator, BigInt denominator) =>
    (numerator + denominator ~/ BigInt.two) ~/ denominator;

class AssetTemplate {
  final String id, name, group, unit, symbol;
  final int decimals;
  const AssetTemplate(
    this.id,
    this.name,
    this.group,
    this.unit,
    this.decimals, {
    this.symbol = '',
  });
}

class PortfolioAsset {
  final String id, templateId, unit, group, symbol;
  final int decimals;
  String name, location;
  bool hidden = false, included = true, archived = false;
  BigInt? quote; // EUR per unit, 8 decimals
  DateTime? quoteDate;
  PortfolioAsset({
    required this.id,
    required this.name,
    required this.group,
    required this.unit,
    required this.decimals,
    this.templateId = '',
    this.symbol = '',
    this.location = '',
  });
}

enum AssetTradeType { buy, sell }

class AssetTrade {
  final String id, assetId, venue, receipt, note;
  final DateTime date;
  final AssetTradeType type;
  final BigInt quantity, amount, fee;
  const AssetTrade({
    required this.id,
    required this.assetId,
    required this.date,
    required this.type,
    required this.quantity,
    required this.amount,
    required this.fee,
    this.venue = '',
    this.receipt = '',
    this.note = '',
  });
}

class AssetPosition {
  final BigInt quantity, cost, netInvested, realized;
  final BigInt? value;
  const AssetPosition(
    this.quantity,
    this.cost,
    this.netInvested,
    this.realized,
    this.value,
  );
  BigInt? get unrealized => value == null ? null : value! - cost;
}

class _AssetLot {
  BigInt quantity, cost;
  _AssetLot(this.quantity, this.cost);
}

class PortfolioTotals {
  final BigInt knownValue, cost, netInvested, realized;
  final int unpriced;
  const PortfolioTotals(
    this.knownValue,
    this.cost,
    this.netInvested,
    this.realized,
    this.unpriced,
  );
}

class AssetPortfolio {
  final assets = <PortfolioAsset>[];
  final trades = <AssetTrade>[];
  int _nextAsset = 1, _nextTrade = 1;
  Iterable<PortfolioAsset> get visible =>
      assets.where((a) => !a.hidden && !a.archived);
  Iterable<PortfolioAsset> get included =>
      assets.where((a) => a.included && !a.archived);
  PortfolioAsset addAsset({
    required String name,
    required String group,
    required String unit,
    required int decimals,
    String templateId = '',
    String symbol = '',
    String location = '',
  }) {
    name = name.trim();
    unit = unit.trim();
    group = group.trim();
    if (name.isEmpty ||
        name.length > 80 ||
        unit.isEmpty ||
        unit.length > 20 ||
        group.isEmpty ||
        decimals < 0 ||
        decimals > 18 ||
        assets.any((a) => a.name.toLowerCase() == name.toLowerCase())) {
      throw ArgumentError(
        'Name muss eindeutig sein; Einheit und 0–18 Nachkommastellen angeben.',
      );
    }
    final a = PortfolioAsset(
      id: 'asset-${_nextAsset++}',
      name: name,
      group: group,
      unit: unit,
      decimals: decimals,
      templateId: templateId,
      symbol: symbol.trim(),
      location: location.trim(),
    );
    assets.add(a);
    return a;
  }

  List<AssetTrade> history(PortfolioAsset a) {
    // Stable ordering for same-day trades: original entry order.
    final ordered =
        trades.asMap().entries.where((e) => e.value.assetId == a.id).toList()
          ..sort((a, b) {
            final c = a.value.date.compareTo(b.value.date);
            return c != 0 ? c : a.key.compareTo(b.key);
          });
    return ordered.map((e) => e.value).toList();
  }

  AssetPosition position(PortfolioAsset a) {
    final lots = <_AssetLot>[];
    var net = BigInt.zero, realized = BigInt.zero;
    for (final t in history(a)) {
      if (t.type == AssetTradeType.buy) {
        final cost = t.amount + t.fee;
        lots.add(_AssetLot(t.quantity, cost));
        net += cost;
      } else {
        var remaining = t.quantity, basis = BigInt.zero;
        while (remaining > BigInt.zero) {
          if (lots.isEmpty)
            throw StateError('Verkauf übersteigt den verfügbaren Bestand.');
          final lot = lots.first;
          final take = remaining < lot.quantity ? remaining : lot.quantity;
          final part = take == lot.quantity
              ? lot.cost
              : _assetRound(lot.cost * take, lot.quantity);
          lot.quantity -= take;
          lot.cost -= part;
          remaining -= take;
          basis += part;
          if (lot.quantity == BigInt.zero) lots.removeAt(0);
        }
        final proceeds = t.amount - t.fee;
        net -= proceeds;
        realized += proceeds - basis;
      }
    }
    final q = lots.fold(BigInt.zero, (s, l) => s + l.quantity);
    final cost = lots.fold(BigInt.zero, (s, l) => s + l.cost);
    final value = q == BigInt.zero
        ? BigInt.zero
        : a.quote == null
        ? null
        : _assetRound(
            q * a.quote! * BigInt.from(100),
            assetScale(a.decimals) * assetScale(8),
          );
    return AssetPosition(q, cost, net, realized, value);
  }

  AssetTrade addTrade(
    PortfolioAsset a,
    DateTime date,
    AssetTradeType type,
    BigInt quantity,
    BigInt amount,
    BigInt fee, {
    String venue = '',
    String receipt = '',
    String note = '',
  }) {
    if (!assets.contains(a) ||
        a.archived ||
        quantity <= BigInt.zero ||
        amount <= BigInt.zero ||
        fee < BigInt.zero ||
        (type == AssetTradeType.sell && fee > amount) ||
        dayOnly(date).isAfter(dayOnly(DateTime.now()))) {
      throw ArgumentError('Menge, Betrag, Gebühren und Datum prüfen.');
    }
    final t = AssetTrade(
      id: 'trade-$_nextTrade',
      assetId: a.id,
      date: dayOnly(date),
      type: type,
      quantity: quantity,
      amount: amount,
      fee: fee,
      venue: venue,
      receipt: receipt,
      note: note,
    );
    trades.add(t);
    try {
      position(a);
    } on StateError {
      trades.removeLast();
      rethrow;
    }
    _nextTrade++;
    return t;
  }

  void removeTrade(PortfolioAsset a, AssetTrade trade) {
    final index = trades.indexOf(trade);
    if (index < 0 || trade.assetId != a.id)
      throw ArgumentError('Unbekannte Transaktion.');
    trades.removeAt(index);
    try {
      position(a);
    } on StateError {
      trades.insert(index, trade);
      rethrow;
    }
  }

  void setQuote(PortfolioAsset a, BigInt? quote, DateTime date) {
    if (!assets.contains(a) || (quote != null && quote < BigInt.zero))
      throw ArgumentError('Ungültiger Kurs.');
    a.quote = quote;
    a.quoteDate = quote == null ? null : dayOnly(date);
  }

  PortfolioTotals totals() {
    var value = BigInt.zero,
        cost = BigInt.zero,
        net = BigInt.zero,
        realized = BigInt.zero,
        unpriced = 0;
    for (final a in included) {
      final p = position(a);
      cost += p.cost;
      net += p.netInvested;
      realized += p.realized;
      if (p.value == null) {
        unpriced++;
      } else {
        value += p.value!;
      }
    }
    return PortfolioTotals(value, cost, net, realized, unpriced);
  }
}

String exportAssetCsv(AssetPortfolio portfolio, {PortfolioAsset? asset}) {
  final rows = <String>[
    'ID;Asset-ID;Asset;Anlageklasse;Datum;Typ;Menge;Einheit;Betrag;Gebuehren;Waehrung;Anbieter;Belegreferenz;Notiz',
  ];
  for (final a in portfolio.assets.where((a) => asset == null || a == asset)) {
    for (final t in portfolio.history(a)) {
      rows.add(
        _csvLine([
          t.id,
          a.id,
          _csvProtect(a.name),
          _csvProtect(a.group),
          csvDate(t.date),
          t.type == AssetTradeType.buy ? 'Kauf' : 'Verkauf',
          assetDecimal(t.quantity, a.decimals).replaceAll(',', '.'),
          _csvProtect(a.unit),
          assetDecimal(t.amount, 2, trim: false).replaceAll(',', '.'),
          assetDecimal(t.fee, 2, trim: false).replaceAll(',', '.'),
          'EUR',
          _csvProtect(t.venue),
          _csvProtect(t.receipt),
          _csvProtect(t.note),
        ]),
      );
    }
  }
  return '\uFEFF${rows.join('\r\n')}\r\n';
}

void seedDemoAssets(AssetPortfolio p, DateTime now) {
  PortfolioAsset add(String id, String name) {
    final t = assetCatalog.firstWhere((t) => t.id == id);
    return p.addAsset(
      name: name,
      group: t.group,
      unit: t.unit,
      decimals: t.decimals,
      templateId: t.id,
      symbol: t.symbol,
      location: 'Demo-Verwahrort',
    );
  }

  void trade(
    PortfolioAsset a,
    int days,
    AssetTradeType type,
    String quantity,
    int amount,
    int fee,
  ) => p.addTrade(
    a,
    shiftDay(now, -days),
    type,
    parseAssetDecimal(quantity, a.decimals)!,
    BigInt.from(amount),
    BigInt.from(fee),
    venue: 'Demo-Anbieter',
    receipt: 'DEMO-${p.trades.length + 1}',
    note: 'Fiktive Transaktion',
  );
  void quote(PortfolioAsset a, String price) =>
      p.setQuote(a, parseAssetDecimal(price, 8), now);
  final btc = add('catalog-72', 'Bitcoin (Demo)');
  trade(btc, 330, AssetTradeType.buy, '0.02', 100000, 150);
  trade(btc, 160, AssetTradeType.buy, '0.015', 90000, 120);
  trade(btc, 35, AssetTradeType.sell, '0.005', 35000, 90);
  quote(btc, '68000');
  final eth = add('catalog-73', 'Ethereum (Demo)');
  trade(eth, 220, AssetTradeType.buy, '0.4', 90000, 125);
  quote(eth, '2400');
  final gold = add('catalog-37', 'Gold (Demo)');
  trade(gold, 300, AssetTradeType.buy, '10', 65000, 1500);
  trade(gold, 90, AssetTradeType.buy, '5', 40000, 500);
  quote(gold, '90');
  final silver = add('catalog-38', 'Silber (Demo)');
  trade(silver, 150, AssetTradeType.buy, '100', 10000, 500);
  quote(silver, '1.2');
  final etf = add('catalog-19', 'MSCI World ETF (Demo)');
  trade(etf, 320, AssetTradeType.buy, '10', 100000, 100);
  trade(etf, 220, AssetTradeType.buy, '4.5', 49500, 100);
  trade(etf, 50, AssetTradeType.buy, '3.5', 38500, 100);
  quote(etf, '115');
  final art = add('catalog-126', 'Sammlerstück (Demo)');
  trade(art, 100, AssetTradeType.buy, '1', 25000, 0); // deliberately unpriced
  final ltc = add('catalog-81', 'Litecoin (Demo)');
  trade(ltc, 200, AssetTradeType.buy, '3', 24000, 100);
  trade(ltc, 10, AssetTradeType.sell, '3', 27000, 80);
  ltc.archived = true;
}
