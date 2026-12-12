import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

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

  Stock({
    required this.symbol, this.companyName, this.insCode,
    required this.market,
    this.close, this.value, this.volume, this.pe,
    this.historyDays = 0,
  });
}

class Tsetmc {
  static const _h = {
    'User-Agent': 'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Referer': 'https://www.tsetmc.com/',
  };

  // کلاینت دور زدن خطای SSL (تحریم)
  static http.Client get _client {
    final httpClient = HttpClient();
    httpClient.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    return IOClient(httpClient);
  }

  static Future<({Map<String, Map<String, dynamic>> data, String? error})> marketWatch() async {
    final combined = <String, Map<String, dynamic>>{};
    String? finalError;
    
    for (final m in [0, 1, 2]) { // 0=بورس, 1=فرابورس, 2=پایه
      try {
        final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=$m&paperTypes%5B0%5D=1&showTraded=true');
        final r = await _client.get(url, headers: _h).timeout(const Duration(seconds: 20));
        
        if (r.statusCode == 200) {
          final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
          final rows = (data['marketwatch'] ?? data['MarketWatch'] ?? []) as List;
          for (final row in rows) {
            final x = row as Map<String, dynamic>;
            final sym = (x['lva'] ?? x['Lva'] ?? '') as String;
            if (sym.isNotEmpty) combined[sym] = {...x, '_market': m};
          }
        }
      } catch (e) {
        finalError = 'خطای شبکه: $e';
      }
    }
    return (data: combined, error: finalError);
  }

