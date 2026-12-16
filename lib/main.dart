import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

void main() => runApp(const App());

// ═══════ دیتابیس بنیادی ۵۶ سهم بازار (۱۲ گروه) ═══════
final Map<String, Map<String, dynamic>> smartData = {
  // هلدینگ‌ها (۴)
  'ونیکی': {'isHold': true, 'totalShares': 100000000000.0, 'portfolio': {'فملی': 19500000000.0, 'شفنت': 1500000000.0, 'وغدیر': 400000000.0}, 'roe': 16.0, 'de': 0.7, 'margin': 65, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 65, 'export': 0, 'recv': 25, 'industry': 'سرمایه‌گذاری'},
  'وبانک': {'isHold': true, 'totalShares': 40000000000.0, 'portfolio': {'فولاد': 3000000000.0, 'فملی': 2000000000.0, 'شپنا': 5000000000.0}, 'roe': 14.0, 'de': 0.9, 'margin': 70, 'salesGrowth': 50, 'profitGrowth': 60, 'div': 45, 'export': 0, 'recv': 30, 'industry': 'سرمایه‌گذاری'},
  'وامید': {'isHold': true, 'totalShares': 15000000000.0, 'portfolio': {'فولاد': 1500000000.0, 'شتران': 2000000000.0}, 'roe': 18.0, 'de': 0.8, 'margin': 60, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 55, 'export': 0, 'recv': 20, 'industry': 'سرمایه‌گذاری'},
  'شستا': {'isHold': true, 'totalShares': 300000000000.0, 'portfolio': {'فملی': 5000000000.0, 'شپنا': 3000000000.0}, 'roe': 10.0, 'de': 1.0, 'margin': 60, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 35, 'export': 5, 'recv': 40, 'industry': 'سرمایه‌گذاری'},
  // فلزات اساسی و معدنی (۱۱)
  'فملی': {'isHold': false, 'roe': 22.0, 'de': 0.5, 'margin': 52, 'salesGrowth': 109, 'profitGrowth': 142, 'div': 25, 'export': 18, 'recv': 77, 'industry': 'فلزات اساسی'},
  'فولاد': {'isHold': false, 'roe': 18.5, 'de': 0.8, 'margin': 25, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 30, 'export': 25, 'recv': 45, 'industry': 'فلزات اساسی'},
  'فخوز': {'isHold': false, 'roe': 15.0, 'de': 1.0, 'margin': 18, 'salesGrowth': 20, 'profitGrowth': 15, 'div': 30, 'export': 20, 'recv': 55, 'industry': 'فلزات اساسی'},
  'فخاس': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 28, 'salesGrowth': 28, 'profitGrowth': 22, 'div': 40, 'export': 20, 'recv': 50, 'industry': 'فلزات اساسی'},
  'فاسمین': {'isHold': false, 'roe': 15.0, 'de': 0.8, 'margin': 20, 'salesGrowth': 22, 'profitGrowth': 18, 'div': 35, 'export': 15, 'recv': 55, 'industry': 'فلزات اساسی'},
  'کاوه': {'isHold': false, 'roe': 20.0, 'de': 0.7, 'margin': 22, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 40, 'export': 30, 'recv': 50, 'industry': 'فلزات اساسی'},
  'ذوب': {'isHold': false, 'roe': 5.0, 'de': 2.0, 'margin': 8, 'salesGrowth': 20, 'profitGrowth': 15, 'div': 10, 'export': 15, 'recv': 70, 'industry': 'فلزات اساسی'},
  'کگل': {'isHold': false, 'roe': 20.0, 'de': 0.7, 'margin': 35, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 45, 'export': 30, 'recv': 40, 'industry': 'معدنی'},
  'کچاد': {'isHold': false, 'roe': 22.0, 'de': 0.5, 'margin': 40, 'salesGrowth': 30, 'profitGrowth': 28, 'div': 50, 'export': 35, 'recv': 35, 'industry': 'معدنی'},
  'باما': {'isHold': false, 'roe': 25.0, 'de': 0.5, 'margin': 35, 'salesGrowth': 40, 'profitGrowth': 50, 'div': 30, 'export': 20, 'recv': 45, 'industry': 'معدنی'},
  'کانسار': {'isHold': false, 'roe': 20.0, 'de': 0.6, 'margin': 28, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 25, 'export': 10, 'recv': 55, 'industry': 'معدنی'},
  // بانک‌ها (۷)
  'وبملت': {'isHold': false, 'roe': 25.0, 'de': 1.2, 'margin': 35, 'salesGrowth': 60, 'profitGrowth': 55, 'div': 40, 'export': 0, 'recv': 90, 'industry': 'بانک'},
  'وبصادر': {'isHold': false, 'roe': 12.0, 'de': 1.4, 'margin': 30, 'salesGrowth': 45, 'profitGrowth': 40, 'div': 35, 'export': 0, 'recv': 85, 'industry': 'بانک'},
  'وتجارت': {'isHold': false, 'roe': 8.0, 'de': 1.8, 'margin': 15, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 20, 'export': 0, 'recv': 95, 'industry': 'بانک'},
  'وپاسار': {'isHold': false, 'roe': 18.0, 'de': 1.3, 'margin': 32, 'salesGrowth': 50, 'profitGrowth': 45, 'div': 35, 'export': 0, 'recv': 85, 'industry': 'بانک'},
  'ونوین': {'isHold': false, 'roe': 16.0, 'de': 1.2, 'margin': 30, 'salesGrowth': 45, 'profitGrowth': 40, 'div': 30, 'export': 0, 'recv': 80, 'industry': 'بانک'},
  'وکار': {'isHold': false, 'roe': 20.0, 'de': 1.1, 'margin': 28, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 30, 'export': 0, 'recv': 75, 'industry': 'بانک'},
  'وپست': {'isHold': false, 'roe': 8.0, 'de': 1.8, 'margin': 15, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 15, 'export': 0, 'recv': 90, 'industry': 'بانک'},
  // پتروشیمی (۸)
  'شپدیس': {'isHold': false, 'roe': 28.0, 'de': 0.4, 'margin': 45, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 60, 'export': 65, 'recv': 30, 'industry': 'پتروشیمی'},
  'فارس': {'isHold': false, 'roe': 14.0, 'de': 0.9, 'margin': 25, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 55, 'export': 45, 'recv': 40, 'industry': 'پتروشیمی'},
  'نوری': {'isHold': false, 'roe': 20.0, 'de': 0.6, 'margin': 15, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 35, 'export': 20, 'recv': 60, 'industry': 'پتروشیمی'},
  'پارس': {'isHold': false, 'roe': 25.0, 'de': 0.3, 'margin': 42, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 60, 'export': 60, 'recv': 35, 'industry': 'پتروشیمی'},
  'کرماشا': {'isHold': false, 'roe': 22.0, 'de': 0.4, 'margin': 38, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 55, 'export': 50, 'recv': 40, 'industry': 'پتروشیمی'},
  'شفن': {'isHold': false, 'roe': 20.0, 'de': 0.5, 'margin': 35, 'salesGrowth': 28, 'profitGrowth': 22, 'div': 45, 'export': 45, 'recv': 45, 'industry': 'پتروشیمی'},
  'شیراز': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 30, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 50, 'export': 40, 'recv': 50, 'industry': 'پتروشیمی'},
  'زاگرس': {'isHold': false, 'roe': 30.0, 'de': 0.4, 'margin': 45, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 70, 'export': 70, 'recv': 30, 'industry': 'پتروشیمی'},
  // پالایشی (۴)
  'شپنا': {'isHold': false, 'roe': 15.0, 'de': 0.9, 'margin': 12, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 50, 'export': 40, 'recv': 50, 'industry': 'پالایشی'},
  'شبندر': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 15, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 50, 'export': 40, 'recv': 45, 'industry': 'پالایشی'},
  'شتران': {'isHold': false, 'roe': 10.0, 'de': 1.5, 'margin': 8, 'salesGrowth': 20, 'profitGrowth': 15, 'div': 40, 'export': 35, 'recv': 55, 'industry': 'پالایشی'},
  'شبریز': {'isHold': false, 'roe': 16.0, 'de': 0.7, 'margin': 10, 'salesGrowth': 28, 'profitGrowth': 22, 'div': 45, 'export': 35, 'recv': 55, 'industry': 'پالایشی'},
  // خودرو (۳)
  'خودرو': {'isHold': false, 'roe': 5.0, 'de': 2.5, 'margin': -1, 'salesGrowth': 40, 'profitGrowth': 10, 'div': 0, 'export': 0, 'recv': 120, 'industry': 'خودرو'},
  'خساپا': {'isHold': false, 'roe': 3.0, 'de': 3.0, 'margin': -2, 'salesGrowth': 30, 'profitGrowth': 5, 'div': 0, 'export': 0, 'recv': 130, 'industry': 'خودرو'},
  'زامیاد': {'isHold': false, 'roe': 10.0, 'de': 1.2, 'margin': 12, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 20, 'export': 5, 'recv': 80, 'industry': 'خودرو'},
  // سرمایه‌گذاری (۴)
  'تاپیکو': {'isHold': false, 'roe': 12.0, 'de': 1.1, 'margin': 30, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 55, 'export': 40, 'recv': 60, 'industry': 'سرمایه‌گذاری'},
  'تاصیکو': {'isHold': false, 'roe': 20.0, 'de': 0.6, 'margin': 40, 'salesGrowth': 50, 'profitGrowth': 45, 'div': 35, 'export': 30, 'recv': 40, 'industry': 'سرمایه‌گذاری'},
  'ومعادن': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 70, 'salesGrowth': 40, 'profitGrowth': 30, 'div': 50, 'export': 0, 'recv': 30, 'industry': 'سرمایه‌گذاری'},
  'وغدیر': {'isHold': false, 'roe': 15.0, 'de': 0.9, 'margin': 65, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 50, 'export': 0, 'recv': 35, 'industry': 'سرمایه‌گذاری'},
  // دارو (۳)
  'دلر': {'isHold': false, 'roe': 32.0, 'de': 0.3, 'margin': 30, 'salesGrowth': 157, 'profitGrowth': 340, 'div': 45, 'export': 20, 'recv': 60, 'industry': 'دارو'},
  'دارو': {'isHold': false, 'roe': 20.0, 'de': 0.4, 'margin': 30, 'salesGrowth': 60, 'profitGrowth': 80, 'div': 40, 'export': 15, 'recv': 70, 'industry': 'دارو'},
  'دیران': {'isHold': false, 'roe': 22.0, 'de': 0.35, 'margin': 32, 'salesGrowth': 55, 'profitGrowth': 70, 'div': 45, 'export': 20, 'recv': 65, 'industry': 'دارو'},
  // سیمان (۴)
  'سشرق': {'isHold': false, 'roe': 16.0, 'de': 0.7, 'margin': 20, 'salesGrowth': 60, 'profitGrowth': 105, 'div': 35, 'export': 5, 'recv': 70, 'industry': 'سیمان'},
  'سرود': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 22, 'salesGrowth': 55, 'profitGrowth': 90, 'div': 30, 'export': 5, 'recv': 60, 'industry': 'سیمان'},
  'سپاها': {'isHold': false, 'roe': 20.0, 'de': 0.5, 'margin': 25, 'salesGrowth': 50, 'profitGrowth': 85, 'div': 35, 'export': 10, 'recv': 55, 'industry': 'سیمان'},
  'سخزر': {'isHold': false, 'roe': 15.0, 'de': 0.7, 'margin': 18, 'salesGrowth': 45, 'profitGrowth': 70, 'div': 25, 'export': 5, 'recv': 65, 'industry': 'سیمان'},
  // غذایی (۲)
  'غدیس': {'isHold': false, 'roe': 18.0, 'de': 0.5, 'margin': 20, 'salesGrowth': 35, 'profitGrowth': 40, 'div': 40, 'export': 15, 'recv': 80, 'industry': 'غذایی'},
  'غپینو': {'isHold': false, 'roe': 15.0, 'de': 0.6, 'margin': 20, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 30, 'export': 10, 'recv': 75, 'industry': 'غذایی'},
  // مخابرات (۲)
  'همراه': {'isHold': false, 'roe': 22.0, 'de': 0.3, 'margin': 35, 'salesGrowth': 20, 'profitGrowth': 18, 'div': 70, 'export': 0, 'recv': 30, 'industry': 'مخابرات'},
  'اخابر': {'isHold': false, 'roe': 12.0, 'de': 0.8, 'margin': 25, 'salesGrowth': 15, 'profitGrowth': 12, 'div': 50, 'export': 0, 'recv': 45, 'industry': 'مخابرات'},
  // فناوری اطلاعات و ماشین‌آلات (۴)
  'آپ': {'isHold': false, 'roe': 35.0, 'de': 0.3, 'margin': 15, 'salesGrowth': 40, 'profitGrowth': 50, 'div': 60, 'export': 0, 'recv': 40, 'industry': 'فناوری اطلاعات'},
  'توسن': {'isHold': false, 'roe': 18.0, 'de': 0.4, 'margin': 18, 'salesGrowth': 45, 'profitGrowth': 40, 'div': 30, 'export': 5, 'recv': 60, 'industry': 'فناوری اطلاعات'},
  'رانفور': {'isHold': false, 'roe': 25.0, 'de': 0.3, 'margin': 20, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 45, 'export': 5, 'recv': 50, 'industry': 'فناوری اطلاعات'},
  'تایرا': {'isHold': false, 'roe': 22.0, 'de': 0.4, 'margin': 18, 'salesGrowth': 35, 'profitGrowth': 40, 'div': 35, 'export': 10, 'recv': 55, 'industry': 'ماشین‌آلات'},
};

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تاپ‌سیگنال',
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
          seedColor: const Color(0xFF0ea5e9),
          brightness: Brightness.dark,
        ),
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
  String _status = 'در حال اتصال به بورس...';
  int _tabIndex = 0;
  String _industryFilter = 'همه';

  @override
  void initState() {
    super.initState();
    _analyzeMarket();
  }

  double? _getDouble(Map<String, dynamic> row, List<String> keys) {
    for (final k in keys) {
      final v = row[k];
      if (v == null) continue;
      final d = double.tryParse(v.toString());
      if (d != null && d > 0 && !d.isNaN && !d.isInfinite) return d;
    }
    return null;
  }

  Future<void> _analyzeMarket() async {
    setState(() { _loading = true; _status = 'دریافت داده‌های بازار...'; });
    try {
      final httpClient = HttpClient();
      httpClient.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
      final client = IOClient(httpClient);
      final Map<String, Map<String, dynamic>> allData = {};

      for (final m in [0, 1]) {
        try {
          final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=$m&paperTypes%5B0%5D=1&showTraded=true');
          final res = await client.get(url, headers: {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
            'Accept': 'application/json',
            'Referer': 'https://www.tsetmc.com/',
          }).timeout(const Duration(seconds: 15));
          if (res.statusCode == 200) {
            final data = jsonDecode(utf8.decode(res.bodyBytes));
            final List rows = data['marketwatch'] ?? data['MarketWatch'] ?? [];
            for (var row in rows) {
              final sym = row['lva']?.toString() ?? '';
              if (sym.isNotEmpty) allData[sym] = Map<String, dynamic>.from(row);
            }
          }
        } catch (_) {}
      }

      if (allData.isEmpty) {
        setState(() { _loading = false; _status = 'ارتباط با سرور برقرار نشد. اینترنت را بررسی کنید.'; });
        return;
      }

      final Map<String, double> priceMap = {};
      allData.forEach((sym, row) {
        final c = _getDouble(row, ['pcl', 'pDrCotVal', 'pc', 'pdv', 'py']);
        if (c != null) priceMap[sym] = c;
      });

      final List<Map<String, dynamic>> validStocks = [];

      allData.forEach((sym, row) {
        if (sym.isEmpty) return;
        if (sym.startsWith('ض') || sym.startsWith('ط') || sym.startsWith('ح')) return;
        if (sym.startsWith('اراد')) return;
        if (RegExp(r'\d$').hasMatch(sym)) return;
        if (RegExp(r'^\d+$').hasMatch(sym)) return;
        if (sym.contains('-')) return;
        if (sym.contains('صکوک')) return;
        if (sym.contains('اجاره')) return;

        final val = _getDouble(row, ['qtc', 'qtTotVal', 'qTotCap']) ?? 0;
        final close = _getDouble(row, ['pcl', 'pDrCotVal', 'pc', 'pdv', 'py']);
        final pe = double.tryParse(row['pe']?.toString() ?? '0') ?? 0;

        if (val < 1e8) return;
        if (close == null || close <= 0) return;

        final data = smartData[sym];
        final isHold = (data != null) && (data['isHold'] == true);
        double? pNav;
        if (isHold && data != null) {
          double pVal = 0;
          final port = data['portfolio'] as Map<String, double>;
          port.forEach((asset, shares) { pVal += (priceMap[asset] ?? 0) * shares; });
          final mCap = close * (data['totalShares'] as double);
          if (pVal > 0) pNav = mCap / pVal;
        }

        validStocks.add({
          'symbol': sym, 'close': close, 'val': val, 'pe': pe,
          'isHold': isHold, 'pNav': pNav, 'data': data,
          'hasFundamental': data != null,
          'insCode': row['insCode']?.toString() ?? '',
          'rsi': 50.0, 'macd': 0.0, 'macd_signal': 0.0,
          'fundamentalScore': 0.0, 'technicalScore': 0.0, 'finalScore': 0,
          'fundamentalRank': 0, 'inTop20': false,
        });
      });

      if (validStocks.isEmpty) {
        setState(() { _loading = false; _status = 'هیچ سهم معتبری با معامله امروز یافت نشد.'; });
        return;
      }

      validStocks.sort((a, b) => (b['val'] as double).compareTo(a['val'] as double));
      // ⭐ تغییر: از ۲۵ به ۶۰ سهم — پوشش همه ۱۲ گروه
      final topStocks = validStocks.take(60).toList();

      // ═══ دریافت تاریخچه در بچ‌های ۱۵تایی برای جلوگیری از بلاک ═══
      final needHistory = topStocks.take(40).toList();
      for (var i = 0; i < needHistory.length; i += 15) {
        final batch = needHistory.skip(i).take(15).toList();
        setState(() => _status = 'تحلیل تکنیکال (${i + 1} تا ${(i + batch.length)} از ${needHistory.length})...');
        await Future.wait(batch.map((s) async {
          final insCode = s['insCode'] as String;
          if (insCode.isEmpty) return;
          try {
            final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDailyList/$insCode/300');
            final res = await client.get(url, headers: {'User-Agent': 'Mozilla/5.0'}).timeout(const Duration(seconds: 10));
            if (res.statusCode == 200) {
              final data = jsonDecode(utf8.decode(res.bodyBytes));
              final List rows = data['closingPriceDaily'] ?? [];
              final prices = rows.map((r) => double.tryParse(r['pDrCotVal']?.toString() ?? r['pcl']?.toString() ?? '0') ?? 0).where((p) => p > 0).toList().reversed.toList();
              if (prices.length > 35) {
                double gains = 0, losses = 0;
                for (int j = prices.length - 14; j < prices.length; j++) {
                  double diff = prices[j] - prices[j - 1];
                  if (diff >= 0) gains += diff; else losses -= diff;
                }
                double avgG = gains / 14, avgL = losses / 14;
                s['rsi'] = avgL == 0 ? 100.0 : 100 - (100 / (1 + (avgG / avgL)));
                List<double> ema(List<double> p, int period) {
                  double k = 2 / (period + 1);
                  List<double> e = [p[0]];
                  for (int j = 1; j < p.length; j++) e.add((p[j] * k) + (e.last * (1 - k)));
                  return e;
                }
                final e12 = ema(prices, 12);
                final e26 = ema(prices, 26);
                final macdLine = List.generate(prices.length, (j) => e12[j] - e26[j]);
                final sigLine = ema(macdLine, 9);
                s['macd'] = macdLine.last;
                s['macd_signal'] = sigLine.last;
              }
            }
          } catch (_) {}
        }));
        if (i + 15 < needHistory.length) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      // ═══ محاسبه امتیاز ═══
      for (var s in topStocks) {
        final data = s['data'] as Map<String, dynamic>?;
        final pe = s['pe'] as double;
        final isHold = s['isHold'] as bool;
        double fScore = 0;

        if (data != null) {
          if (isHold) {
            final pNav = s['pNav'] as double?;
            if (pNav != null) {
              if (pNav < 0.5) fScore += 55;
              else if (pNav < 0.65) fScore += 40;
              else if (pNav < 0.8) fScore += 25;
              else fScore += 10;
            }
            final roe = (data['roe'] as num?)?.toDouble() ?? 0;
            if (roe >= 20) fScore += 15;
            else if (roe >= 15) fScore += 10;
            else if (roe >= 10) fScore += 5;
          } else {
            if (pe > 0 && pe < 6) fScore += 20;
            else if (pe >= 6 && pe < 12) fScore += 15;
            else if (pe >= 12 && pe < 20) fScore += 8;
            final roe = (data['roe'] as num?)?.toDouble() ?? 0;
            if (roe >= 25) fScore += 15;
            else if (roe >= 15) fScore += 10;
            else if (roe >= 10) fScore += 5;
            final de = (data['de'] as num?)?.toDouble() ?? 99;
            if (de <= 0.5) fScore += 10;
            else if (de <= 1.0) fScore += 7;
            else if (de <= 1.5) fScore += 4;
            final m = (data['margin'] as num?)?.toDouble() ?? 0;
            if (m >= 30) fScore += 10;
            else if (m >= 15) fScore += 7;
            else if (m >= 5) fScore += 4;
            final sg = (data['salesGrowth'] as num?)?.toDouble() ?? 0;
            if (sg >= 50) fScore += 8;
            else if (sg >= 20) fScore += 5;
            else if (sg >= 0) fScore += 3;
            final div = (data['div'] as num?)?.toDouble() ?? 0;
            if (div >= 40) fScore += 4;
            else if (div >= 20) fScore += 2;
            final exp = (data['export'] as num?)?.toDouble() ?? 0;
            if (exp >= 30) fScore += 3;
            else if (exp >= 15) fScore += 1.5;
          }
        }
        s['fundamentalScore'] = fScore;

        double tScore = 0;
        final rsi = s['rsi'] as double;
        if (rsi >= 40 && rsi <= 60) tScore += 15;
        else if (rsi >= 30 && rsi < 40) tScore += 10;
        if ((s['macd'] as double) > (s['macd_signal'] as double)) tScore += 15;
        s['technicalScore'] = tScore;
        s['finalScore'] = (fScore + tScore).round();
      }

      // ═══ رتبه‌بندی بنیادی ═══
      final withFund = topStocks.where((s) => s['hasFundamental'] == true).toList();
      withFund.sort((a, b) => (b['fundamentalScore'] as double).compareTo(a['fundamentalScore'] as double));
      for (int i = 0; i < withFund.length; i++) {
        withFund[i]['fundamentalRank'] = i + 1;
        withFund[i]['inTop20'] = i < 20;
      }

      setState(() { _stocks = topStocks; _loading = false; _status = ''; });
    } catch (e) {
      setState(() { _loading = false; _status = 'خطا: $e'; });
    }
  }

  List<String> _getIndustries() {
    final set = <String>{};
    for (var s in _stocks) {
      final data = s['data'];
      if (data != null && data['industry'] != null) {
        set.add(data['industry'].toString());
      }
    }
    final list = set.toList()..sort();
    return ['همه', ...list];
  }

  List<Map<String, dynamic>> _getFiltered() {
    var list = _stocks.where((s) {
      if (_industryFilter == 'همه') return true;
      final data = s['data'];
      return data != null && data['industry'] == _industryFilter;
    }).toList();

    if (_tabIndex == 0) {
      list.sort((a, b) => (b['finalScore'] as int).compareTo(a['finalScore'] as int));
    } else {
      list.sort((a, b) => (b['fundamentalScore'] as double).compareTo(a['fundamentalScore'] as double));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تاپ‌سیگنال', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loading ? null : _analyzeMarket)],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const CircularProgressIndicator(color: Colors.blue),
        const SizedBox(height: 20),
        Text(_status, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]));
    }
    if (_stocks.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.error_outline, color: Colors.red, size: 60),
        const SizedBox(height: 16),
        Padding(padding: const EdgeInsets.all(20), child: Text(_status, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center)),
        ElevatedButton(onPressed: _analyzeMarket, child: const Text('تلاش مجدد')),
      ]));
    }

    final industries = _getIndustries();
    final filteredStocks = _getFiltered();
    final withFundCount = _stocks.where((x) => x['hasFundamental'] == true).length;

    return Column(children: [
      // تب ترکیبی/بنیادی
      Padding(
        padding: const EdgeInsets.all(8),
        child: Row(children: [
          Expanded(child: _tabButton('ترکیبی (۷۰+۳۰)', 0)),
          const SizedBox(width: 8),
          Expanded(child: _tabButton('فقط بنیادی (۷۰)', 1)),
        ]),
      ),
      // ⭐ فیلتر صنعت (چیپ‌های افقی)
      Container(
        height: 42,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: industries.map((ind) => Padding(
            padding: const EdgeInsets.only(left: 6),
            child: ChoiceChip(
              label: Text(ind, style: TextStyle(
                fontSize: 12,
                color: _industryFilter == ind ? Colors.white : Colors.grey,
                fontWeight: _industryFilter == ind ? FontWeight.bold : FontWeight.normal,
              )),
              selected: _industryFilter == ind,
              selectedColor: Colors.blue,
              backgroundColor: Colors.grey.withOpacity(0.2),
              onSelected: (_) => setState(() => _industryFilter = ind),
            ),
          )).toList(),
        ),
      ),
      Container(
        width: double.infinity,
        color: Colors.blue.withOpacity(0.1),
        padding: const EdgeInsets.all(8),
        child: Text(
          _tabIndex == 0
              ? '🏆 ${filteredStocks.length} سهم (${_industryFilter == 'همه' ? "همه صنایع" : _industryFilter}) — ترکیب بنیادی + تکنیکال'
              : '📊 رتبه‌بندی بنیادی — ${filteredStocks.length} سهم (از $withFundCount با داده کامل)',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Colors.blue, fontWeight: FontWeight.bold),
        ),
      ),
      Expanded(
        child: filteredStocks.isEmpty
            ? const Center(child: Text('سهمی در این صنعت وجود ندارد', style: TextStyle(color: Colors.grey)))
            : ListView.builder(
                itemCount: filteredStocks.length,
                itemBuilder: (context, index) => _stockCard(filteredStocks[index]),
              ),
      ),
    ]);
  }

  Widget _tabButton(String label, int index) {
    final active = _tabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _tabIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.blue : Colors.grey.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(
          fontSize: 13, fontWeight: FontWeight.bold,
          color: active ? Colors.white : Colors.grey,
        )),
      ),
    );
  }

  Widget _stockCard(Map<String, dynamic> s) {
    final isHold = s['isHold'] as bool;
    final score = _tabIndex == 0 ? (s['finalScore'] as int) : (s['fundamentalScore'] as double).round();
    final maxScore = _tabIndex == 0 ? 100 : 70;
    final data = s['data'] as Map<String, dynamic>?;
    final hasData = data != null;

    Color scoreColor = Colors.red;
    String decision = 'ضعیف';
    if (_tabIndex == 0) {
      if (score >= 75) { scoreColor = Colors.green; decision = 'خرید قوی'; }
      else if (score >= 55) { scoreColor = Colors.lightGreen; decision = 'خرید'; }
      else if (score >= 35) { scoreColor = Colors.orange; decision = 'انتظار'; }
    } else {
      if (score >= 55) { scoreColor = Colors.green; decision = 'قوی'; }
      else if (score >= 40) { scoreColor = Colors.lightGreen; decision = 'خوب'; }
      else if (score >= 25) { scoreColor = Colors.orange; decision = 'متوسط'; }
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetails(s),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(s['symbol'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(width: 8),
                  if (isHold) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.indigo, borderRadius: BorderRadius.circular(4)),
                    child: const Text('هلدینگ', style: TextStyle(fontSize: 10, color: Colors.white)),
                  ),
                  if (_tabIndex == 1 && s['inTop20'] == true) Container(
                    margin: const EdgeInsets.only(right: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)),
                    child: const Text('۲۰ برتر', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  if (hasData) Container(
                    margin: const EdgeInsets.only(right: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.blueGrey.withOpacity(0.5), borderRadius: BorderRadius.circular(4)),
                    child: Text(data['industry'].toString(), style: const TextStyle(fontSize: 9, color: Colors.white)),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(
                  'قیمت: ${(s['close'] as double).toStringAsFixed(0)} | ${hasData && !isHold ? 'ROE: ${(data['roe'] as num?)?.toStringAsFixed(0) ?? "-"}٪ | ' : ''}RSI: ${(s['rsi'] as double).toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                if (hasData)
                  Text(
                    isHold
                        ? 'P/NAV: ${s['pNav'] != null ? "${((s['pNav'] as double) * 100).toStringAsFixed(0)}٪" : "-"}'
                        : 'P/E: ${(s['pe'] as double) == 0 ? "-" : (s['pe'] as double).toStringAsFixed(1)} | حاشیه: ${(data['margin'] as num?)?.toStringAsFixed(0) ?? "-"}٪ | D/E: ${(data['de'] as num?)?.toStringAsFixed(1) ?? "-"}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(decision, style: TextStyle(color: scoreColor, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text('$score / $maxScore', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: scoreColor)),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> s) {
    final data = s['data'] as Map<String, dynamic>?;
    final isHold = s['isHold'] as bool;
    final withFundCount = _stocks.where((x) => x['hasFundamental'] == true).length;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            Row(children: [
              Text(s['symbol'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.blue.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                child: Text('امتیاز: ${s['finalScore']}/100', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              ),
            ]),
            const SizedBox(height: 12),

            if (data != null && s['inTop20'] == true)
              Container(
                margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green)),
                child: Row(children: [
                  const Icon(Icons.verified, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text('جز ۲۰ سهم برتر بنیادی (رتبه ${s['fundamentalRank']} از $withFundCount)', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13))),
                ]),
              )
            else if (data != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.orange.withOpacity(0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.orange)),
                child: Row(children: [
                  const Icon(Icons.info_outline, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text('در ۲۰ سهم برتر بنیادی نیست (رتبه ${s['fundamentalRank']} از $withFundCount)', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13))),
                ]),
              ),

            const Divider(height: 24),
            _detailRow('قیمت پایانی', '${(s['close'] as double).toStringAsFixed(0)} ریال'),
            _detailRow('ارزش معاملات', '${((s['val'] as double) / 1e10).toStringAsFixed(1)} میلیارد تومان'),

            if (data != null) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('تحلیل بنیادی (۷۰ امتیاز)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue)),
              ),
              _detailRow('امتیاز بنیادی', '${(s['fundamentalScore'] as double).toStringAsFixed(1)} / 70'),
              if (isHold)
                _detailRow('P/NAV', s['pNav'] != null ? '${((s['pNav'] as double) * 100).toStringAsFixed(1)}٪' : '-')
              else
                _detailRow('P/E', (s['pe'] as double) > 0 ? (s['pe'] as double).toStringAsFixed(1) : '-'),
              _detailRow('ROE (بازده حقوق صاحبان)', '${(data['roe'] as num?)?.toStringAsFixed(1) ?? '-'}٪'),
              _detailRow('D/E (بدهی به حقوق)', '${(data['de'] as num?)?.toStringAsFixed(2) ?? '-'}'),
              _detailRow('حاشیه سود', '${(data['margin'] as num?)?.toStringAsFixed(1) ?? '-'}٪'),
              _detailRow('رشد فروش', '${(data['salesGrowth'] as num?)?.toStringAsFixed(0) ?? '-'}٪'),
              _detailRow('رشد سود', '${(data['profitGrowth'] as num?)?.toStringAsFixed(0) ?? '-'}٪'),
              _detailRow('درصد تقسیم سود', '${(data['div'] as num?)?.toStringAsFixed(0) ?? '-'}٪'),
              _detailRow('سهم صادرات', '${(data['export'] as num?)?.toStringAsFixed(0) ?? '-'}٪'),
              _detailRow('دوره وصول مطالبات', '${(data['recv'] as num?)?.toStringAsFixed(0) ?? '-'} روز'),
              _detailRow('صنعت', data['industry']?.toString() ?? '-'),
            ] else ...[
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('⚠️ داده‌های بنیادی کامل برای این سهم در دیتابیس داخلی موجود نیست.', style: TextStyle(color: Colors.orange, fontSize: 12)),
              ),
            ],

            const Divider(height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('تحلیل تکنیکال (۳۰ امتیاز)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue)),
            ),
            _detailRow('امتیاز تکنیکال', '${(s['technicalScore'] as double).toStringAsFixed(1)} / 30'),
            _detailRow('RSI (14)', (s['rsi'] as double).toStringAsFixed(1)),
            _detailRow('MACD', (s['macd'] as double) > (s['macd_signal'] as double) ? 'مثبت (سیگنال خرید)' : 'منفی (سیگنال فروش)', color: (s['macd'] as double) > (s['macd_signal'] as double) ? Colors.green : Colors.red),

            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: const Text(
                '⚠️ رتبه‌بندی بر اساس ۶۰ سهم پرنقدشونده بازار و دیتابیس داخلی ۵۶ سهمی است. تحلیل صرفاً آموزشی بوده و توصیه قطعی خرید یا فروش نیست.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color ?? Colors.white)),
        ],
      ),
    );
  }
}
