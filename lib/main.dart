import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final double? close, value, volume, pe, eps;
  int? score;
  String decisionText = 'انتظار';
  Color decisionColor = Colors.orange;

  Stock({
    required this.symbol, this.companyName, this.insCode,
    required this.market,
    this.close, this.value, this.volume, this.pe, this.eps,
  });

  Map<String, dynamic> toJson() => {
    'symbol': symbol, 'companyName': companyName, 'insCode': insCode,
    'market': market.index, 'close': close, 'value': value,
    'volume': volume, 'pe': pe, 'eps': eps, 'score': score,
    'decisionText': decisionText, 'decisionColor': decisionColor.value,
  };

  factory Stock.fromJson(Map<String, dynamic> j) => Stock(
    symbol: j['symbol'], companyName: j['companyName'], insCode: j['insCode'],
    market: Market.values[j['market'] as int],
    close: (j['close'] as num?)?.toDouble(),
    value: (j['value'] as num?)?.toDouble(),
    volume: (j['volume'] as num?)?.toDouble(),
    pe: (j['pe'] as num?)?.toDouble(),
    eps: (j['eps'] as num?)?.toDouble(),
  )..score = j['score'] as int?
   ..decisionText = j['decisionText'] ?? 'انتظار'
   ..decisionColor = Color(j['decisionColor'] ?? Colors.orange.value);
}

class OrderBookRow {
  final double price;
  final double volume;
  final int count;
  OrderBookRow({required this.price, required this.volume, required this.count});
}

// ═══════════════ API و اتصال به بورس ═══════════════

class Tsetmc {
  static const _h = {
    'User-Agent': 'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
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
    for (final m in [0, 1]) { // فقط بورس و فرابورس
      try {
        final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=$m&paperTypes%5B0%5D=1&showTraded=true');
        final r = await _client.get(url, headers: _h).timeout(const Duration(seconds: 20));
        if (r.statusCode == 200) {
          final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
          final rows = (data['marketwatch'] ?? data['MarketWatch'] ?? []) as List;
          for (final row in rows) {
            final x = row as Map<String, dynamic>;
            final cs = x['cs']?.toString();
            
            // فیلتر دقیق: فقط سهام عادی (کد ۶۸) و حذف حق تقدم (کد ۷۲)
            if (cs != '68' && cs != '1') continue; 
            
            final sym = (x['lva'] ?? x['Lva'] ?? '') as String;
            // حذف نمادهای اختیار معامله و حق تقدم (شروع با ض، ط، ح)
            if (sym.isEmpty || sym.startsWith('ض') || sym.startsWith('ط') || sym.startsWith('ح')) continue;
            
            combined[sym] = {...x, '_market': m};
          }
        }
      } catch (e) { continue; }
    }
    return combined;
  }

  static Future<({Map<String, dynamic> info, List<OrderBookRow> asks, List<OrderBookRow> bids})?> fetchStockDetails(String insCode) async {
    try {
      final urlInfo = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceInfo/$insCode');
      final rInfo = await _client.get(urlInfo, headers: _h).timeout(const Duration(seconds: 15));
      
      final urlLimits = Uri.parse('https://cdn.tsetmc.com/api/BestLimits/$insCode');
      final rLimits = await _client.get(urlLimits, headers: _h).timeout(const Duration(seconds: 15));

      Map<String, dynamic> info = {};
      List<OrderBookRow> asks = [];
      List<OrderBookRow> bids = [];

      if (rInfo.statusCode == 200) {
        final d = jsonDecode(utf8.decode(rInfo.bodyBytes)) as Map<String, dynamic>;
        info = d['closingPriceInfo'] ?? {};
      }

      if (rLimits.statusCode == 200) {
        final d = jsonDecode(utf8.decode(rLimits.bodyBytes)) as Map<String, dynamic>;
        final list = (d['bestLimits'] ?? []) as List;
        if (list.isNotEmpty) {
          final x = list.first;
          for (int i = 1; i <= 5; i++) {
            final p = n(x['pdPrice$i']);
            final v = n(x['qdVolume$i']);
            if (p != null && p > 0) bids.add(OrderBookRow(price: p, volume: v ?? 0, count: (n(x['qdNum$i']) ?? 0).toInt()));
          }
          for (int i = 1; i <= 5; i++) {
            final p = n(x['poPrice$i']);
            final v = n(x['qoVolume$i']);
            if (p != null && p > 0) asks.add(OrderBookRow(price: p, volume: v ?? 0, count: (n(x['qoNum$i']) ?? 0).toInt()));
          }
        }
      }
      return (info: info, asks: asks, bids: bids);
    } catch (e) {
      return null;
    }
  }

