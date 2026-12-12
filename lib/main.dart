import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const App());

// ═══════════════ مدل‌ها ═══════════════

enum Market { bourse, fars, paye, unknown }
enum Decision { buy, staged, wait, noEntry }

extension MarketFa on Market {
  String get fa => switch (this) {
    Market.bourse => 'بورس', Market.fars => 'فرابورس',
    Market.paye => 'پایه', Market.unknown => '—',
  };
  Color get color => switch (this) {
    Market.bourse => Colors.teal, Market.fars => Colors.purple,
    Market.paye => Colors.brown, Market.unknown => Colors.grey,
  };
}

extension DecisionFa on Decision {
  String get fa => switch (this) {
    Decision.buy => 'خرید', Decision.staged => 'پله‌ای',
    Decision.wait => 'انتظار', Decision.noEntry => 'عدم ورود',
  };
  Color get color => switch (this) {
    Decision.buy => const Color(0xFF22C55E),
    Decision.staged => const Color(0xFF84CC16),
    Decision.wait => const Color(0xFFF59E0B),
    Decision.noEntry => const Color(0xFFEF4444),
  };
}

class Bar {
  final DateTime date;
  final double close, volume;
  const Bar(this.date, this.close, this.volume);
}

class Stock {
  final String symbol;
  final String? companyName, insCode;
  final Market market;
  final double? close, value, volume, pe;
  double? momentum3m, distance52w, rsi, ma50;
  int historyDays;
  int? score;
  Decision? decision;
  final Map<String, double> componentScores = {};

  Stock({
    required this.symbol, this.companyName, this.insCode,
    required this.market,
    this.close, this.value, this.volume, this.pe,
    this.historyDays = 0,
  });

  bool get hasFullData => historyDays >= 60;

  Map<String, dynamic> toJson() => {
    'symbol': symbol, 'companyName': companyName, 'insCode': insCode,
    'market': market.index, 'close': close, 'value': value,
    'volume': volume, 'pe': pe, 'momentum3m': momentum3m,
    'distance52w': distance52w, 'rsi': rsi, 'ma50': ma50,
    'historyDays': historyDays, 'score': score,
    'decision': decision?.index,
  };

  factory Stock.fromJson(Map<String, dynamic> j) => Stock(
    symbol: j['symbol'], companyName: j['companyName'],
    insCode: j['insCode'],
    market: Market.values[j['market'] as int],
    close: (j['close'] as num?)?.toDouble(),
    value: (j['value'] as num?)?.toDouble(),
    volume: (j['volume'] as num?)?.toDouble(),
    pe: (j['pe'] as num?)?.toDouble(),
    historyDays: (j['historyDays'] as int?) ?? 0,
  )..momentum3m = (j['momentum3m'] as num?)?.toDouble()
   ..distance52w = (j['distance52w'] as num?)?.toDouble()
   ..rsi = (j['rsi'] as num?)?.toDouble()
   ..ma50 = (j['ma50'] as num?)?.toDouble()
   ..score = j['score'] as int?
   ..decision = j['decision'] == null ? null : Decision.values[j['decision'] as int];
}

class BacktestResult {
  final int observations, monthsTested;
  final double? correlation, hitRate;
  final double? topReturn, bottomReturn, marketReturn;
  final List<BacktestBucket> buckets;
  final String periodDesc;
  const BacktestResult({
    required this.observations, required this.monthsTested,
    this.correlation, this.hitRate, this.topReturn, this.bottomReturn,
    this.marketReturn, required this.buckets, required this.periodDesc,
  });
  bool get hasPredictivePower => (correlation ?? 0) > 0.1 && (hitRate ?? 0) > 0.55;
}

class BacktestBucket {
  final String label;
  final int count;
  final double avgReturn;
  const BacktestBucket({required this.label, required this.count, required this.avgReturn});
}

// ═══════════════ TSETMC ═══════════════