  static Future<List<Bar>> history(String insCode) async {
    try {
      final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDailyList/$insCode/300');
      final r = await _client.get(url, headers: _h).timeout(const Duration(seconds: 20));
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

class Scorer {
  static void score(Stock s, double marketMedianPe) {
    double total = 0;
    
    // ۱. P/E (۲۰ امتیاز)
    if (s.pe != null && s.pe! > 0 && marketMedianPe > 0) {
      final ratio = s.pe! / marketMedianPe;
      if (ratio < 0.5) total += 20;
      else if (ratio < 0.75) total += 15;
      else if (ratio < 1.0) total += 10;
      else if (ratio < 1.5) total += 5;
    }
    
    // ۲. مومنتوم ۳ ماهه (۲۰ امتیاز)
    if (s.momentum3m != null) {
      final m = s.momentum3m!;
      if (m > 0.30) total += 20;
      else if (m > 0.15) total += 15;
      else if (m > 0.05) total += 10;
      else if (m > 0) total += 5;
    }
    
    // ۳. نقدشوندگی (۲۰ امتیاز)
    if (s.value != null) {
      if (s.value! > 1e11) total += 20;
      else if (s.value! > 2e10) total += 15;
      else if (s.value! > 5e9) total += 10;
      else if (s.value! > 1e9) total += 5;
    }
    
    // ۴. فاصله از سقف ۵۲ هفته (۱۵ امتیاز)
    if (s.distance52w != null) {
      final d = s.distance52w!;
      if (d < 0.03) total += 15;
      else if (d < 0.10) total += 12;
      else if (d < 0.20) total += 8;
      else if (d < 0.35) total += 4;
    }
    
    // ۵. RSI (۱۵ امتیاز)
    if (s.rsi != null) {
      final r = s.rsi!;
      if (r >= 40 && r <= 60) total += 15;
      else if (r >= 30 && r < 40) total += 12;
      else if (r > 60 && r <= 70) total += 10;
      else if (r > 70 && r <= 80) total += 5;
      else if (r >= 25 && r < 30) total += 8;
    }
    
    // ۶. روند MA50 (۱۰ امتیاز)
    if (s.ma50 != null && s.close != null) {
      final above = s.close! > s.ma50!;
      if (above) {
        final gap = (s.close! - s.ma50!) / s.ma50!;
        total += gap < 0.20 ? 10 : 6;
      }
    }

    s.score = total.round();
    if (s.score! >= 75) s.decision = Decision.buy;
    else if (s.score! >= 55) s.decision = Decision.staged;
    else if (s.score! >= 35) s.decision = Decision.wait;
    else s.decision = Decision.noEntry;
  }
}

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
  List<Stock> _stocks = []; 
  bool _loading = false; 
  String _stage = '';

  Future<void> _fetch() async {
    setState(() { _loading = true; _stage = 'دریافت لیست سهام...'; });
    
    try {
      final res = await Tsetmc.marketWatch();
      final market = res.data;
      
      if (market.isEmpty) { 
        setState(() { _loading = false; _stage = res.error ?? 'سرور پاسخ نداد.'; }); 
        return; 
      }

      final stocks = <Stock>[];
      for (final e in market.entries) {
        stocks.add(Stock(
          symbol: e.key, 
          companyName: (e.value['lvc'] ?? e.value['Lvc']), 
          insCode: (e.value['insCode'] ?? e.value['InsCode'] ?? ''),
          market: switch (e.value['_market']) { 0 => Market.bourse, 1 => Market.fars, 2 => Market.paye, _ => Market.unknown },
          close: Tsetmc.n(e.value['pDrCotVal']), 
          value: Tsetmc.n(e.value['qtTotVal']), 
          volume: Tsetmc.n(e.value['qtTotTran']), 
          pe: Tsetmc.n(e.value['pe'] ?? e.value['Pe'])
        ));
      }

      final pes = stocks.map((s) => s.pe).where((p) => p != null && p > 0 && p < 100).cast<double>().toList()..sort();
      final medianPe = pes.isEmpty ? 10.0 : pes[pes.length ~/ 2];

      // فیلتر کردن ۵۰ سهم برتر برای دریافت تاریخچه و اندیکاتور
      stocks.sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));
      final target = stocks.take(50).toList();

      for (var i = 0; i < target.length; i++) {
        final s = target[i];
        if (s.insCode == null || s.insCode!.isEmpty) continue;
        if (mounted) setState(() => _stage = 'تحلیل تکنیکال ${s.symbol} (${i + 1}/${target.length})');
        
        final bars = await Tsetmc.history(s.insCode!);
        if (bars.length >= 60) {
          s.historyDays = bars.length;
          s.momentum3m = Indicators.momentum3m(bars);
          s.distance52w = Indicators.distance52w(bars);
          s.rsi = Indicators.rsi(bars);
          s.ma50 = Indicators.sma(bars, 50);
        }
        await Future.delayed(const Duration(milliseconds: 200)); // تاخیر برای بلاک نشدن
      }

      for (final s in stocks) { Scorer.score(s, medianPe); }

      stocks.sort((a, b) => (b.score ?? -1).compareTo(a.score ?? -1));
      setState(() { _stocks = stocks; _loading = false; });
      
    } catch (e) {
      setState(() { _loading = false; _stage = 'خطا: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تاپ‌سیگنال ۲.۰'), centerTitle: true),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.green),
            const SizedBox(height: 24),
            Text(_stage, style: const TextStyle(fontSize: 14)),
          ],
        ),
      );
    }
    
    if (_stocks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_download, size: 80, color: Colors.grey),
              const SizedBox(height: 24),
              if (_stage.isNotEmpty) 
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Text(
                    _stage, 
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              FilledButton.icon(
                onPressed: _fetch, 
                icon: const Icon(Icons.download), 
                label: const Text('دریافت و تحلیل بازار')
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _stocks.length, 
      itemBuilder: (_, i) {
        final s = _stocks[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            title: Row(
              children: [
                Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: s.market.color, borderRadius: BorderRadius.circular(4)),
                  child: Text(s.market.fa, style: const TextStyle(fontSize: 10, color: Colors.white)),
                ),
              ],
            ),
            subtitle: Text(s.companyName ?? '', style: const TextStyle(fontSize: 12)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: s.decision != null ? s.decision!.color.withOpacity(.2) : Colors.grey.withOpacity(.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    s.decision != null ? s.decision!.fa : 'نامشخص',
                    style: TextStyle(fontSize: 10, color: s.decision != null ? s.decision!.color : Colors.grey, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 4),
                Text('${s.score ?? 0} / 100', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: (s.score ?? 0) >= 60 ? Colors.green : Colors.orange)),
              ],
            ),
          ),
        );
      },
    );
  }
}
