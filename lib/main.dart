import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

void main() {
  runApp(const App());
}

// ═══════════════ دیتابیس سبد و بنیادی هلدینگ‌ها و شرکت‌ها ═══════════════
final Map<String, Map<String, dynamic>> smartData = {
  'ونیکی': {'isHold': true, 'totalShares': 100000000000.0, 'portfolio': {'فملی': 19500000000.0, 'شفنت': 1500000000.0, 'وغدیر': 400000000.0}},
  'وبانک': {'isHold': true, 'totalShares': 40000000000.0, 'portfolio': {'فولاد': 3000000000.0, 'فملی': 2000000000.0, 'شپنا': 5000000000.0}},
  'وامید': {'isHold': true, 'totalShares': 15000000000.0, 'portfolio': {'فولاد': 1500000000.0, 'شتران': 2000000000.0}},
  'شستا': {'isHold': true, 'totalShares': 300000000000.0, 'portfolio': {'فملی': 5000000000.0, 'شپنا': 3000000000.0}},
  'فولاد': {'isHold': false, 'roe': 18.5, 'de': 0.8},
  'فملی': {'isHold': false, 'roe': 22.0, 'de': 0.5},
  'وبملت': {'isHold': false, 'roe': 25.0, 'de': 1.2},
  'شپدیس': {'isHold': false, 'roe': 28.0, 'de': 0.4},
  'شپنا': {'isHold': false, 'roe': 15.0, 'de': 0.9},
  'تاپیکو': {'isHold': false, 'roe': 12.0, 'de': 1.1},
  'خودرو': {'isHold': false, 'roe': 5.0, 'de': 2.5},
  'شتران': {'isHold': false, 'roe': 10.0, 'de': 1.5},
  'تاصیکو': {'isHold': false, 'roe': 20.0, 'de': 0.6},
  'دلر': {'isHold': false, 'roe': 32.0, 'de': 0.3},
  'سشرق': {'isHold': false, 'roe': 16.0, 'de': 0.7},
  'وبصادر': {'isHold': false, 'roe': 12.0, 'de': 1.4},
  'وتجارت': {'isHold': false, 'roe': 8.0, 'de': 1.8},
};

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تاپ‌سیگنال پرو',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0ea5e9), brightness: Brightness.dark),
      ),
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _stocks = [];
  bool _loading = true;
  String _status = 'در حال اتصال به بازار...';

  @override
  void initState() {
    super.initState();
    _analyzeMarket();
  }

  Future<void> _analyzeMarket() async {
    setState(() {
      _loading = true;
      _status = 'دریافت داده‌های بازار...';
    });

    try {
      final httpClient = HttpClient();
      httpClient.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
      final client = IOClient(httpClient);

      final Map<String, Map<String, dynamic>> allData = {};

      // دریافت بورس (0) و فرابورس (1)
      for (final m in [0, 1]) {
        try {
          final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=$m&paperTypes%5B0%5D=1&showTraded=true');
          final res = await client.get(url, headers: {'User-Agent': 'Mozilla/5.0', 'Accept': 'application/json'}).timeout(const Duration(seconds: 25));
          if (res.statusCode == 200) {
            final data = jsonDecode(utf8.decode(res.bodyBytes));
            final List rows = data['marketwatch'] ?? [];
            for (var row in rows) {
              final sym = row['lva']?.toString() ?? '';
              if (sym.isNotEmpty) allData[sym] = row;
            }
          }
        } catch (e) { continue; }
      }

      if (allData.isEmpty) {
        setState(() { _loading = false; _status = 'ارتباط با سرور برقرار نشد. اینترنت را بررسی کنید.'; });
        return;
      }

      final Map<String, double> priceMap = {};
      allData.forEach((sym, row) {
        final c = double.tryParse(row['pDrCotVal']?.toString() ?? '0') ?? 0;
        if (c > 0) priceMap[sym] = c;
      });

      final List<Map<String, dynamic>> validStocks = [];

      allData.forEach((sym, row) {
        // فیلتر حق تقدم و اوراق
        if (sym.startsWith('ض') || sym.startsWith('ط') || sym.startsWith('ح')) return;
        
        final val = double.tryParse(row['qtTotVal']?.toString() ?? '0') ?? 0;
        // فیلتر سهم‌هایی که اصلاً معامله نشده‌اند
        if (val <= 0) return;

        final pe = double.tryParse(row['pe']?.toString() ?? '0') ?? 0;
        final close = double.tryParse(row['pDrCotVal']?.toString() ?? '0') ?? 0;
        final isHold = smartData.containsKey(sym) && (smartData[sym]!['isHold'] as bool);
        
        double? pNav;
        if (isHold) {
          double pVal = 0;
          final port = smartData[sym]!['portfolio'] as Map<String, double>;
          port.forEach((asset, shares) { pVal += (priceMap[asset] ?? 0) * shares; });
          final mCap = close * (smartData[sym]!['totalShares'] as double);
          if (pVal > 0) pNav = mCap / pVal;
        }

        validStocks.add({
          'symbol': sym,
          'name': row['lvc']?.toString() ?? '',
          'close': close,
          'val': val,
          'pe': pe,
          'isHold': isHold,
          'pNav': pNav,
          'roe': smartData[sym]?['roe'] ?? 10.0,
          'de': smartData[sym]?['de'] ?? 1.5,
          'rsi': 50.0,
          'macd': 0.0,
        });
      });

      // مرتب‌سازی اولیه بر اساس ارزش معاملات (نقدشوندگی) برای انتخاب ۲۵ سهم اصلی بازار
      validStocks.sort((a, b) => (b['val'] as double).compareTo(a['val'] as double));
      final top25 = validStocks.take(25).toList();

      // محاسبه RSI و MACD برای ۲۵ سهم برتر
      for (var i = 0; i < top25.length; i++) {
        final s = top25[i];
        setState(() => _status = 'تحلیل تکنیکال ${s['symbol']} (${i + 1}/25)...');
        
        final sym = s['symbol'];
        final insCodeRow = allData[sym];
        final insCode = insCodeRow?['insCode']?.toString() ?? '';
        
        double rsi = 50.0;
        double macd = 0.0, signal = 0.0;
        
        if (insCode.isNotEmpty) {
          try {
            final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDailyList/$insCode/300');
            final res = await client.get(url, headers: {'User-Agent': 'Mozilla/5.0'}).timeout(const Duration(seconds: 15));
            if (res.statusCode == 200) {
              final data = jsonDecode(utf8.decode(res.bodyBytes));
              final List rows = data['closingPriceDaily'] ?? [];
              final prices = rows.map((r) => double.tryParse(r['pDrCotVal']?.toString() ?? '0') ?? 0).where((p) => p > 0).toList().reversed.toList();
              
              if (prices.length > 35) {
                // RSI
                double gains = 0, losses = 0;
                for (int j = prices.length - 14; j < prices.length; j++) {
                  double diff = prices[j] - prices[j - 1];
                  if (diff >= 0) gains += diff; else losses -= diff;
                }
                double avgG = gains / 14, avgL = losses / 14;
                rsi = avgL == 0 ? 100 : 100 - (100 / (1 + (avgG / avgL)));

                // MACD
                List<double> ema(List<double> p, int period) {
                  double k = 2 / (period + 1); List<double> e = [p[0]];
                  for (int j = 1; j < p.length; j++) e.add((p[j] * k) + (e.last * (1 - k)));
                  return e;
                }
                final e12 = ema(prices, 12);
                final e26 = ema(prices, 26);
                final macdLine = List.generate(prices.length, (j) => e12[j] - e26[j]);
                final sigLine = ema(macdLine, 9);
                macd = macdLine.last;
                signal = sigLine.last;
              }
            }
          } catch (_) {}
          await Future.delayed(const Duration(milliseconds: 250)); 
        }

        s['rsi'] = rsi;
        s['macd'] = macd;
        s['macd_signal'] = signal;

        // محاسبه امتیاز ۷۰ (بنیادی) + ۳۰ (تکنیکال)
        double fScore = 0, tScore = 0;

        if (s['isHold']) {
          final pNav = s['pNav'] as double?;
          if (pNav != null) {
            if (pNav < 0.5) fScore += 70;
            else if (pNav < 0.65) fScore += 50;
            else if (pNav < 0.8) fScore += 30;
            else fScore += 10;
          }
        } else {
          final pe = s['pe'] as double;
          final roe = s['roe'] as double;
          final de = s['de'] as double;
          
          if (pe > 0 && pe < 6) fScore += 30;
          else if (pe >= 6 && pe < 12) fScore += 20;
          else if (pe >= 12 && pe < 20) fScore += 10;

          if (roe >= 25) fScore += 20;
          else if (roe >= 15) fScore += 15;
          else if (roe >= 10) fScore += 5;

          if (de <= 0.8) fScore += 20;
          else if (de <= 1.5) fScore += 10;
        }

        if (rsi >= 40 && rsi <= 60) tScore += 15;
        else if (rsi >= 30 && rsi < 40) tScore += 10;
        if (macd > signal) tScore += 15;

        s['finalScore'] = (fScore + tScore).round();
      }

      // مرتب‌سازی نهایی بر اساس امتیاز
      top25.sort((a, b) => (b['finalScore'] as int).compareTo(a['finalScore'] as int));
      setState(() { _stocks = top25; _loading = false; _status = ''; });

    } catch (e) {
      setState(() { _loading = false; _status = 'خطا: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تاپ‌سیگنال پرو', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loading ? null : _analyzeMarket)],
      ),
      body: _loading
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const CircularProgressIndicator(color: Colors.blue), const SizedBox(height: 20), Text(_status, style: const TextStyle(fontWeight: FontWeight.bold))]))
          : _stocks.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(_status, style: const TextStyle(color: Colors.red)), const SizedBox(height: 20), ElevatedButton(onPressed: _analyzeMarket, child: const Text('تلاش مجدد'))]))
              : Column(
                  children: [
                    Container(
                      width: double.infinity, color: Colors.blue.withOpacity(0.15), padding: const EdgeInsets.all(12),
                      child: const Text('🏆 ۲۵ سهم برتر بازار (امتیاز ۷۰ بنیادی + ۳۰ تکنیکال)', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.blue, fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _stocks.length,
                        itemBuilder: (context, index) {
                          final s = _stocks[index];
                          final isHold = s['isHold'] as bool;
                          final score = s['finalScore'] as int;
                          
                          Color scoreColor = Colors.red;
                          String decision = 'عدم ورود';
                          if (score >= 75) { scoreColor = Colors.green; decision = 'خرید قوی'; }
                          else if (score >= 55) { scoreColor = Colors.lightGreen; decision = 'خرید'; }
                          else if (score >= 35) { scoreColor = Colors.orange; decision = 'انتظار'; }

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _showDetails(s),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(s['symbol'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                              const SizedBox(width: 8),
                                              if (isHold)
                                                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.indigo, borderRadius: BorderRadius.circular(4)), child: const Text('هلدینگ', style: TextStyle(fontSize: 10, color: Colors.white))),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          if (isHold)
                                            Text('P/NAV: ${s['pNav'] != null ? "${(s['pNav'] * 100).toStringAsFixed(0)}٪" : "-"} | RSI: ${s['rsi'].toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: Colors.grey))
                                          else
                                            Text('P/E: ${s['pe'] == 0 ? "-" : s['pe'].toStringAsFixed(1)} | ROE: ${s['roe'].toStringAsFixed(0)}٪ | RSI: ${s['rsi'].toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(decision, style: TextStyle(color: scoreColor, fontSize: 13, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        // رفع مشکل برعکس نمایش داده شدن امتیاز
                                        Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text('$score / 100', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: scoreColor)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  void _showDetails(Map<String, dynamic> s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(s['symbol'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.blue.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                child: Text('امتیاز: ${s['finalScore']}/100', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16)),
              ),
            ]),
            const Divider(height: 32),
            _buildDetailRow('قیمت پایانی', '${s['close'].toStringAsFixed(0)} ریال'),
            if (s['isHold']) _buildDetailRow('نسبت P/NAV', '${(s['pNav'] * 100).toStringAsFixed(1)}٪') else ...[
              _buildDetailRow('نسبت P/E', '${s['pe'].toStringAsFixed(1)}'),
              _buildDetailRow('بازده حقوق صاحبان (ROE)', '${s['roe'].toStringAsFixed(1)}٪'),
              _buildDetailRow('نسبت بدهی (D/E)', '${s['de'].toStringAsFixed(2)}'),
            ],
            _buildDetailRow('RSI (14)', s['rsi'].toStringAsFixed(1)),
            _buildDetailRow('وضعیت MACD', s['macd'] > s['macd_signal'] ? 'سیگنال مثبت (خرید)' : 'سیگنال منفی (فروش)', color: s['macd'] > s['macd_signal'] ? Colors.green : Colors.red),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15, color: Colors.grey)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color ?? Colors.white)),
        ],
      ),
    );
  }
}