class Tsetmc {
  static const _h = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Accept-Language': 'en-US,en;q=0.9,fa;q=0.8',
    'Referer': 'https://www.tsetmc.com/',
    'Connection': 'keep-alive',
  };

  static Future<Map<String, Map<String, dynamic>>> marketWatch() async {
    final combined = <String, Map<String, dynamic>>{};
    String? errorMsg;
    
    for (final m in [0, 1, 2]) {
      try {
        final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=$m&paperTypes%5B0%5D=1&showTraded=true');
        final r = await http.get(url, headers: _h).timeout(const Duration(seconds: 15));
        
        if (r.statusCode != 200) {
          errorMsg = 'خطای سرور: ${r.statusCode}';
          continue;
        }
        
        final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
        final rows = (data['marketwatch'] ?? data['MarketWatch'] ?? []) as List;
        for (final row in rows) {
          final x = row as Map<String, dynamic>;
          final sym = (x['lva'] ?? x['Lva'] ?? '') as String;
          if (sym.isEmpty) continue;
          combined[sym] = {...x, '_market': m};
        }
        await Future.delayed(const Duration(milliseconds: 300));
      } on TimeoutException {
        errorMsg = 'زمان اتصال به سرور به پایان رسید (Timeout)';
      } catch (e) {
        errorMsg = 'خطای شبکه: $e';
      }
    }
    
    if (combined.isEmpty && errorMsg != null) {
      throw Exception(errorMsg);
    }
    
    return combined;
  }

  static Future<List<Bar>> history(String insCode) async {
    try {
      final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDailyList/$insCode/300');
      final r = await http.get(url, headers: _h).timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) return [];
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      final rows = (data['closingPriceDaily'] ?? []) as List;
      final bars = <Bar>[];
      for (final row in rows) {
        final x = row as Map<String, dynamic>;
        final d = x['dEven'];
        if (d == null) continue;
        final ds = d.toString().padLeft(8, '0');
        final y = int.tryParse(ds.substring(0, 4));
        final mo = int.tryParse(ds.substring(4, 6));
        final dd = int.tryParse(ds.substring(6, 8));
        if (y == null || mo == null || dd == null) continue;
        final close = n(x['pDrCotVal']);
        if (close == null || close <= 0) continue;
        bars.add(Bar(DateTime(y, mo, dd), close, n(x['qTotTran5J']) ?? 0));
      }
      bars.sort((a, b) => a.date.compareTo(b.date));
      return bars;
    } catch (_) { return []; }
  }

  static double? n(Object? v) {
    if (v == null) return null;
    final d = double.tryParse(v.toString());
    return d == null || d == 0 ? null : d;
  }
}

// ═══════════════ محاسبات ═══════════════

class Indicators {
  static double? momentum3m(List<Bar> bars) {
    if (bars.length < 60) return null;
    final oldPrice = bars[bars.length - 63].close;
    if (oldPrice <= 0) return null;
    return (bars.last.close - oldPrice) / oldPrice;
  }
  static double? distance52w(List<Bar> bars) {
    if (bars.length < 100) return null;
    final high = bars.map((b) => b.close).reduce((a, b) => a > b ? a : b);
    if (high <= 0) return null;
    return (high - bars.last.close) / high;
  }
  static double? rsi(List<Bar> bars, {int period = 14}) {
    if (bars.length < period + 1) return null;
    final gains = <double>[]; final losses = <double>[];
    for (var i = 1; i < bars.length; i++) {
      final d = bars[i].close - bars[i - 1].close;
      gains.add(d > 0 ? d : 0); losses.add(d < 0 ? -d : 0);
    }
    double avgG = gains.take(period).reduce((a, b) => a + b) / period;
    double avgL = losses.take(period).reduce((a, b) => a + b) / period;
    for (var i = period; i < gains.length; i++) {
      avgG = (avgG * (period - 1) + gains[i]) / period;
      avgL = (avgL * (period - 1) + losses[i]) / period;
    }
    if (avgL == 0) return 100;
    return 100 - (100 / (1 + avgG / avgL));
  }
  static double? sma(List<Bar> bars, int period) {
    if (bars.length < period) return null;
    return bars.sublist(bars.length - period).map((b) => b.close).reduce((a, b) => a + b) / period;
  }
}

