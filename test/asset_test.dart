import 'package:achtplus/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

BigInt b(int n) => BigInt.from(n);
PortfolioAsset addTestAsset(AssetPortfolio p) =>
    p.addAsset(name: 'Test', group: 'Sonstige', unit: 'Stück', decimals: 0);
DateTime daysAgo(int n) => shiftDay(dayOnly(DateTime.now()), -n);

void main() {
  test('Alle 203 Vorlagen, 16 Klassen und eindeutige IDs', () {
    expect(assetCatalog.length, 203);
    expect(assetCatalog.map((a) => a.id).toSet().length, 203);
    expect(assetCatalog.map((a) => a.group).toSet().length, 16);
    expect(assetCatalog.firstWhere((a) => a.id == 'catalog-72').decimals, 8);
    expect(assetCatalog.firstWhere((a) => a.id == 'catalog-73').decimals, 18);
  });
  test('Exakte Mengen bis 18 Nachkommastellen', () {
    expect(parseAssetDecimal('0,00000001', 8), BigInt.one);
    expect(parseAssetDecimal('0,000000000000000001', 18), BigInt.one);
    expect(parseAssetDecimal('0.000000001', 8), isNull);
    expect(parseAssetDecimal('-1', 8), isNull);
    expect(parseAssetDecimal('1e-8', 8), isNull);
    expect(assetDecimal(BigInt.one, 18), '0,000000000000000001');
    expect(assetDecimal(b(12), 0), '12');
  });
  test('FIFO, Gebühren und Teilverkauf', () {
    final p = AssetPortfolio(), a = addTestAsset(p);
    p.addTrade(a, daysAgo(10), AssetTradeType.buy, b(2), b(20000), b(100));
    p.addTrade(a, daysAgo(8), AssetTradeType.buy, b(1), b(15000), b(0));
    p.addTrade(a, daysAgo(2), AssetTradeType.sell, b(1), b(14000), b(50));
    p.setQuote(a, parseAssetDecimal('160', 8), daysAgo(0));
    final s = p.position(a);
    expect(s.quantity, b(2));
    expect(s.cost, b(25050));
    expect(s.netInvested, b(21150));
    expect(s.realized, b(3900));
    expect(s.value, b(32000));
    expect(s.unrealized, b(6950));
  });
  test('Überverkauf und rückdatierter Verkauf bleiben ohne Wirkung', () {
    final p = AssetPortfolio(), a = addTestAsset(p);
    p.addTrade(a, daysAgo(5), AssetTradeType.buy, b(1), b(1000), b(0));
    expect(
      () => p.addTrade(a, daysAgo(1), AssetTradeType.sell, b(2), b(2000), b(0)),
      throwsStateError,
    );
    expect(
      () => p.addTrade(a, daysAgo(6), AssetTradeType.sell, b(1), b(2000), b(0)),
      throwsStateError,
    );
    expect(p.history(a).length, 1);
    expect(p.position(a).quantity, b(1));
  });
  test('Löschen eines für Verkauf benötigten Kaufs wird blockiert', () {
    final p = AssetPortfolio(), a = addTestAsset(p);
    final t = p.addTrade(
      a,
      daysAgo(5),
      AssetTradeType.buy,
      b(1),
      b(1000),
      b(0),
    );
    p.addTrade(a, daysAgo(1), AssetTradeType.sell, b(1), b(2000), b(0));
    expect(() => p.removeTrade(a, t), throwsStateError);
    expect(p.history(a).length, 2);
    expect(p.position(a).quantity, BigInt.zero);
  });
  test('Sichtbarkeit, Einbeziehung und Archivierung getrennt', () {
    final p = AssetPortfolio(), a = addTestAsset(p);
    p.addTrade(a, daysAgo(1), AssetTradeType.buy, b(1), b(1000), b(0));
    p.setQuote(a, parseAssetDecimal('12', 8), daysAgo(0));
    a.hidden = true;
    expect(p.visible, isEmpty);
    expect(p.totals().knownValue, b(1200));
    a.included = false;
    expect(p.totals().knownValue, BigInt.zero);
    a.included = true;
    a.archived = true;
    expect(p.included, isEmpty);
    expect(p.history(a).length, 1);
    a.archived = false;
    a.hidden = false;
    expect(p.visible.length, 1);
  });
  test('Fehlender Preis und Nullwert sind unterschiedlich', () {
    final p = AssetPortfolio(), a = addTestAsset(p);
    p.addTrade(a, daysAgo(1), AssetTradeType.buy, b(1), b(1000), b(0));
    expect(p.position(a).value, isNull);
    expect(p.totals().unpriced, 1);
    p.setQuote(a, BigInt.zero, daysAgo(0));
    expect(p.position(a).value, BigInt.zero);
    expect(p.totals().unpriced, 0);
  });
  test('Demobestände und CSV-Export einschließlich Archiv', () {
    final p = AssetPortfolio();
    seedDemoAssets(p, daysAgo(0));
    expect(p.assets.length, 7);
    expect(p.trades.length, 13);
    expect(p.visible.length, 6);
    expect(p.totals().unpriced, 1);
    final csv = exportAssetCsv(p);
    expect(csv, contains('Litecoin (Demo)'));
    expect(csv, contains('Gebuehren'));
  });
  testWidgets('Katalog lässt sich nach Bitcoin durchsuchen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AssetCatalogDialog())),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('asset-search')),
      'Bitcoin',
    );
    await tester.pumpAndSettle();
    expect(find.text('Bitcoin (BTC)'), findsOneWidget);
    expect(find.text('Bitcoin Cash (BCH)'), findsOneWidget);
    expect(find.text('2 Vorlagen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Asset-Übersicht zeigt auch fehlende Bewertungen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final p = AssetPortfolio();
    seedDemoAssets(p, daysAgo(0));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AssetDashboard(
              portfolio: p,
              onSettings: () {},
              onExport: (_, _) async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bekannter Teilwert (unvollständig)'), findsOneWidget);
    expect(find.text('Assets verwalten'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
