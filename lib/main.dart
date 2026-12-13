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

// ═══════════════ دیتابیس سبد هلدینگ‌ها ═══════════════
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

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تاپ‌سیگنال خودکار',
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF22C55E),
          brightness: Brightness.dark,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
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
  List<Map<String, dynamic>> _analyzedStocks = [];
  bool _loading = true;
  String _status = 'اتصال به سرور بورس...';

  @override
  void initState() {
    super.initState();
    _fetchAndAnalyze();
  }

  Future<void> _fetchAndAnalyze() async {
    setState(() {
      _loading = true;
      _status = 'دریافت لیست سهام...';
    });

    try {
      final httpClient = HttpClient();
      httpClient.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
      final client = IOClient(httpClient);

      final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=0&paperTypes%5B0%5D=1&showTraded=true');
      final response = await client.get(url, headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        setState(() {
          _loading = false;
          _status = 'خطای سرور: ${response.statusCode}';
        });
        return;
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final List rows = data['marketwatch'] ?? [];
      
      // ۱. استخراج قیمت‌ها برای محاسبه NAV
      final Map<String, double> priceMap = {};
      for (var row in rows) {
        final sym = row['lva']?.toString() ?? '';
        final close = double.tryParse(row['pDrCotVal']?.toString() ?? '0') ?? 0;
        if (sym.isNotEmpty && close > 0) {
          priceMap[sym] = close;
        }
      }

      final List<Map<String, dynamic>> tempStocks = [];

      // ۲. پردازش سهام و فیلتر کردن اوراق
      for (var row in rows) {
        final sym = row['lva']?.toString() ?? '';
        if (sym.isEmpty || sym.startsWith('ض') || sym.startsWith('ط') || sym.startsWith('ح')) {
          continue;
        }

        final close = double.tryParse(row['pDrCotVal']?.toString() ?? '0') ?? 0;
        final val = double.tryParse(row['qtTotVal']?.toString() ?? '0') ?? 0;
        final pe = double.tryParse(row['pe']?.toString() ?? '0') ?? 0;
        
        bool isHold = holdingsData.containsKey(sym);
        double? pNav;

        // محاسبه NAV برای هلدینگ‌ها
        if (isHold) {
          double portfolioValue = 0;
          final portfolio = holdingsData[sym]!['portfolio'] as Map<String, double>;
          portfolio.forEach((assetSym, shares) {
            final assetPrice = priceMap[assetSym] ?? 0;
            portfolioValue += assetPrice * shares;
          });
          
          final totalShares = holdingsData[sym]!['totalShares'] as double;
          final marketCap = close * totalShares;
          if (portfolioValue > 0) {
            pNav = marketCap / portfolioValue;
          }
        }

        // امتیازدهی ساده
        int score = 0;
        if (isHold && pNav != null) {
          if (pNav < 0.5) score += 80;
          else if (pNav < 0.6) score += 60;
          else if (pNav < 0.75) score += 40;
          else score += 10;
        } else {
          if (pe > 0 && pe < 7) score += 40;
          else if (pe >= 7 && pe < 15) score += 20;
          
          if (val > 1e11) score += 40;
          else if (val > 2e10) score += 20;
        }

        String decision = 'انتظار';
        Color color = Colors.orange;
        if (score >= 70) { decision = 'خرید قوی'; color = Colors.green; }
        else if (score >= 50) { decision = 'خرید'; color = Colors.lightGreen; }
        else if (score < 30) { decision = 'عدم ورود'; color = Colors.red; }

        tempStocks.add({
          'symbol': sym,
          'name': row['lvc']?.toString() ?? '',
          'close': close,
          'value': val,
          'pe': pe,
          'isHold': isHold,
          'pNav': pNav,
          'score': score,
          'decision': decision,
          'color': color,
        });
      }

      // ۳. مرتب‌سازی بر اساس ارزش معاملات (نقدشوندگی) و انتخاب ۲۰ سهم برتر
      tempStocks.sort((a, b) => (b['value'] as double).compareTo(a['value'] as double));
      final top20 = tempStocks.take(20).toList();

      // ۴. مرتب‌سازی نهایی بر اساس امتیاز
      top20.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));

      setState(() {
        _analyzedStocks = top20;
        _loading = false;
      });

    } catch (e) {
      setState(() {
        _loading = false;
        _status = 'خطا: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تاپ‌سیگنال خودکار'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _fetchAndAnalyze,
          )
        ],
      ),
      body: _loading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.green),
                  const SizedBox(height: 24),
                  Text(_status, style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            )
          : _analyzedStocks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 60),
                      const SizedBox(height: 16),
                      Text(_status, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchAndAnalyze,
                        child: const Text('تلاش مجدد'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Container(
                      width: double.infinity,
                      color: Colors.green.withOpacity(0.15),
                      padding: const EdgeInsets.all(8),
                      child: const Text(
                        '✅ ۲۰ سهم برتر (با محاسبه NAV هلدینگ‌ها)',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _analyzedStocks.length,
                        itemBuilder: (context, index) {
                          final s = _analyzedStocks[index];
                          final isHold = s['isHold'] as bool;
                          
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            child: ListTile(
                              title: Row(
                                children: [
                                  Text(
                                    s['symbol'],
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  if (isHold)
                                    Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.indigo,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'هلدینگ',
                                        style: TextStyle(fontSize: 9, color: Colors.white),
                                      ),
                                    ),
                                  const Spacer(),
                                  Text(
                                    s['decision'],
                                    style: TextStyle(color: s['color'], fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: isHold
                                    ? Text(
                                        'P/NAV: ${s['pNav'] != null ? "${(s['pNav'] * 100).toStringAsFixed(0)}٪" : "در حال محاسبه"} | قیمت: ${s['close'].toStringAsFixed(0)}',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                      )
                                    : Text(
                                        'P/E: ${s['pe'] == 0 ? "-" : s['pe'].toStringAsFixed(1)} | ارزش معاملات: ${((s['value'] as double) / 1e10).toStringAsFixed(0)} همت',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                              ),
                              trailing: Text(
                                '${s['score']} / 100',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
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
}