class Scorer6 {
  static void score(Stock s, double marketMedianPe) {
    double total = 0;
    s.componentScores.clear();

    if (s.pe != null && s.pe! > 0 && marketMedianPe > 0) {
      final ratio = s.pe! / marketMedianPe;
      final p = ratio < 0.5 ? 20.0 : ratio < 0.75 ? 15.0 : ratio < 1.0 ? 10.0 : ratio < 1.5 ? 5.0 : 0.0;
      s.componentScores['P/E نسبی'] = p; total += p;
    }
    if (s.momentum3m != null) {
      final m = s.momentum3m!;
      final p = m > 0.30 ? 20.0 : m > 0.15 ? 15.0 : m > 0.05 ? 10.0 : m > 0 ? 5.0 : 0.0;
      s.componentScores['مومنتوم ۳ماهه'] = p; total += p;
    }
    if (s.value != null) {
      final v = s.value!;
      final p = v > 2e11 ? 15.0 : v > 5e10 ? 12.0 : v > 1e10 ? 9.0 : v > 2e9 ? 5.0 : 0.0;
      s.componentScores['نقدشوندگی'] = p; total += p;
    }
    if (s.distance52w != null) {
      final d = s.distance52w!;
      final p = d < 0.03 ? 15.0 : d < 0.10 ? 12.0 : d < 0.20 ? 8.0 : d < 0.35 ? 4.0 : 0.0;
      s.componentScores['قدرت نسبی'] = p; total += p;
    }
    if (s.rsi != null) {
      final r = s.rsi!;
      final p = (r >= 40 && r <= 60) ? 15.0 : (r >= 30 && r < 40) ? 12.0 : (r > 60 && r <= 70) ? 10.0 : (r > 70 && r <= 80) ? 5.0 : (r >= 25 && r < 30) ? 8.0 : 0.0;
      s.componentScores['RSI'] = p; total += p;
    }
    if (s.ma50 != null && s.close != null) {
      final above = s.close! > s.ma50!;
      final gap = above ? (s.close! - s.ma50!) / s.ma50! : 0.0;
      final p = !above ? 0.0 : gap < 0.20 ? 15.0 : 10.0;
      s.componentScores['روند MA50'] = p; total += p;
    }

    double maxPossible = 0;
    if (s.pe != null) maxPossible += 20;
    if (s.momentum3m != null) maxPossible += 20;
    if (s.value != null) maxPossible += 15;
    if (s.distance52w != null) maxPossible += 15;
    if (s.rsi != null) maxPossible += 15;
    if (s.ma50 != null) maxPossible += 15;

    if (maxPossible >= 60) {
      s.score = ((total / maxPossible) * 100).round();
      s.decision = switch (s.score!) { >= 75 => Decision.buy, >= 55 => Decision.staged, >= 35 => Decision.wait, _ => Decision.noEntry };
    } else {
      s.score = null;
      s.decision = null;
    }
  }
}

// ═══════════════ Store & Backtest ═══════════════

class Store {
  static const _marketKey = 'market_v2';
  static Future<void> saveMarket(List<Stock> stocks) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_marketKey, jsonEncode(stocks.map((s) => s.toJson()).toList()));
  }
  static Future<List<Stock>?> loadMarket() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_marketKey);
    if (raw == null) return null;
    try { return (jsonDecode(raw) as List).map((e) => Stock.fromJson(e)).toList(); } catch (_) { return null; }
  }
}

