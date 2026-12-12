import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const App());

// ═══════════════ دیتابیس سبد و اطلاعات هلدینگ‌ها ═══════════════
// تعداد کل سهام (totalShares) برای محاسبه دقیق ارزش بازار (Market Cap)
final Map<String, Map<String, dynamic>> holdingsData = {
  'ونیکی': {
    'totalShares': 100000000000.0,
    'portfolio': {'فملی': 19500000000.0, 'شفنت': 1500000000.0, 'وغدیر': 400000000.0, 'وپاسار': 700000000.0},
  },
  'وبانک': {
    'totalShares': 40000000000.0,
    'portfolio': {'فولاد': 3000000000.0, 'فملی': 2000000000.0, 'شپنا': 5000000000.0},
  },
  'وامید': {
    'totalShares': 15000000000.0,
    'portfolio': {'فولاد': 1500000000.0, 'شتران': 2000000000.0},
  },
  'شستا': {
    'totalShares': 300000000000.0,
    'portfolio': {'فملی': 5000000000.0, 'شپنا': 3000000000.0, 'تاپیکو': 1000000000.0},
  },
};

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
  final double? close, value, volume, pe, eps;
  
  double? roe;
  double? deRatio;
  bool isHolding = false;
  double? pNav;
  
  double fundamentalScore = 0;
  double technicalScore = 0;
  int? finalScore;
  
  String decisionText = 'در انتظار تحلیل';
  Color decisionColor = Colors.grey;

  Stock({
    required this.symbol, this.companyName, this.insCode,
    required this.market,
    this.close, this.value, this.volume, this.pe, this.eps,
  });

  Map<String, dynamic> toJson() => {
    'symbol': symbol, 'companyName': companyName, 'insCode': insCode,
    'market': market.index, 'close': close, 'value': value,
    'volume': volume, 'pe': pe, 'eps': eps,
    'roe': roe, 'deRatio': deRatio, 'isHolding': isHolding, 'pNav': pNav,
    'fundamentalScore': fundamentalScore, 'technicalScore': technicalScore,
    'finalScore': finalScore, 'decisionText': decisionText, 'decisionColor': decisionColor.value,
  };

  factory Stock.fromJson(Map<String, dynamic> j) => Stock(
    symbol: j['symbol'], companyName: j['companyName'], insCode: j['insCode'],
    market: Market.values[j['market'] as int],
    close: (j['close'] as num?)?.toDouble(),
    value: (j['value'] as num?)?.toDouble(),
    volume: (j['volume'] as num?)?.toDouble(),
    pe: (j['pe'] as num?)?.toDouble(),
    eps: (j['eps'] as num?)?.toDouble(),
  )..roe = (j['roe'] as num?)?.toDouble()
   ..deRatio = (j['deRatio'] as num?)?.toDouble()
   ..isHolding = j['isHolding'] ?? false
   ..pNav = (j['pNav'] as num?)?.toDouble()
   ..fundamentalScore = (j['fundamentalScore'] as num?)?.toDouble() ?? 0
   ..technicalScore = (j['technicalScore'] as num?)?.toDouble() ?? 0
   ..finalScore = j['finalScore'] as int?
   ..decisionText = j['decisionText'] ?? 'در انتظار تحلیل'
   ..decisionColor = Color(j['decisionColor'] ?? Colors.grey.value);
}

// ═══════════════ API و محاسبات ═══════════════

