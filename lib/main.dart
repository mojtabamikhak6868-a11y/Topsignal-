import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const App());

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
  final int observations;
  final double? correlation;
  final String periodDesc;
  const BacktestResult({
    required this.observations,
    this.correlation,
    required this.periodDesc,
  });
  bool get hasPredictivePower => (correlation ?? 0) > 0.1;
}

class Tsetmc {
  static const _h = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Referer': 'https://www.tsetmc.com/',
  };

  static Future<Map<String, Map<String, dynamic>>> marketWatch() async {
    final combined = <String, Map<String, dynamic>>{};
    for (final m in [0, 1, 2]) {
      try {
        final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=$m&paperTypes%5B0%5D=1&showTraded=true');
        final r = await http.get(url, headers: _h).timeout(const Duration(seconds: 20));
        if (r.statusCode == 200) {
          final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
          final rows = (data['marketwatch'] ?? data['MarketWatch'] ?? []) as List;
          for (final row in rows) {
            final x = row as Map<String, dynamic>;
            final sym = (x['lva'] ?? x['Lva'] ?? '') as String;
            if (sym.isNotEmpty) combined[sym] = {...x, '_market': m};
          }
        }
        await Future.delayed(const Duration(milliseconds: 1000));
      } catch (_) { continue; }
    }
    return combined;
  }

  static Future<List<Bar>> history(String insCode) async {
    try {
      final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDailyList/$insCode/300');
      final r = await http.get(url, headers: _h).timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return [];
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      final rows = (data['closingPriceDaily'] ?? []) as List;
      final bars = <Bar>[];
      for (final row in rows) {
        final x = row as Map<String, dynamic>;
        final d = x['dEven'];
        if (d == null) continue;
        final ds = d.toString().padLeft(8, '0');
        final close = n(x['pDrCotVal']);
        if (close != null && close > 0) {
          bars.add(Bar(DateTime(int.parse(ds.substring(0,4)), int.parse(ds.substring(4,6)), int.parse(ds.substring(6,8))), close, n(x['qTotTran5J']) ?? 0));
        }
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

class Indicators {
  static double? momentum3m(List<Bar> bars) {
    if (bars.length < 63) return null;
    final oldPrice = bars[bars.length - 63].close;
    return oldPrice > 0 ? (bars.last.close - oldPrice) / oldPrice : null;
  }
  static double? distance52w(List<Bar> bars) {
    if (bars.length < 100) return null;
    final high = bars.map((b) => b.close).reduce((a, b) => a > b ? a : b);
    return high > 0 ? (high - bars.last.close) / high : null;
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
    return avgL == 0 ? 100 : 100 - (100 / (1 + avgG / avgL));
  }
  static double? sma(List<Bar> bars, int period) {
    if (bars.length < period) return null;
    return bars.sublist(bars.length - period).map((b) => b.close).reduce((a, b) => a + b) / period;
  }
}

class Scorer6 {
  static void score(Stock s, double marketMedianPe) {
    double total = 0, maxPossible = 0;
    s.componentScores.clear();

    if (s.pe != null && s.pe! > 0 && marketMedianPe > 0) {
      maxPossible += 20;
      final ratio = s.pe! / marketMedianPe;
      final p = ratio < 0.5 ? 20.0 : ratio < 0.75 ? 15.0 : ratio < 1.0 ? 10.0 : ratio < 1.5 ? 5.0 : 0.0;
      s.componentScores['P/E'] = p; total += p;
    }
    if (s.momentum3m != null) {
      maxPossible += 20;
      final m = s.momentum3m!;
      final p = m > 0.30 ? 20.0 : m > 0.15 ? 15.0 : m > 0.05 ? 10.0 : m > 0 ? 5.0 : 0.0;
      s.componentScores['مومنتوم'] = p; total += p;
    }
    if (s.value != null) {
      maxPossible += 15;
      final v = s.value!;
      final p = v > 2e11 ? 15.0 : v > 5e10 ? 12.0 : v > 1e10 ? 9.0 : v > 2e9 ? 5.0 : 0.0;
      s.componentScores['نقدشوندگی'] = p; total += p;
    }
    if (s.distance52w != null) {
      maxPossible += 15;
      final d = s.distance52w!;
      final p = d < 0.03 ? 15.0 : d < 0.10 ? 12.0 : d < 0.20 ? 8.0 : d < 0.35 ? 4.0 : 0.0;
      s.componentScores['قدرت نسبی'] = p; total += p;
    }
    if (s.rsi != null) {
      maxPossible += 15;
      final r = s.rsi!;
      final p = (r >= 40 && r <= 60) ? 15.0 : (r >= 30 && r < 40) ? 12.0 : (r > 60 && r <= 70) ? 10.0 : (r > 70 && r <= 80) ? 5.0 : (r >= 25 && r < 30) ? 8.0 : 0.0;
      s.componentScores['RSI'] = p; total += p;
    }
    if (s.ma50 != null && s.close != null) {
      maxPossible += 15;
      final above = s.close! > s.ma50!;
      final gap = above ? (s.close! - s.ma50!) / s.ma50! : 0.0;
      final p = !above ? 0.0 : gap < 0.20 ? 15.0 : 10.0;
      s.componentScores['MA50'] = p; total += p;
    }

    if (maxPossible >= 60) {
      s.score = ((total / maxPossible) * 100).round();
      s.decision = switch (s.score!) { >= 75 => Decision.buy, >= 55 => Decision.staged, >= 35 => Decision.wait, _ => Decision.noEntry };
    }
  }
}

class Backtester {
  static Future<BacktestResult> run({void Function(String)? onProgress}) async {
    onProgress?.call('در حال دریافت لیست سهام...');
    final market = await Tsetmc.marketWatch();
    if (market.isEmpty) return const BacktestResult(observations: 0, periodDesc: 'ارتباط با سرور برقرار نشد');

    final entries = market.entries.toList()..sort((a, b) => (Tsetmc.n(b.value['qtTotVal']) ?? 0).compareTo(Tsetmc.n(a.value['qtTotVal']) ?? 0));
    final sample = entries.take(15).toList(); // کاهش به ۱۵ سهم برای سرعت و جلوگیری از بلاک شدن
    final histories = <String, List<Bar>>{};

    for (var i = 0; i < sample.length; i++) {
      final insCode = (sample[i].value['insCode'] ?? sample[i].value['InsCode'] ?? '') as String;
      onProgress?.call('دریافت تاریخچه ${sample[i].key}...');
      if (insCode.isNotEmpty) {
        final bars = await Tsetmc.history(insCode);
        if (bars.length >= 100) histories[sample[i].key] = bars;
      }
      await Future.delayed(const Duration(milliseconds: 500)); // تاخیر بیشتر
    }
    
    if (histories.isEmpty) return const BacktestResult(observations: 0, periodDesc: 'داده تاریخی یافت نشد');

    final pes = market.values.map((v) => Tsetmc.n(v['pe'] ?? v['Pe'])).where((p) => p != null && p > 0 && p < 100).cast<double>().toList()..sort();
    final medianPe = pes.isEmpty ? 10.0 : pes[pes.length ~/ 2];

    final observations = <_Obs>[];
    final today = DateTime.now();

    for (final entry in histories.entries) {
      final bars = entry.value;
      for (var m = 1; m <= 6; m++) {
        final cutoff = today.subtract(Duration(days: m * 30));
        final past = bars.where((b) => b.date.isBefore(cutoff)).toList();
        final future = bars.where((b) => b.date.isAfter(cutoff) && b.date.isBefore(cutoff.add(const Duration(days: 35)))).toList();
        if (past.length < 60 || future.isEmpty) continue;

        final startPrice = past.last.close;
        final forwardReturn = (future.last.close - startPrice) / startPrice;

        final tempStock = Stock(symbol: entry.key, market: Market.bourse, close: startPrice)
          ..momentum3m = Indicators.momentum3m(past)
          ..distance52w = Indicators.distance52w(past)
          ..rsi = Indicators.rsi(past)
          ..ma50 = Indicators.sma(past, 50);

        Scorer6.score(tempStock, medianPe);
        if (tempStock.score != null) observations.add(_Obs(score: tempStock.score!.toDouble(), forwardReturn: forwardReturn));
      }
    }

    if (observations.length < 10) return BacktestResult(observations: observations.length, periodDesc: 'داده کافی برای تحلیل وجود ندارد');

    final xs = observations.map((o) => o.score).toList();
    final ys = observations.map((o) => o.forwardReturn).toList();
    final mx = xs.reduce((a, b) => a + b) / xs.length;
    final my = ys.reduce((a, b) => a + b) / ys.length;
    double num = 0, dx2 = 0, dy2 = 0;
    for (var i = 0; i < xs.length; i++) { num += (xs[i]-mx)*(ys[i]-my); dx2 += (xs[i]-mx)*(xs[i]-mx); dy2 += (ys[i]-my)*(ys[i]-my); }
    final corr = (dx2 == 0 || dy2 == 0) ? 0.0 : num / math.sqrt(dx2 * dy2);

    return BacktestResult(observations: observations.length, correlation: corr, periodDesc: 'بر اساس ${sample.length} سهم');
  }
}

class _Obs { final double score, forwardReturn; const _Obs({required this.score, required this.forwardReturn}); }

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
  List<Stock> _stocks = []; bool _loading = false; String _stage = '';

  Future<void> _fetch() async {
    setState(() { _loading = true; _stage = 'دریافت اطلاعات...'; });
    final market = await Tsetmc.marketWatch();
    if (market.isEmpty) { setState(() { _loading = false; _stage = 'سرور پاسخ نداد. اینترنت را بررسی کنید.'; }); return; }

    final stocks = <Stock>[];
    for (final e in market.entries) {
      stocks.add(Stock(symbol: e.key, companyName: (e.value['lvc'] ?? e.value['Lvc']), insCode: (e.value['insCode'] ?? e.value['InsCode'] ?? ''),
        market: switch (e.value['_market']) { 0 => Market.bourse, 1 => Market.fars, 2 => Market.paye, _ => Market.unknown },
        close: Tsetmc.n(e.value['pDrCotVal']), value: Tsetmc.n(e.value['qtTotVal']), volume: Tsetmc.n(e.value['qtTotTran']), pe: Tsetmc.n(e.value['pe'] ?? e.value['Pe'])));
    }

    final pes = stocks.map((s) => s.pe).where((p) => p != null && p > 0 && p < 100).cast<double>().toList()..sort();
    final medianPe = pes.isEmpty ? 10.0 : pes[pes.length ~/ 2];
    for (final s in stocks) { Scorer6.score(s, medianPe); }

    stocks.sort((a, b) => (b.score ?? -1).compareTo(a.score ?? -1));
    setState(() { _stocks = stocks; _loading = false; });
  }

  @override Widget build(BuildContext context) {
    if (_loading) return Center(child: CircularProgressIndicator());
    if (_stocks.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.cloud_download, size: 80, color: Colors.grey), const SizedBox(height: 16),
      Text(_stage, style: const TextStyle(color: Colors.red)), const SizedBox(height: 16),
      FilledButton(onPressed: _fetch, child: const Text('دریافت اطلاعات بازار')),
    ]));

    return ListView.builder(itemCount: _stocks.length, itemBuilder: (_, i) {
      final s = _stocks[i];
      return Card(margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: ListTile(
        title: Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(s.companyName ?? '', style: const TextStyle(fontSize: 11)),
        trailing: Text(s.score != null ? '${s.score} / 100' : '—', style: TextStyle(fontWeight: FontWeight.bold, color: (s.score ?? 0) >= 55 ? Colors.green : Colors.orange)),
      ));
    });
  }
}