class Backtester {
  static Future<BacktestResult> run({int months = 6, int sampleSize = 30, void Function(String, double)? onProgress}) async {
    onProgress?.call('دریافت قیمت‌ها…', 0.05);
    final market = await Tsetmc.marketWatch();
    if (market.isEmpty) return const BacktestResult(observations: 0, monthsTested: 0, buckets: [], periodDesc: 'اتصال برقرار نشد');

    final entries = market.entries.toList()..sort((a, b) => (Tsetmc.n(b.value['qtTotVal']) ?? 0).compareTo(Tsetmc.n(a.value['qtTotVal']) ?? 0));
    final sample = entries.take(sampleSize).toList();
    final histories = <String, List<Bar>>{};

    for (var i = 0; i < sample.length; i++) {
      final e = sample[i];
      final insCode = (e.value['insCode'] ?? e.value['InsCode'] ?? '') as String;
      if (insCode.isEmpty) continue;
      onProgress?.call('تاریخچه ${e.key} (${i + 1}/${sample.length})', 0.05 + (i / sample.length) * 0.7);
      final bars = await Tsetmc.history(insCode);
      if (bars.length >= 100) histories[e.key] = bars;
      await Future.delayed(const Duration(milliseconds: 150));
    }
    if (histories.isEmpty) return const BacktestResult(observations: 0, monthsTested: 0, buckets: [], periodDesc: 'داده‌ای یافت نشد');

    onProgress?.call('تحلیل نتایج…', 0.8);
    final pes = market.values.map((v) => Tsetmc.n(v['pe'] ?? v['Pe'])).where((p) => p != null && p > 0 && p < 100).cast<double>().toList()..sort();
    final medianPe = pes.isEmpty ? 10.0 : pes[pes.length ~/ 2];

    final observations = <_Obs>[];
    final today = DateTime.now();

    for (final entry in histories.entries) {
      final bars = entry.value;
      for (var m = 1; m <= months; m++) {
        final cutoff = today.subtract(Duration(days: m * 30));
        final past = bars.where((b) => b.date.isBefore(cutoff)).toList();
        final future = bars.where((b) => b.date.isAfter(cutoff) && b.date.isBefore(cutoff.add(const Duration(days: 35)))).toList();
        if (past.length < 60 || future.isEmpty) continue;

        final startPrice = past.last.close;
        final endPrice = future.last.close;
        final forwardReturn = (endPrice - startPrice) / startPrice;

        final tempStock = Stock(symbol: entry.key, market: Market.bourse, close: startPrice, value: Tsetmc.n(market[entry.key]!['qtTotVal']), pe: Tsetmc.n(market[entry.key]!['pe'] ?? market[entry.key]!['Pe']))
          ..momentum3m = Indicators.momentum3m(past)
          ..distance52w = Indicators.distance52w(past)
          ..rsi = Indicators.rsi(past)
          ..ma50 = Indicators.sma(past, 50);

        Scorer6.score(tempStock, medianPe);
        if (tempStock.score != null) observations.add(_Obs(score: tempStock.score!.toDouble(), forwardReturn: forwardReturn, date: cutoff));
      }
    }

    if (observations.length < 30) return BacktestResult(observations: observations.length, monthsTested: months, buckets: const [], periodDesc: 'مشاهدات کم');

    final xs = observations.map((o) => o.score).toList();
    final ys = observations.map((o) => o.forwardReturn).toList();
    final mx = xs.reduce((a, b) => a + b) / xs.length;
    final my = ys.reduce((a, b) => a + b) / ys.length;
    double num = 0, dx2 = 0, dy2 = 0;
    for (var i = 0; i < xs.length; i++) { num += (xs[i]-mx)*(ys[i]-my); dx2 += (xs[i]-mx)*(xs[i]-mx); dy2 += (ys[i]-my)*(ys[i]-my); }
    final corr = (dx2 == 0 || dy2 == 0) ? 0.0 : num / math.sqrt(dx2 * dy2);

    final sorted = [...observations]..sort((a, b) => a.score.compareTo(b.score));
    final bucketSize = (sorted.length / 5).ceil();
    final buckets = <BacktestBucket>[];
    final labels = ['ضعیف', 'زیر میانگین', 'متوسط', 'بالای میانگین', 'قوی'];
    for (var i = 0; i < 5; i++) {
      final group = sorted.skip(i * bucketSize).take(bucketSize).toList();
      if (group.isNotEmpty) buckets.add(BacktestBucket(label: labels[i], count: group.length, avgReturn: group.map((o) => o.forwardReturn).reduce((a, b) => a + b) / group.length));
    }

    return BacktestResult(observations: observations.length, monthsTested: months, correlation: corr, topReturn: buckets.isNotEmpty ? buckets.last.avgReturn : null, bottomReturn: buckets.isNotEmpty ? buckets.first.avgReturn : null, marketReturn: my, buckets: buckets, periodDesc: '$months ماه گذشته، ${sample.length} سهم');
  }
}