class Tsetmc {
  static const _h = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Referer': 'https://www.tsetmc.com/',
  };

  static http.Client get _client {
    final httpClient = HttpClient();
    httpClient.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    return IOClient(httpClient);
  }

  static Future<Map<String, Map<String, dynamic>>> marketWatch() async {
    final combined = <String, Map<String, dynamic>>{};
    for (final m in [0, 1]) { 
      try {
        final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=$m&paperTypes%5B0%5D=1&showTraded=true');
        final r = await _client.get(url, headers: _h).timeout(const Duration(seconds: 20));
        if (r.statusCode == 200) {
          final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
          final rows = (data['marketwatch'] ?? data['MarketWatch'] ?? []) as List;
          for (final row in rows) {
            final x = row as Map<String, dynamic>;
            final sym = (x['lva'] ?? x['Lva'] ?? '') as String;
            if (sym.isEmpty || sym.startsWith('ض') || sym.startsWith('ط') || sym.startsWith('ح')) continue;
            combined[sym] = {...x, '_market': m};
          }
        }
      } catch (e) { continue; }
    }
    return combined;
  }

  static Future<({double? roe, double? de})> fetchFundamentalsAuto(String insCode) async {
    try {
      final url = Uri.parse('https://cdn.tsetmc.com/api/Financial/GetFinancialStatements/$insCode');
      final r = await _client.get(url, headers: _h).timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) return (roe: null, de: null);
      
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      final statements = (data['financialStatements'] ?? []) as List;
      if (statements.isEmpty) return (roe: null, de: null);

      final latest = statements.first; 
      final items = (latest['financialItems'] ?? []) as List;
      
      double? netIncome, equity, liabilities;
      for (var item in items) {
        final title = item['title'].toString();
        final val = n(item['value']);
        if (title.contains('سود (زیان) خالص') || title.contains('سود خالص')) netIncome = val;
        if (title.contains('جمع حقوق مالکانه') || title.contains('جمع حقوق صاحبان سهام')) equity = val;
        if (title.contains('جمع بدهی‌ها')) liabilities = val;
      }
      
      if (netIncome != null && equity != null && equity > 0) {
        return (roe: (netIncome / equity) * 100, de: (liabilities ?? 0) / equity);
      }
      return (roe: null, de: null);
    } catch (e) { return (roe: null, de: null); }
  }

  static Future<List<double>> fetchHistoryPrices(String insCode) async {
    try {
      final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDailyList/$insCode/300');
      final r = await _client.get(url, headers: _h).timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) return [];
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      final rows = (data['closingPriceDaily'] ?? []) as List;
      final prices = <double>[];
      for (final row in rows) {
        final close = n(row['pDrCotVal']);
        if (close != null && close > 0) prices.add(close);
      }
      return prices.reversed.toList();
    } catch (_) { return []; }
  }

  static double? n(Object? v) {
    if (v == null) return null;
    final d = double.tryParse(v.toString());
    if (d == null || d == 0 || d.isNaN || d.isInfinite) return null;
    return d;
  }
}

class Indicators {
  static double? calculateRSI(List<double> prices, {int period = 14}) {
    if (prices.length < period + 1) return null;
    double gains = 0, losses = 0;
    for (int i = prices.length - period; i < prices.length; i++) {
      double diff = prices[i] - prices[i - 1];
      if (diff >= 0) gains += diff; else losses -= diff;
    }
    double avgGain = gains / period, avgLoss = losses / period;
    if (avgLoss == 0) return 100.0;
    return 100 - (100 / (1 + (avgGain / avgLoss)));
  }

  static ({double macd, double signal})? calculateMACD(List<double> prices) {
    if (prices.length < 35) return null;
    List<double> ema(List<double> p, int period) {
      double k = 2 / (period + 1); List<double> emaValues = [p[0]];
      for (int i = 1; i < p.length; i++) { emaValues.add((p[i] * k) + (emaValues.last * (1 - k))); }
      return emaValues;
    }
    List<double> ema12 = ema(prices, 12), ema26 = ema(prices, 26);
    List<double> macdLine = List.generate(prices.length, (i) => ema12[i] - ema26[i]);
    return (macd: macdLine.last, signal: ema(macdLine, 9).last);
  }
}