  static Future<List<dynamic>> fetchHistory(String insCode) async {
    try {
      final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDailyList/$insCode/300');
      final r = await _client.get(url, headers: _h).timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return [];
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      return (data['closingPriceDaily'] ?? []) as List;
    } catch (_) { return []; }
  }

  static double? n(Object? v) {
    if (v == null) return null;
    final d = double.tryParse(v.toString());
    return d == null || d == 0 ? null : d;
  }
}

// ═══════════════ سیستم امتیازدهی ═══════════════

class Scorer {
  static void score(Stock s, double medianPe) {
    int score = 0;
    if (s.pe != null && s.pe! > 0) {
      if (s.pe! < medianPe * 0.7) score += 30;
      else if (s.pe! < medianPe) score += 20;
      else if (s.pe! < medianPe * 1.5) score += 10;
    }
    if (s.value != null) {
      if (s.value! > 1e11) score += 30;
      else if (s.value! > 2e10) score += 20;
      else if (s.value! > 5e9) score += 10;
    }
    if (s.close != null && s.value != null && s.volume != null) {
      if (s.volume! > 1e6) score += 20;
      if (s.value! > 1e10) score += 20;
    }
    s.score = score;
    if (score >= 70) { s.decisionText = 'خرید'; s.decisionColor = Colors.green; }
    else if (score >= 50) { s.decisionText = 'خرید پله‌ای'; s.decisionColor = Colors.lightGreen; }
    else if (score >= 30) { s.decisionText = 'انتظار'; s.decisionColor = Colors.orange; }
    else { s.decisionText = 'عدم ورود'; s.decisionColor = Colors.red; }
  }
}