class _Obs { final double score, forwardReturn; final DateTime date; const _Obs({required this.score, required this.forwardReturn, required this.date}); }

// ═══════════════ UI ═══════════════

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'تاپ‌سیگنال', debugShowCheckedModeBanner: false,
    locale: const Locale('fa', 'IR'), supportedLocales: const [Locale('fa', 'IR')],
    localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF22C55E), brightness: Brightness.dark)),
    builder: (ctx, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: const Home(),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _tab = 0;
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تاپ‌سیگنال ۲.۰'), centerTitle: true),
    body: IndexedStack(index: _tab, children: const [RankingTab(), BacktestTab()]),
    bottomNavigationBar: NavigationBar(selectedIndex: _tab, onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: const [NavigationDestination(icon: Icon(Icons.bar_chart), label: 'رتبه‌بندی'), NavigationDestination(icon: Icon(Icons.science), label: 'بک‌تست')],
    ),
  );
}

class RankingTab extends StatefulWidget {
  const RankingTab({super.key});
  @override State<RankingTab> createState() => _RankingTabState();
}

class _RankingTabState extends State<RankingTab> {
  List<Stock> _stocks = []; bool _loading = false; String _stage = ''; double _progress = 0;

  @override void initState() { super.initState(); Store.loadMarket().then((c) { if (c != null && mounted) setState(() => _stocks = c); }); }

  Future<void> _fetch({bool enrich = false}) async {
    setState(() { _loading = true; _stage = 'دریافت قیمت‌ها…'; _progress = 0; });
    try {
      final market = await Tsetmc.marketWatch();
      if (market.isEmpty) { setState(() { _loading = false; _stage = 'داده‌ای دریافت نشد (سرور خالی بود)'; }); return; }

      final stocks = <Stock>[];
      for (final e in market.entries) {
        stocks.add(Stock(symbol: e.key, companyName: (e.value['lvc'] ?? e.value['Lvc']), insCode: (e.value['insCode'] ?? e.value['InsCode'] ?? ''),
          market: switch (e.value['_market']) { 0 => Market.bourse, 1 => Market.fars, 2 => Market.paye, _ => Market.unknown },
          close: Tsetmc.n(e.value['pDrCotVal']), value: Tsetmc.n(e.value['qtTotVal']), volume: Tsetmc.n(e.value['qtTotTran']), pe: Tsetmc.n(e.value['pe'] ?? e.value['Pe'])));
      }

      final pes = stocks.map((s) => s.pe).where((p) => p != null && p > 0 && p < 100).cast<double>().toList()..sort();
      final medianPe = pes.isEmpty ? 10.0 : pes[pes.length ~/ 2];
      for (final s in stocks) { Scorer6.score(s, medianPe); }

      if (enrich) {
        final liquid = [...stocks]..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));
        final target = liquid.take(100).toList();
        for (var i = 0; i < target.length; i++) {
          final s = target[i];
          if (s.insCode == null || s.insCode!.isEmpty) continue;
          if (mounted) setState(() { _stage = 'تاریخچه ${s.symbol} (${i + 1}/${target.length})'; _progress = (i / target.length); });
          final bars = await Tsetmc.history(s.insCode!);
          if (bars.length >= 60) {
            s.historyDays = bars.length; s.momentum3m = Indicators.momentum3m(bars); s.distance52w = Indicators.distance52w(bars); s.rsi = Indicators.rsi(bars); s.ma50 = Indicators.sma(bars, 50);
            Scorer6.score(s, medianPe);
          }
          await Future.delayed(const Duration(milliseconds: 150));
        }
      }