class Scorer {
  static void calculateFinalScore(Stock s, double? rsi, bool isMacdPositive) {
    double fScore = 0;

    if (s.isHolding) {
      if (s.pNav != null) {
        if (s.pNav! < 0.5) fScore += 50;
        else if (s.pNav! < 0.6) fScore += 35;
        else if (s.pNav! < 0.75) fScore += 20;
        else fScore += 5;
      }
      if (s.roe != null && s.roe! >= 10) fScore += 20;
    } else {
      if (s.roe != null) {
        if (s.roe! >= 20) fScore += 30;
        else if (s.roe! >= 15) fScore += 20;
        else if (s.roe! >= 10) fScore += 10;
      }
      if (s.deRatio != null) {
        if (s.deRatio! <= 1.0) fScore += 20;
        else if (s.deRatio! <= 2.0) fScore += 10;
      }
      if (s.pe != null) {
        if (s.pe! > 0 && s.pe! < 7) fScore += 20;
        else if (s.pe! >= 7 && s.pe! < 15) fScore += 10;
      }
    }
    s.fundamentalScore = fScore;

    double tScore = 0;
    if (rsi != null) {
      if (rsi >= 40 && rsi <= 60) tScore += 15;
      else if (rsi >= 30 && rsi < 40) tScore += 10;
      else if (rsi > 60 && rsi <= 70) tScore += 5;
    }
    if (isMacdPositive) tScore += 15;
    s.technicalScore = tScore;

    s.finalScore = (s.fundamentalScore + s.technicalScore).round();
    if (s.finalScore! >= 80) { s.decisionText = 'خرید قوی'; s.decisionColor = Colors.green; }
    else if (s.finalScore! >= 60) { s.decisionText = 'خرید'; s.decisionColor = Colors.lightGreen; }
    else if (s.finalScore! >= 40) { s.decisionText = 'انتظار'; s.decisionColor = Colors.orange; }
    else { s.decisionText = 'عدم ورود'; s.decisionColor = Colors.red; }
  }
}