// ═══════════════ رابط کاربری ═══════════════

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

  @override
  void initState() { super.initState(); _loadSavedData(); }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('saved_stocks');
    if (raw != null) {
      try {
        final list = (jsonDecode(raw) as List).map((e) => Stock.fromJson(e)).toList();
        setState(() { _stocks = list; });
      } catch (_) {}
    }
  }

  Future<void> _fetch() async {
    setState(() { _loading = true; _stage = 'دریافت و تحلیل بازار...'; });
    try {
      final market = await Tsetmc.marketWatch();
      if (market.isEmpty) { setState(() { _loading = false; _stage = 'سرور پاسخ نداد. اینترنت یا فیلترشکن را بررسی کنید.'; }); return; }

      final stocks = <Stock>[];
      for (final e in market.entries) {
        stocks.add(Stock(
          symbol: e.key, companyName: (e.value['lvc'] ?? e.value['Lvc']), 
          insCode: (e.value['insCode'] ?? e.value['InsCode'] ?? ''),
          market: switch (e.value['_market']) { 0 => Market.bourse, 1 => Market.fars, _ => Market.unknown },
          close: Tsetmc.n(e.value['pDrCotVal']), value: Tsetmc.n(e.value['qtTotVal']), 
          volume: Tsetmc.n(e.value['qtTotTran']), pe: Tsetmc.n(e.value['pe'] ?? e.value['Pe']),
          eps: Tsetmc.n(e.value['eps'] ?? e.value['Eps'])
        ));
      }

      final pes = stocks.map((s) => s.pe).where((p) => p != null && p > 0 && p < 100).cast<double>().toList()..sort();
      final medianPe = pes.isEmpty ? 10.0 : pes[pes.length ~/ 2];
      for (final s in stocks) { Scorer.score(s, medianPe); }

      // مرتب‌سازی سه‌مرحله‌ای برای قفل شدن جای سهم‌ها (امتیاز -> ارزش معاملات -> الفبا)
      stocks.sort((a, b) {
        final c = (b.score ?? -1).compareTo(a.score ?? -1);
        if (c != 0) return c;
        final v = (b.value ?? 0).compareTo(a.value ?? 0);
        if (v != 0) return v;
        return a.symbol.compareTo(b.symbol);
      });

      // ✂️ بریدن لیست و نگه داشتن فقط ۲۰ سهم برتر
      final top20Stocks = stocks.take(20).toList();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_stocks', jsonEncode(top20Stocks.map((e) => e.toJson()).toList()));
      
      setState(() { _stocks = top20Stocks; _loading = false; });
    } catch (e) {
      setState(() { _loading = false; _stage = 'خطا: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تاپ‌سیگنال ۲۰'), centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loading ? null : _fetch)],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const CircularProgressIndicator(color: Colors.green), const SizedBox(height: 24), Text(_stage)]));
    if (_stocks.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.cloud_download, size: 80, color: Colors.grey), const SizedBox(height: 24),
      if (_stage.isNotEmpty) Text(_stage, style: const TextStyle(color: Colors.red)),
      const SizedBox(height: 24),
      FilledButton.icon(onPressed: _fetch, icon: const Icon(Icons.download), label: const Text('تحلیل ۲۰ سهم برتر بازار')),
    ]));

    return ListView.builder(
      itemCount: _stocks.length + 1, // +1 برای هدر
      itemBuilder: (_, i) {
        if (i == 0) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('🏆 ۲۰ سهم برتر آماده بررسی', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
          );
        }
        
        final s = _stocks[i - 1];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StockDetailsScreen(stock: s))),
            title: Row(children: [
              Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(width: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: s.market.color, borderRadius: BorderRadius.circular(4)), child: Text(s.market.fa, style: const TextStyle(fontSize: 10, color: Colors.white))),
            ]),
            subtitle: Text(s.companyName ?? '', style: const TextStyle(fontSize: 12)),
            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: s.decisionColor.withOpacity(.2), borderRadius: BorderRadius.circular(4)), child: Text(s.decisionText, style: TextStyle(fontSize: 10, color: s.decisionColor, fontWeight: FontWeight.bold))),
              const SizedBox(height: 4),
              Directionality(textDirection: TextDirection.ltr, child: Text('${s.score ?? 0} / 100', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: (s.score ?? 0) >= 50 ? Colors.green : Colors.orange))),
            ]),
          ),
        );
      },
    );
  }
}

// ═══════════════ صفحه جزئیات سهم (تحلیل عمیق) ═══════════════

class StockDetailsScreen extends StatefulWidget {
  final Stock stock;
  const StockDetailsScreen({super.key, required this.stock});
  @override State<StockDetailsScreen> createState() => _StockDetailsScreenState();
}

class _StockDetailsScreenState extends State<StockDetailsScreen> {
  Map<String, dynamic> _info = {};
  List<OrderBookRow> _asks = [];
  List<OrderBookRow> _bids = [];
  List<dynamic> _history = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _loadData() async {
    if (widget.stock.insCode == null || widget.stock.insCode!.isEmpty) return;
    
    final res = await Tsetmc.fetchStockDetails(widget.stock.insCode!);
    final hist = await Tsetmc.fetchHistory(widget.stock.insCode!);
    
    if (mounted) {
      setState(() {
        if (res != null) {
          _info = res.info;
          _asks = res.asks;
          _bids = res.bids;
        }
        _history = hist.reversed.toList(); 
        _loading = false;
      });
    }
  }

  String _formatBig(double? v) {
    if (v == null) return '—';
    if (v >= 1e12) return '${(v / 1e12).toStringAsFixed(2)} هزار میلیارد';
    if (v >= 1e9) return '${(v / 1e9).toStringAsFixed(1)} میلیارد';
    if (v >= 1e6) return '${(v / 1e6).toStringAsFixed(1)} میلیون';
    return v.toStringAsFixed(0);
  }