      stocks.sort((a, b) => (b.score ?? -1).compareTo(a.score ?? -1));
      await Store.saveMarket(stocks);
      if (!mounted) return;
      setState(() { _stocks = stocks; _loading = false; _progress = 1; _stage = 'آماده'; });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _stage = e.toString(); });
    }
  }

  @override Widget build(BuildContext context) {
    if (_loading) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(value: _progress > 0 ? _progress : null), const SizedBox(height: 16), Text(_stage)]));
    
    if (_stocks.isEmpty) return Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.cloud_download, size: 80, color: Colors.grey), 
        const SizedBox(height: 24),
        if (_stage.isNotEmpty) Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Text(_stage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontSize: 14, fontWeight: FontWeight.bold)),
        ),
        FilledButton.icon(onPressed: () => _fetch(enrich: true), icon: const Icon(Icons.download), label: const Text('تلاش مجدد (دریافت و تحلیل)')),
      ]),
    ));

    return Column(children: [
      Padding(padding: const EdgeInsets.all(8), child: Row(children: [
        Expanded(child: OutlinedButton(onPressed: () => _fetch(enrich: false), child: const Text('به‌روزرسانی سریع'))),
        const SizedBox(width: 8),
        Expanded(child: FilledButton(onPressed: () => _fetch(enrich: true), child: const Text('تحلیل عمیق'))),
      ])),
      Expanded(child: ListView.builder(itemCount: _stocks.length, itemBuilder: (_, i) {
        final s = _stocks[i];
        return Card(margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: ListTile(
          title: Row(children: [Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), decoration: BoxDecoration(color: s.market.color, borderRadius: BorderRadius.circular(3)), child: Text(s.market.fa, style: const TextStyle(fontSize: 9)))]),
          subtitle: Text(s.companyName ?? '', style: const TextStyle(fontSize: 11)),
          trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (s.decision != null) Text(s.decision!.fa, style: TextStyle(color: s.decision!.color, fontWeight: FontWeight.bold, fontSize: 12)),
            Text(s.score != null ? '${s.score}/100' : '—', style: TextStyle(fontWeight: FontWeight.bold, color: (s.score ?? 0) >= 55 ? Colors.green : Colors.orange)),
          ]),
        ));
      })),
    ]);
  }
}

class BacktestTab extends StatefulWidget {
  const BacktestTab({super.key});
  @override State<BacktestTab> createState() => _BacktestTabState();
}

class _BacktestTabState extends State<BacktestTab> {
  BacktestResult? _res; bool _run = false; String _st = ''; double _pr = 0;

  Future<void> _do() async {
    setState(() { _run = true; _pr = 0; _st = 'شروع…'; });
    try {
      _res = await Backtester.run(months: 6, sampleSize: 30, onProgress: (s, p) { if (mounted) setState(() { _st = s; _pr = p; }); });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    if (mounted) setState(() => _run = false);
  }

  @override Widget build(BuildContext context) {
    if (_run) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(value: _pr > 0 ? _pr : null), const SizedBox(height: 16), Text(_st)]));
    if (_res == null) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.science, size: 80, color: Colors.grey), const SizedBox(height: 24),
      const Text('آیا سیستم کار می‌کند؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 8),
      const Text('با زدن دکمه زیر، امتیازهای گذشته با بازدهی آینده مقایسه می‌شوند.', textAlign: TextAlign.center),
      const SizedBox(height: 24), FilledButton(onPressed: _do, child: const Text('اجرای بک‌تست')),
    ]));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(color: _res!.hasPredictivePower ? Colors.green.withOpacity(.2) : Colors.red.withOpacity(.2), child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Icon(_res!.hasPredictivePower ? Icons.check_circle : Icons.warning, size: 48, color: _res!.hasPredictivePower ? Colors.green : Colors.red),
        const SizedBox(height: 8),
        Text(_res!.hasPredictivePower ? 'سیستم معتبر است' : 'سیستم ضعیف است', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text('همبستگی: ${_res!.correlation?.toStringAsFixed(3) ?? "—"}'),
      ]))),
      const SizedBox(height: 16), Center(child: OutlinedButton(onPressed: _do, child: const Text('اجرای مجدد'))),
    ]);
  }
}
