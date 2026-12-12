import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const App());

// ═══════════════ مدل‌ها ═══════════════

enum Market { bourse, fars, paye, unknown }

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

class Stock {
  final String symbol;
  final String? companyName, insCode;
  final Market market;
  final double? close, value, volume, pe;
  int? score;

  Stock({
    required this.symbol, this.companyName, this.insCode,
    required this.market,
    this.close, this.value, this.volume, this.pe,
  });
}

class Tsetmc {
  static const _h = {
    'User-Agent': 'Mozilla/5.0 (Linux; Android 10; SM-G973F) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Referer': 'https://www.tsetmc.com/',
  };

  static Future<({Map<String, Map<String, dynamic>> data, String? error})> marketWatch() async {
    final combined = <String, Map<String, dynamic>>{};
    String? finalError;
    
    for (final m in [0, 1, 2]) {
      try {
        final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=$m&paperTypes%5B0%5D=1&showTraded=true');
        
        // استفاده از تایم‌اوت ۳۰ ثانیه برای اینترنت‌های کند
        final r = await http.get(url, headers: _h).timeout(const Duration(seconds: 30));
        
        if (r.statusCode == 200) {
          final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
          final rows = (data['marketwatch'] ?? data['MarketWatch'] ?? []) as List;
          for (final row in rows) {
            final x = row as Map<String, dynamic>;
            final sym = (x['lva'] ?? x['Lva'] ?? '') as String;
            if (sym.isNotEmpty) combined[sym] = {...x, '_market': m};
          }
        } else {
          finalError = 'خطای سرور: کد ${r.statusCode}';
        }
      } on TimeoutException {
        finalError = 'زمان پاسخگویی سرور به پایان رسید. اینترنت شما کند است یا سرور شلوغ است.';
      } catch (e) {
        finalError = 'خطای شبکه: $e';
      }
    }
    return (data: combined, error: finalError);
  }

  static double? n(Object? v) {
    if (v == null) return null;
    final d = double.tryParse(v.toString());
    return d == null || d == 0 ? null : d;
  }
}

class Scorer {
  static void score(Stock s, double medianPe) {
    int score = 0;
    
    // ۱. P/E (حداکثر ۳۰ امتیاز)
    if (s.pe != null && s.pe! > 0) {
      if (s.pe! < medianPe * 0.7) score += 30;
      else if (s.pe! < medianPe) score += 20;
      else if (s.pe! < medianPe * 1.5) score += 10;
    }

    // ۲. نقدشوندگی (حداکثر ۳۰ امتیاز)
    if (s.value != null) {
      if (s.value! > 1e11) score += 30;      // بالای ۱۰ هزار میلیارد ریال
      else if (s.value! > 2e10) score += 20; // بالای ۲ هزار میلیارد ریال
      else if (s.value! > 5e9) score += 10;  // بالای ۵۰۰ میلیارد ریال
    }

    // ۳. وضعیت قیمت (حداکثر ۴۰ امتیاز)
    if (s.close != null && s.value != null && s.volume != null) {
      // فاکتور ساده برای حجم
      if (s.volume! > 1e6) score += 20;
      // اگر ارزش معاملات بالا باشه یعنی خریدار هست
      if (s.value! > 1e10) score += 20;
    }

    s.score = score;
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
  String _errorMessage = '';

  Future<void> _fetch() async {
    setState(() { _loading = true; _errorMessage = ''; });
    
    try {
      final res = await Tsetmc.marketWatch();
      final market = res.data;
      
      if (market.isEmpty) { 
        setState(() { 
          _loading = false; 
          _errorMessage = res.error ?? 'اطلاعاتی از سرور دریافت نشد (سرور خالی بود).'; 
        }); 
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
      
      for (final s in stocks) { Scorer.score(s, medianPe); }

      stocks.sort((a, b) => (b.score ?? -1).compareTo(a.score ?? -1));
      setState(() { _stocks = stocks; _loading = false; });
      
    } catch (e) {
      setState(() { _loading = false; _errorMessage = 'خطای غیرمنتظره: $e'; });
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
      return const Center(child: CircularProgressIndicator(color: Colors.green));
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
              if (_errorMessage.isNotEmpty) 
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Text(
                    _errorMessage, 
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              FilledButton.icon(
                onPressed: _fetch, 
                icon: const Icon(Icons.download), 
                label: const Text('دریافت اطلاعات بازار')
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
                Text('${s.score ?? 0} / 100', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: (s.score ?? 0) >= 60 ? Colors.green : Colors.orange)),
                Text(s.close != null ? 'قیمت: ${s.close!.toStringAsFixed(0)}' : '', style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        );
      },
    );
  }
}