  String _calcReturn(int daysAgo) {
    if (_history.length <= daysAgo) return '—';
    final currentPrice = Tsetmc.n(_history[0]['pDrCotVal']);
    final pastPrice = Tsetmc.n(_history[daysAgo]['pDrCotVal']);
    if (currentPrice == null || pastPrice == null || pastPrice == 0) return '—';
    final pct = ((currentPrice - pastPrice) / pastPrice) * 100;
    return '${pct.toStringAsFixed(1)}٪';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.stock;
    final buyRealVol = Tsetmc.n(_info['Buy_CountI']);
    final sellRealVol = Tsetmc.n(_info['Sell_CountI']);
    double power = 0;
    if (buyRealVol != null && sellRealVol != null && sellRealVol > 0) power = buyRealVol / sellRealVol;

    return Scaffold(
      appBar: AppBar(title: Text(s.symbol), actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData)]),
      body: _loading 
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    Row(children: [
                      Text(s.companyName ?? s.symbol, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: s.market.color, borderRadius: BorderRadius.circular(4)), child: Text(s.market.fa, style: const TextStyle(fontSize: 11, color: Colors.white))),
                    ]),
                    const Divider(height: 24),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                      _stat('قیمت پایانی', s.close?.toStringAsFixed(0) ?? '—'),
                      _stat('P/E', s.pe?.toStringAsFixed(1) ?? '—'),
                      _stat('EPS', s.eps?.toStringAsFixed(1) ?? '—'),
                      _stat('ارزش بازار', _formatBig(Tsetmc.n(_info['MarketCap']))),
                    ])
                  ]),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('جریان پول حقیقی', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      _flowRow('خرید حقیقی', _formatBig(buyRealVol), Colors.green),
                      _flowRow('فروش حقیقی', _formatBig(sellRealVol), Colors.red),
                      _flowRow('قدرت خریدار', power == 0 ? '—' : power.toStringAsFixed(2), power > 1 ? Colors.green : Colors.red),
                    ])
                  ]),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('بازدهی تاریخی', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Wrap(spacing: 16, runSpacing: 12, children: [
                      _returnBox('۱ هفته', _calcReturn(5)),
                      _returnBox('۱ ماه', _calcReturn(21)),
                      _returnBox('۳ ماه', _calcReturn(63)),
                      _returnBox('۶ ماه', _calcReturn(126)),
                      _returnBox('۱ سال', _calcReturn(250)),
                    ])
                  ]),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    const Text('عرضه و تقاضا (۵ ردیف اول)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _orderBookTable('تقاضا (خرید)', _bids, Colors.green)),
                      const SizedBox(width: 8),
                      Expanded(child: _orderBookTable('عرضه (فروش)', _asks, Colors.red)),
                    ])
                  ]),
                ),
              ),
            ],
          ),
    );
  }

  Widget _stat(String title, String value) => Column(children: [
    Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
    const SizedBox(height: 4),
    Directionality(textDirection: TextDirection.ltr, child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
  ]);

  Widget _flowRow(String title, String value, Color color) => Column(children: [
    Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
    const SizedBox(height: 4),
    Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
  ]);

  Widget _returnBox(String period, String value) {
    final isPos = !value.contains('-') && value != '—';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: isPos ? Colors.green.withOpacity(.1) : Colors.red.withOpacity(.1), borderRadius: BorderRadius.circular(8)),
      child: Column(children: [
        Text(period, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isPos ? Colors.green : Colors.red)),
      ]),
    );
  }

  Widget _orderBookTable(String title, List<OrderBookRow> rows, Color color) {
    return Column(children: [
      Container(
        width: double.infinity, padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: color.withOpacity(.2), borderRadius: BorderRadius.circular(4)),
        child: Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
      ),
      const SizedBox(height: 4),
      ...rows.map((r) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Directionality(textDirection: TextDirection.ltr, child: Text(_formatBig(r.volume), style: const TextStyle(fontSize: 10))),
          Directionality(textDirection: TextDirection.ltr, child: Text(r.price.toStringAsFixed(0), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color))),
        ]),
      )),
    ]);
  }
}