// ═══════════════ رابط کاربری ═══════════════

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'تاپ‌سیگنال خودکار', debugShowCheckedModeBanner: false,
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
  bool _loading = true; // از همان ابتدا لودینگ فعال است
  String _stage = 'در حال آماده‌سازی سیستم...';
  String? _errorMessage;
  bool _isAutoUpdated = false;

  @override
  void initState() { 
    super.initState(); 
    // اجرای خودکار در پس‌زمینه بدون نیاز به دکمه
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAllData();
    });
  }

  Future<void> _fetchAllData() async {
    setState(() { _loading = true; _stage = 'اتصال به سرور بورس...'; _errorMessage = null; });
    try {
      final market = await Tsetmc.marketWatch();
      if (market.isEmpty) {
        setState(() { _loading = false; _errorMessage = 'ارتباط با سرور بورس برقرار نشد. اینترنت را بررسی کنید.'; });
        return;
      }

      final stocks = <Stock>[];
      final priceMap = <String, double>{};

      // استخراج قیمت‌ها برای محاسبه NAV
      for (final e in market.entries) {
        final close = Tsetmc.n(e.value['pDrCotVal']);
        if (close != null) priceMap[e.key] = close;
      }

      for (final e in market.entries) {
        final isHold = holdingsData.containsKey(e.key);
        double? calculatedPnav;

        // محاسبه دقیق NAV برای هلدینگ‌ها
        if (isHold) {
          double portfolioValue = 0;
          final portfolio = holdingsData[e.key]!['portfolio'] as Map<String, double>;
          portfolio.forEach((assetSym, shares) {
            final assetPrice = priceMap[assetSym] ?? 0;
            portfolioValue += assetPrice * shares;
          });
          
          final totalShares = holdingsData[e.key]!['totalShares'] as double;
          final marketCap = (Tsetmc.n(e.value['pDrCotVal']) ?? 0) * totalShares;
          if (portfolioValue > 0) {
            calculatedPnav = marketCap / portfolioValue;
          }
        }

        stocks.add(Stock(
          symbol: e.key, companyName: (e.value['lvc'] ?? e.value['Lvc']), 
          insCode: (e.value['insCode'] ?? e.value['InsCode'] ?? ''),
          market: switch (e.value['_market']) { 0 => Market.bourse, 1 => Market.fars, _ => Market.unknown },
          close: Tsetmc.n(e.value['pDrCotVal']), value: Tsetmc.n(e.value['qtTotVal']), 
          volume: Tsetmc.n(e.value['qtTotTran']), pe: Tsetmc.n(e.value['pe'] ?? e.value['Pe']),
          eps: Tsetmc.n(e.value['eps'] ?? e.value['Eps'])
        )..isHolding = isHold
         ..pNav = calculatedPnav;
      }

      stocks.sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));
      final top20 = stocks.take(20).toList();

      for (var i = 0; i < top20.length; i++) {
        final s = top20[i];
        if (s.insCode == null || s.insCode!.isEmpty) continue;
        
        if (mounted) setState(() => _stage = 'تحلیل ${s.isHolding ? "هلدینگ" : "شرکت"} ${s.symbol} (${i + 1}/20)...');
        
        final fund = await Tsetmc.fetchFundamentalsAuto(s.insCode!);
        s.roe = fund.roe;
        s.deRatio = fund.de;
        
        final prices = await Tsetmc.fetchHistoryPrices(s.insCode!);
        double? rsi;
        bool isMacdPos = false;
        if (prices.length > 35) {
          rsi = Indicators.calculateRSI(prices);
          final macdRes = Indicators.calculateMACD(prices);
          if (macdRes != null) isMacdPos = macdRes.macd > macdRes.signal;
        }

        Scorer.calculateFinalScore(s, rsi, isMacdPos);
        await Future.delayed(const Duration(milliseconds: 500)); 
      }

      top20.sort((a, b) {
        final c = (b.finalScore ?? -1).compareTo(a.finalScore ?? -1);
        return c != 0 ? c : a.symbol.compareTo(b.symbol);
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_stocks', jsonEncode(top20.map((e) => e.toJson()).toList()));
      await prefs.setString('last_fundamental_update', DateTime.now().toIso8601String());
      
      if (mounted) {
        setState(() { _stocks = top20; _loading = false; _isAutoUpdated = true; _stage = ''; });
      }
      
    } catch (e) {
      if (mounted) setState(() { _loading = false; _errorMessage = 'خطا در تحلیل: ${e.toString()}'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تاپ‌سیگنال خودکار'), centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loading ? null : _fetchAllData)],
      ),
      body: _loading 
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, 
              children: [
                const CircularProgressIndicator(color: Colors.green), 
                const SizedBox(height: 24), 
                Text(_stage, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                const Text('لطفاً صبر کنید...', style: TextStyle(fontSize: 12, color: Colors.grey))
              ]
            )
          )
        : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, 
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 60), 
                    const SizedBox(height: 16), 
                    Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold), textAlign: TextAlign.center), 
                    const SizedBox(height: 24), 
                    FilledButton.icon(onPressed: _fetchAllData, icon: const Icon(Icons.refresh), label: const Text('تلاش مجدد'))
                  ]
                )
              )
            )
          : Column(
              children: [
                if (_isAutoUpdated)
                  Container(
                    width: double.infinity, color: Colors.green.withOpacity(0.15), padding: const EdgeInsets.all(8),
                    child: const Text('✅ تحلیل هلدینگ‌ها (NAV) و شرکت‌ها به‌صورت خودکار انجام شد.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchAllData,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: _stocks.length,
                      itemBuilder: (_, i) {
                        final s = _stocks[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: ListTile(
                            title: Row(children: [
                              Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              if (s.isHolding) 
                                Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.indigo, borderRadius: BorderRadius.circular(4)), child: const Text('هلدینگ', style: TextStyle(fontSize: 9, color: Colors.white))),
                              const Spacer(),
                              Text(s.decisionText, style: TextStyle(color: s.decisionColor, fontSize: 12, fontWeight: FontWeight.bold)),
                            ]),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: s.isHolding 
                                ? Text('P/NAV: ${s.pNav != null ? "${(s.pNav! * 100).toStringAsFixed(0)}٪" : "در حال محاسبه"} | قیمت: ${s.close?.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))
                                : Text('P/E: ${s.pe?.toStringAsFixed(1) ?? "—"} | ROE: ${s.roe?.toStringAsFixed(1) ?? "—"}% | D/E: ${s.deRatio?.toStringAsFixed(2) ?? "—"}', style: const TextStyle(fontSize: 11)),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${s.finalScore ?? 0}/100', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text('بنیادی: ${s.fundamentalScore.toInt()} | تکنیکال: ${s.technicalScore.toInt()}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