class BacktestTab extends StatefulWidget {
  const BacktestTab({super.key});
  @override State<BacktestTab> createState() => _BacktestTabState();
}

class _BacktestTabState extends State<BacktestTab> {
  BacktestResult? _res; bool _run = false; String _st = '';

  Future<void> _do() async {
    setState(() { _run = true; _st = 'شروع...'; });
    _res = await Backtester.run(onProgress: (s) { if (mounted) setState(() => _st = s); });
    if (mounted) setState(() => _run = false);
  }

  @override Widget build(BuildContext context) {
    if (_run) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const CircularProgressIndicator(), const SizedBox(height: 16), Text(_st)]));
    if (_res == null) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.science, size: 80, color: Colors.grey), const SizedBox(height: 24),
      const Text('بک‌تست سیستم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 24),
      FilledButton(onPressed: _do, child: const Text('شروع تست')),
    ]));
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(_res!.hasPredictivePower ? Icons.check_circle : Icons.warning, size: 80, color: _res!.hasPredictivePower ? Colors.green : Colors.red),
      const SizedBox(height: 16),
      Text(_res!.hasPredictivePower ? 'سیستم معتبر است' : 'سیستم ضعیف است', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _res!.hasPredictivePower ? Colors.green : Colors.red)),
      const SizedBox(height: 8),
      Text('همبستگی: ${_res!.correlation?.toStringAsFixed(3) ?? "بدون داده"}', style: const TextStyle(fontSize: 16)),
      const SizedBox(height: 8),
      Text(_res!.periodDesc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      const SizedBox(height: 24),
      OutlinedButton(onPressed: _do, child: const Text('اجرای مجدد')),
    ]));
  }
}
