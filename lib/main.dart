import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

void main() => runApp(const App());

// ═══════════════ دیتابیس بنیادی ۶۰ سهم — به‌روزرسانی ۹ ماهه ۱۴۰۴ ═══════════════
final Map<String, Map<String, dynamic>> smartData = {
  'ونیکی': {'isHold': true, 'totalShares': 100000000000.0, 'portfolio': {'فملی': 19500000000.0, 'شفنت': 1500000000.0, 'وغدیر': 400000000.0}, 'roe': 16.0, 'de': 0.7, 'margin': 65, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 65, 'export': 0, 'recv': 25, 'industry': 'سرمایه‌گذاری'},
  'وبانک': {'isHold': true, 'totalShares': 40000000000.0, 'portfolio': {'فولاد': 3000000000.0, 'فملی': 2000000000.0, 'شپنا': 5000000000.0}, 'roe': 14.0, 'de': 0.9, 'margin': 70, 'salesGrowth': 50, 'profitGrowth': 60, 'div': 45, 'export': 0, 'recv': 30, 'industry': 'سرمایه‌گذاری'},
  'وامید': {'isHold': true, 'totalShares': 15000000000.0, 'portfolio': {'فولاد': 1500000000.0, 'شتران': 2000000000.0}, 'roe': 18.0, 'de': 0.8, 'margin': 60, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 55, 'export': 0, 'recv': 20, 'industry': 'سرمایه‌گذاری'},
  'شستا': {'isHold': true, 'totalShares': 300000000000.0, 'portfolio': {'فملی': 5000000000.0, 'شپنا': 3000000000.0}, 'roe': 10.0, 'de': 1.0, 'margin': 60, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 35, 'export': 5, 'recv': 40, 'industry': 'سرمایه‌گذاری'},
  'فملی': {'isHold': false, 'roe': 22.0, 'de': 0.5, 'margin': 58, 'salesGrowth': 60, 'profitGrowth': 57, 'div': 25, 'export': 18, 'recv': 77, 'industry': 'فلزات اساسی'},
  'کچاد': {'isHold': false, 'roe': 25.0, 'de': 0.5, 'margin': 42, 'salesGrowth': 73, 'profitGrowth': 8, 'div': 50, 'export': 35, 'recv': 35, 'industry': 'معدنی'},
  'فولاد': {'isHold': false, 'roe': 18.5, 'de': 0.8, 'margin': 25, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 30, 'export': 25, 'recv': 45, 'industry': 'فلزات اساسی'},
  'فخوز': {'isHold': false, 'roe': 15.0, 'de': 1.0, 'margin': 18, 'salesGrowth': 20, 'profitGrowth': 15, 'div': 30, 'export': 20, 'recv': 55, 'industry': 'فلزات اساسی'},
  'فخاس': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 28, 'salesGrowth': 28, 'profitGrowth': 22, 'div': 40, 'export': 20, 'recv': 50, 'industry': 'فلزات اساسی'},
  'فاسمین': {'isHold': false, 'roe': 15.0, 'de': 0.8, 'margin': 20, 'salesGrowth': 22, 'profitGrowth': 18, 'div': 35, 'export': 15, 'recv': 55, 'industry': 'فلزات اساسی'},
  'کاوه': {'isHold': false, 'roe': 20.0, 'de': 0.7, 'margin': 22, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 40, 'export': 30, 'recv': 50, 'industry': 'فلزات اساسی'},
  'ذوب': {'isHold': false, 'roe': 5.0, 'de': 2.0, 'margin': 8, 'salesGrowth': 20, 'profitGrowth': 15, 'div': 10, 'export': 15, 'recv': 70, 'industry': 'فلزات اساسی'},
  'کگل': {'isHold': false, 'roe': 20.0, 'de': 0.7, 'margin': 35, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 45, 'export': 30, 'recv': 40, 'industry': 'معدنی'},
  'باما': {'isHold': false, 'roe': 25.0, 'de': 0.5, 'margin': 35, 'salesGrowth': 40, 'profitGrowth': 50, 'div': 30, 'export': 20, 'recv': 45, 'industry': 'معدنی'},
  'کانسار': {'isHold': false, 'roe': 20.0, 'de': 0.6, 'margin': 28, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 25, 'export': 10, 'recv': 55, 'industry': 'معدنی'},
  'فصبا': {'isHold': false, 'roe': 20.0, 'de': 0.5, 'margin': 25, 'salesGrowth': 150, 'profitGrowth': 284, 'div': 30, 'export': 20, 'recv': 45, 'industry': 'فلزات اساسی'},
  'وبملت': {'isHold': false, 'roe': 25.0, 'de': 1.2, 'margin': 35, 'salesGrowth': 60, 'profitGrowth': 86, 'div': 40, 'export': 0, 'recv': 90, 'industry': 'بانک'},
  'وتجارت': {'isHold': false, 'roe': 10.0, 'de': 1.8, 'margin': 18, 'salesGrowth': 35, 'profitGrowth': 32, 'div': 20, 'export': 0, 'recv': 95, 'industry': 'بانک'},
  'وبصادر': {'isHold': false, 'roe': 12.0, 'de': 1.4, 'margin': 30, 'salesGrowth': 45, 'profitGrowth': 40, 'div': 35, 'export': 0, 'recv': 85, 'industry': 'بانک'},
  'وپاسار': {'isHold': false, 'roe': 18.0, 'de': 1.3, 'margin': 32, 'salesGrowth': 50, 'profitGrowth': 45, 'div': 35, 'export': 0, 'recv': 85, 'industry': 'بانک'},
  'ونوین': {'isHold': false, 'roe': 16.0, 'de': 1.2, 'margin': 30, 'salesGrowth': 45, 'profitGrowth': 63, 'div': 30, 'export': 0, 'recv': 80, 'industry': 'بانک'},
  'وکار': {'isHold': false, 'roe': 20.0, 'de': 1.1, 'margin': 28, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 30, 'export': 0, 'recv': 75, 'industry': 'بانک'},
  'وپست': {'isHold': false, 'roe': 8.0, 'de': 1.8, 'margin': 15, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 15, 'export': 0, 'recv': 90, 'industry': 'بانک'},
  'وپارس': {'isHold': false, 'roe': 20.0, 'de': 1.3, 'margin': 35, 'salesGrowth': 50, 'profitGrowth': 60, 'div': 35, 'export': 0, 'recv': 85, 'industry': 'بانک'},
  'شپدیس': {'isHold': false, 'roe': 28.0, 'de': 0.4, 'margin': 45, 'salesGrowth': 40, 'profitGrowth': 100, 'div': 60, 'export': 65, 'recv': 30, 'industry': 'پتروشیمی'},
  'فارس': {'isHold': false, 'roe': 14.0, 'de': 0.9, 'margin': 25, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 55, 'export': 45, 'recv': 40, 'industry': 'پتروشیمی'},
  'نوری': {'isHold': false, 'roe': 20.0, 'de': 0.6, 'margin': 15, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 35, 'export': 20, 'recv': 60, 'industry': 'پتروشیمی'},
  'پارس': {'isHold': false, 'roe': 25.0, 'de': 0.3, 'margin': 42, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 60, 'export': 60, 'recv': 35, 'industry': 'پتروشیمی'},
  'کرماشا': {'isHold': false, 'roe': 22.0, 'de': 0.4, 'margin': 38, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 55, 'export': 50, 'recv': 40, 'industry': 'پتروشیمی'},
  'شفن': {'isHold': false, 'roe': 20.0, 'de': 0.5, 'margin': 35, 'salesGrowth': 28, 'profitGrowth': 22, 'div': 45, 'export': 45, 'recv': 45, 'industry': 'پتروشیمی'},
  'شیراز': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 30, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 50, 'export': 40, 'recv': 50, 'industry': 'پتروشیمی'},
  'زاگرس': {'isHold': false, 'roe': 30.0, 'de': 0.4, 'margin': 45, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 70, 'export': 70, 'recv': 30, 'industry': 'پتروشیمی'},
  'شپنا': {'isHold': false, 'roe': 15.0, 'de': 0.9, 'margin': 18, 'salesGrowth': 25, 'profitGrowth': 244, 'div': 50, 'export': 40, 'recv': 50, 'industry': 'پالایشی'},
  'شبندر': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 20, 'salesGrowth': 30, 'profitGrowth': 434, 'div': 50, 'export': 40, 'recv': 45, 'industry': 'پالایشی'},
  'شتران': {'isHold': false, 'roe': 10.0, 'de': 1.5, 'margin': 8, 'salesGrowth': 20, 'profitGrowth': 15, 'div': 40, 'export': 35, 'recv': 55, 'industry': 'پالایشی'},
  'شبریز': {'isHold': false, 'roe': 16.0, 'de': 0.7, 'margin': 10, 'salesGrowth': 28, 'profitGrowth': 22, 'div': 45, 'export': 35, 'recv': 55, 'industry': 'پالایشی'},
  'خودرو': {'isHold': false, 'roe': 5.0, 'de': 2.5, 'margin': -1, 'salesGrowth': 40, 'profitGrowth': 10, 'div': 0, 'export': 0, 'recv': 120, 'industry': 'خودرو'},
  'خساپا': {'isHold': false, 'roe': 3.0, 'de': 3.0, 'margin': -2, 'salesGrowth': 30, 'profitGrowth': 5, 'div': 0, 'export': 0, 'recv': 130, 'industry': 'خودرو'},
  'زامیاد': {'isHold': false, 'roe': 10.0, 'de': 1.2, 'margin': 12, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 20, 'export': 5, 'recv': 80, 'industry': 'خودرو'},
  'تاپیکو': {'isHold': false, 'roe': 12.0, 'de': 1.1, 'margin': 30, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 55, 'export': 40, 'recv': 60, 'industry': 'سرمایه‌گذاری'},
  'تاصیکو': {'isHold': false, 'roe': 20.0, 'de': 0.6, 'margin': 40, 'salesGrowth': 50, 'profitGrowth': 45, 'div': 35, 'export': 30, 'recv': 40, 'industry': 'سرمایه‌گذاری'},
  'ومعادن': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 70, 'salesGrowth': 40, 'profitGrowth': 30, 'div': 50, 'export': 0, 'recv': 30, 'industry': 'سرمایه‌گذاری'},
  'وغدیر': {'isHold': false, 'roe': 15.0, 'de': 0.9, 'margin': 65, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 50, 'export': 0, 'recv': 35, 'industry': 'سرمایه‌گذاری'},
  'شیران': {'isHold': false, 'roe': 25.0, 'de': 0.5, 'margin': 30, 'salesGrowth': 84, 'profitGrowth': 106, 'div': 40, 'export': 20, 'recv': 40, 'industry': 'سرمایه‌گذاری'},
  'دلر': {'isHold': false, 'roe': 32.0, 'de': 0.3, 'margin': 30, 'salesGrowth': 157, 'profitGrowth': 340, 'div': 45, 'export': 20, 'recv': 60, 'industry': 'دارو'},
  'دجابر': {'isHold': false, 'roe': 30.0, 'de': 0.3, 'margin': 30, 'salesGrowth': 200, 'profitGrowth': 900, 'div': 40, 'export': 15, 'recv': 60, 'industry': 'دارو'},
  'دارو': {'isHold': false, 'roe': 20.0, 'de': 0.4, 'margin': 30, 'salesGrowth': 60, 'profitGrowth': 80, 'div': 40, 'export': 15, 'recv': 70, 'industry': 'دارو'},
  'دیران': {'isHold': false, 'roe': 22.0, 'de': 0.35, 'margin': 32, 'salesGrowth': 55, 'profitGrowth': 70, 'div': 45, 'export': 20, 'recv': 65, 'industry': 'دارو'},
  'سشرق': {'isHold': false, 'roe': 16.0, 'de': 0.7, 'margin': 20, 'salesGrowth': 60, 'profitGrowth': 105, 'div': 35, 'export': 5, 'recv': 70, 'industry': 'سیمان'},
  'سرود': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 22, 'salesGrowth': 55, 'profitGrowth': 90, 'div': 30, 'export': 5, 'recv': 60, 'industry': 'سیمان'},
  'سپاها': {'isHold': false, 'roe': 20.0, 'de': 0.5, 'margin': 25, 'salesGrowth': 50, 'profitGrowth': 85, 'div': 35, 'export': 10, 'recv': 55, 'industry': 'سیمان'},
  'سخزر': {'isHold': false, 'roe': 15.0, 'de': 0.7, 'margin': 18, 'salesGrowth': 45, 'profitGrowth': 70, 'div': 25, 'export': 5, 'recv': 65, 'industry': 'سیمان'},
  'غدیس': {'isHold': false, 'roe': 18.0, 'de': 0.5, 'margin': 20, 'salesGrowth': 35, 'profitGrowth': 40, 'div': 40, 'export': 15, 'recv': 80, 'industry': 'غذایی'},
  'غپینو': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 20, 'salesGrowth': 40, 'profitGrowth': 90, 'div': 30, 'export': 10, 'recv': 75, 'industry': 'غذایی'},
  'همراه': {'isHold': false, 'roe': 22.0, 'de': 0.3, 'margin': 35, 'salesGrowth': 20, 'profitGrowth': 18, 'div': 70, 'export': 0, 'recv': 30, 'industry': 'مخابرات'},
  'اخابر': {'isHold': false, 'roe': 12.0, 'de': 0.8, 'margin': 25, 'salesGrowth': 15, 'profitGrowth': 12, 'div': 50, 'export': 0, 'recv': 45, 'industry': 'مخابرات'},
  'آپ': {'isHold': false, 'roe': 35.0, 'de': 0.3, 'margin': 15, 'salesGrowth': 40, 'profitGrowth': 50, 'div': 60, 'export': 0, 'recv': 40, 'industry': 'فناوری اطلاعات'},
  'توسن': {'isHold': false, 'roe': 18.0, 'de': 0.4, 'margin': 18, 'salesGrowth': 45, 'profitGrowth': 40, 'div': 30, 'export': 5, 'recv': 60, 'industry': 'فناوری اطلاعات'},
  'رانفور': {'isHold': false, 'roe': 25.0, 'de': 0.3, 'margin': 20, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 45, 'export': 5, 'recv': 50, 'industry': 'فناوری اطلاعات'},
  'تایرا': {'isHold': false, 'roe': 22.0, 'de': 0.4, 'margin': 18, 'salesGrowth': 35, 'profitGrowth': 40, 'div': 35, 'export': 10, 'recv': 55, 'industry': 'ماشین‌آلات'},
};

const List<String> allIndustries = [
  'سرمایه‌گذاری', 'بانک', 'فلزات اساسی', 'پتروشیمی', 'پالایشی',
  'معدنی', 'دارو', 'سیمان', 'خودرو', 'فناوری اطلاعات',
  'مخابرات', 'غذایی', 'ماشین‌آلات',
];

// ═══════════════ مدل ═══════════════

class Stock {
  final String symbol;
  final String insCode;
  final String? companyName;
  final Map<String, dynamic>? data;
  final bool hasFundamental;
  final bool isHold;
  final double close;
  final double value;
  final double pe;
  final double? pNav;

  double? rsi;
  double? prevRsi;
  double? macd;
  double? macdSignal;
  double? prevMacd;
  double? prevSignal;
  double? prevHist;
  double? adx;
  double? sma5;
  bool? volumeConfirmed;
  bool? queueChecked;
  bool? hasSellQueue;

  List<double> closes = [];
  List<double> highs = [];
  List<double> lows = [];
  List<double> volumes = [];

  List<Map<String, dynamic>> buyConditions = [];
  List<Map<String, dynamic>> sellConditions = [];

  double fundamentalScore = 0;
  double technicalScore = 0;
  int finalScore = 0;
  int fundamentalRank = 0;
  bool inTop20 = false;
  int industryRank = 0;

  String signalLabel = 'نامشخص';
  Color signalColor = Colors.grey;
  int buyPassCount = 0;
  int buyTotalCount = 0;
  int sellPassCount = 0;
  int sellTotalCount = 0;

  bool? codalHas9Month;
  String? codalReportTitle;
  String? codalReportDate;

  Stock({
    required this.symbol,
    required this.insCode,
    this.companyName,
    this.data,
    required this.hasFundamental,
    required this.isHold,
    required this.close,
    required this.value,
    required this.pe,
    this.pNav,
  });

  String get industry => data?['industry']?.toString() ?? '—';
  double get roe => (data?['roe'] as num?)?.toDouble() ?? 0;
  double get de => (data?['de'] as num?)?.toDouble() ?? 0;
  double get margin => (data?['margin'] as num?)?.toDouble() ?? 0;
  double get salesGrowth => (data?['salesGrowth'] as num?)?.toDouble() ?? 0;
  double get profitGrowth => (data?['profitGrowth'] as num?)?.toDouble() ?? 0;
  double get div => (data?['div'] as num?)?.toDouble() ?? 0;
  double get export => (data?['export'] as num?)?.toDouble() ?? 0;
  int get recv => (data?['recv'] as num?)?.toInt() ?? 0;

  String get fundamentalStatusLabel {
    if (!hasFundamental) return 'فاقد اعتبار بنیادی';
    if (codalHas9Month == true) return '✓ دارای گزارش ۹ ماهه';
    if (codalHas9Month == false) return '⚠️ گزارش ۹ ماهه یافت نشد';
    return 'دیتابیس داخلی (کدال بررسی نشده)';
  }

  Color get fundamentalStatusColor {
    if (!hasFundamental) return Colors.red;
    if (codalHas9Month == true) return Colors.green;
    if (codalHas9Month == false) return Colors.orange;
    return Colors.blueGrey;
  }
}

// ═══════════════ اندیکاتورها ═══════════════

class Indicators {
  static double? sma(List<double> values, int period) {
    if (values.length < period || period <= 0) return null;
    final slice = values.sublist(values.length - period);
    return slice.reduce((a, b) => a + b) / period;
  }

  static List<double?> smaSeries(List<double> values, int period) {
    final result = List<double?>.filled(values.length, null);
    for (int i = period - 1; i < values.length; i++) {
      double sum = 0;
      for (int j = i - period + 1; j <= i; j++) { sum += values[j]; }
      result[i] = sum / period;
    }
    return result;
  }

  static double? _rsiAt(List<double> closes, int endIndex, int period) {
    if (endIndex < period) return null;
    double gains = 0, losses = 0;
    for (int i = endIndex - period + 1; i <= endIndex; i++) {
      final diff = closes[i] - closes[i - 1];
      if (diff >= 0) gains += diff; else losses += -diff;
    }
    final avgGain = gains / period;
    final avgLoss = losses / period;
    if (avgLoss == 0) return 100.0;
    return 100.0 - (100.0 / (1.0 + avgGain / avgLoss));
  }

  static ({double current, double previous})? rsi(List<double> closes, {int period = 14}) {
    if (closes.length < period + 2) return null;
    final cur = _rsiAt(closes, closes.length - 1, period);
    final prev = _rsiAt(closes, closes.length - 2, period);
    if (cur == null || prev == null) return null;
    return (current: cur, previous: prev);
  }

  static ({double macd, double signal, double histogram, double prevMacd, double prevSignal, double prevHistogram})? macdSma(
    List<double> closes, {int fast = 5, int slow = 25, int signal = 5}) {
    if (closes.length < slow + signal + 2) return null;
    final fastSma = smaSeries(closes, fast);
    final slowSma = smaSeries(closes, slow);
    final macdLine = List<double?>.filled(closes.length, null);
    for (int i = 0; i < closes.length; i++) {
      if (fastSma[i] != null && slowSma[i] != null) {
        macdLine[i] = fastSma[i]! - slowSma[i]!;
      }
    }
    final macdValues = macdLine.whereType<double>().toList();
    if (macdValues.length < signal + 2) return null;
    final signalSeries = smaSeries(macdValues, signal);
    final lastIdx = macdValues.length - 1;
    if (signalSeries[lastIdx] == null || signalSeries[lastIdx - 1] == null) return null;
    final curMacd = macdValues[lastIdx];
    final prevMacd = macdValues[lastIdx - 1];
    final curSig = signalSeries[lastIdx]!;
    final prevSig = signalSeries[lastIdx - 1]!;
    return (macd: curMacd, signal: curSig, histogram: curMacd - curSig, prevMacd: prevMacd, prevSignal: prevSig, prevHistogram: prevMacd - prevSig);
  }

  static double? adx(List<double> highs, List<double> lows, List<double> closes, {int period = 14}) {
    if (closes.length < period * 2 + 2) return null;
    if (highs.length != closes.length || lows.length != closes.length) return null;
    final tr = <double>[]; final plusDm = <double>[]; final minusDm = <double>[];
    for (int i = 1; i < closes.length; i++) {
      final highDiff = highs[i] - highs[i - 1];
      final lowDiff = lows[i - 1] - lows[i];
      final pDm = (highDiff > lowDiff && highDiff > 0) ? highDiff : 0.0;
      final mDm = (lowDiff > highDiff && lowDiff > 0) ? lowDiff : 0.0;
      final trVal = [highs[i] - lows[i], (highs[i] - closes[i - 1]).abs(), (lows[i] - closes[i - 1]).abs()].reduce((a, b) => a > b ? a : b);
      tr.add(trVal); plusDm.add(pDm); minusDm.add(mDm);
    }
    double smoothTr = tr.take(period).reduce((a, b) => a + b);
    double smoothPlus = plusDm.take(period).reduce((a, b) => a + b);
    double smoothMinus = minusDm.take(period).reduce((a, b) => a + b);
    final dxList = <double>[];
    for (int i = period; i < tr.length; i++) {
      smoothTr = smoothTr - smoothTr / period + tr[i];
      smoothPlus = smoothPlus - smoothPlus / period + plusDm[i];
      smoothMinus = smoothMinus - smoothMinus / period + minusDm[i];
      final plusDi = smoothTr > 0 ? 100 * smoothPlus / smoothTr : 0.0;
      final minusDi = smoothTr > 0 ? 100 * smoothMinus / smoothTr : 0.0;
      final sum = plusDi + minusDi;
      final dx = sum > 0 ? 100 * (plusDi - minusDi).abs() / sum : 0.0;
      dxList.add(dx);
    }
    if (dxList.length < period) return null;
    double adxVal = dxList.take(period).reduce((a, b) => a + b) / period;
    for (int i = period; i < dxList.length; i++) { adxVal = (adxVal * (period - 1) + dxList[i]) / period; }
    return adxVal;
  }
}

// ═══════════════ TSETMC Client — با تلاش مجدد خودکار ═══════════════

class TsetmcClient {
  static const _headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Referer': 'https://www.tsetmc.com/',
  };

  static http.Client get _client {
    final c = HttpClient();
    c.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    return IOClient(c);
  }

  static double? getDouble(Map<String, dynamic> row, List<String> keys) {
    for (final k in keys) {
      final v = row[k];
      if (v == null) continue;
      final d = double.tryParse(v.toString());
      if (d != null && d > 0 && !d.isNaN && !d.isInfinite) return d;
    }
    return null;
  }

  /// دریافت MarketWatch با تلاش مجدد خودکار
  static Future<Map<String, Map<String, dynamic>>> fetchMarketWatch() async {
    final combined = <String, Map<String, dynamic>>{};
    final client = _client;

    for (final m in [0, 1]) {
      bool success = false;
      int attempts = 0;
      while (!success && attempts < 3) {
        attempts++;
        try {
          final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetMarketWatch?market=$m&paperTypes%5B0%5D=1&showTraded=true');
          final res = await client.get(url, headers: _headers).timeout(const Duration(seconds: 20));
          if (res.statusCode == 200) {
            final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
            final List rows = data['marketwatch'] ?? data['MarketWatch'] ?? [];
            for (final row in rows) {
              final sym = row['lva']?.toString() ?? '';
              if (sym.isNotEmpty) combined[sym] = Map<String, dynamic>.from(row);
            }
            success = true;
          } else if (res.statusCode == 403) {
            // سرور دسترسی را رد کرد — تلاش مجدد فایده ندارد
            break;
          }
        } catch (_) {
          // خطای شبکه — تلاش مجدد
        }
        if (!success && attempts < 3) {
          await Future.delayed(Duration(milliseconds: 500 * attempts));
        }
      }
    }
    return combined;
  }

  static Future<List<Map<String, double>>> fetchHistory(String insCode) async {
    final out = <Map<String, double>>[];
    if (insCode.isEmpty) return out;
    final client = _client;
    bool success = false;
    int attempts = 0;
    while (!success && attempts < 3) {
      attempts++;
      try {
        final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDailyList/$insCode/300');
        final res = await client.get(url, headers: _headers).timeout(const Duration(seconds: 15));
        if (res.statusCode == 200) {
          final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
          final List rows = data['closingPriceDaily'] ?? [];
          for (final r in rows) {
            final m = Map<String, dynamic>.from(r);
            final c = getDouble(m, ['pDrCotVal', 'pcl']) ?? 0;
            if (c <= 0) continue;
            final h = getDouble(m, ['priceMax', 'pmax']) ?? c;
            final l = getDouble(m, ['priceMin', 'pmin']) ?? c;
            final v = getDouble(m, ['qTotTran5J', 'qtc', 'tno']) ?? 0;
            final dEven = double.tryParse(m['dEven']?.toString() ?? '0') ?? 0;
            out.add({'c': c, 'h': h, 'l': l, 'v': v, 'd': dEven});
          }
          out.sort((a, b) => (a['d'] ?? 0).compareTo(b['d'] ?? 0));
          success = true;
        }
      } catch (_) {}
      if (!success && attempts < 3) {
        await Future.delayed(Duration(milliseconds: 300 * attempts));
      }
    }
    return out;
  }

  static Future<({bool? hasSellQueue})> checkSellQueue(String insCode) async {
    if (insCode.isEmpty) return (hasSellQueue: null);
    try {
      final res = await _client.get(Uri.parse('https://cdn.tsetmc.com/api/BestLimits/$insCode'), headers: _headers).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return (hasSellQueue: null);
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final List list = data['bestLimits'] ?? [];
      if (list.isEmpty) return (hasSellQueue: false);
      final m = Map<String, dynamic>.from(list.first);
      final pdPrice1 = getDouble(m, ['pdPrice1']);
      final pdVol1 = getDouble(m, ['qdVolume1']) ?? 0;
      final poPrice1 = getDouble(m, ['poPrice1']);
      final poVol1 = getDouble(m, ['qoVolume1']) ?? 0;
      final noBid = pdPrice1 == null || pdPrice1 <= 0;
      final heavySupply = poVol1 > 0 && pdVol1 > 0 && poVol1 > pdVol1 * 5;
      return (hasSellQueue: (noBid && poPrice1 != null && poPrice1 > 0) || heavySupply);
    } catch (_) { return (hasSellQueue: null); }
  }

  static Future<({List<Map<String, double>> bids, List<Map<String, double>> asks, double? buyReal, double? sellReal})> fetchDetails(String insCode) async {
    List<Map<String, double>> bids = [], asks = [];
    double? buyReal, sellReal;
    if (insCode.isEmpty) return (bids: bids, asks: asks, buyReal: null, sellReal: null);
    final client = _client;
    try {
      final res = await client.get(Uri.parse('https://cdn.tsetmc.com/api/BestLimits/$insCode'), headers: _headers).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final List list = data['bestLimits'] ?? [];
        if (list.isNotEmpty) {
          final m = Map<String, dynamic>.from(list.first);
          for (int i = 1; i <= 5; i++) {
            final p = getDouble(m, ['pdPrice$i']);
            final v = getDouble(m, ['qdVolume$i']) ?? 0;
            if (p != null && p > 0) bids.add({'price': p, 'volume': v});
            final po = getDouble(m, ['poPrice$i']);
            final qo = getDouble(m, ['qoVolume$i']) ?? 0;
            if (po != null && po > 0) asks.add({'price': po, 'volume': qo});
          }
        }
      }
    } catch (_) {}
    try {
      final res = await client.get(Uri.parse('https://cdn.tsetmc.com/api/ClientType/GetClientType/$insCode/1/0'), headers: _headers).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        dynamic raw = data['clientType'];
        Map<String, dynamic> m = {};
        if (raw is List && raw.isNotEmpty) m = Map<String, dynamic>.from(raw.first);
        else if (raw is Map) m = Map<String, dynamic>.from(raw);
        buyReal = getDouble(m, ['buy_I_Volume', 'Buy_I_Volume']);
        sellReal = getDouble(m, ['sell_I_Volume', 'Sell_I_Volume']);
      }
    } catch (_) {}
    return (bids: bids, asks: asks, buyReal: buyReal, sellReal: sellReal);
  }
}

// ═══════════════ Codal Client ═══════════════

class CodalClient {
  static const _headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Referer': 'https://codal.ir/',
  };

  static http.Client get _client {
    final c = HttpClient();
    c.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    return IOClient(c);
  }

  static Future<({bool? has9Month, String? title, String? date})> check9Month(String symbol) async {
    try {
      final url = Uri.parse('https://search.codal.ir/api/search/v2/q?Symbol=${Uri.encodeComponent(symbol)}&PageNumber=1&Length=20');
      final res = await _client.get(url, headers: _headers).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return (has9Month: null, title: null, date: null);
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final List letters = data['letters'] ?? [];
      for (final letter in letters) {
        final title = (letter['Title'] ?? letter['title'] ?? '').toString();
        final period = letter['Period'] ?? letter['period'];
        final publishDate = (letter['PublishDateTime'] ?? letter['publishDateTime'] ?? '').toString();
        final periodEnd = (letter['PeriodEndToDate'] ?? letter['periodEndToDate'] ?? '').toString();
        final is9Month = period == 9 ||
            title.contains('۹ ماهه') || title.contains('9 ماهه') ||
            periodEnd.endsWith('0930') || periodEnd.endsWith('0929');
        if (is9Month) {
          return (has9Month: true, title: title, date: publishDate);
        }
      }
      return (has9Month: false, title: null, date: null);
    } catch (_) {
      return (has9Month: null, title: null, date: null);
    }
  }
}

// ═══════════════ موتور سیگنال ═══════════════

class SignalEngine {
  static void evaluate(Stock s) {
    final closes = s.closes;
    final highs = s.highs;
    final lows = s.lows;
    final volumes = s.volumes;

    if (closes.isEmpty) {
      s.signalLabel = 'نامشخص (داده کافی نیست)';
      s.signalColor = Colors.grey;
      return;
    }

    final currentClose = closes.last;
    final sma5 = Indicators.sma(closes, 5);
    s.sma5 = sma5;

    final avgVol20 = Indicators.sma(volumes, 20);
    final lastVol = volumes.isNotEmpty ? volumes.last : 0.0;
    if (avgVol20 != null && avgVol20 > 0) {
      s.volumeConfirmed = lastVol > avgVol20 * 1.2;
    } else {
      s.volumeConfirmed = null;
    }

    final rsiRes = Indicators.rsi(closes, period: 14);
    if (rsiRes != null) {
      s.rsi = rsiRes.current;
      s.prevRsi = rsiRes.previous;
    }

    final macdRes = Indicators.macdSma(closes, fast: 5, slow: 25, signal: 5);
    if (macdRes != null) {
      s.macd = macdRes.macd;
      s.macdSignal = macdRes.signal;
      s.prevMacd = macdRes.prevMacd;
      s.prevSignal = macdRes.prevSignal;
      s.prevHist = macdRes.prevHistogram;
    }

    s.adx = Indicators.adx(highs, lows, closes, period: 14);
    final curHist = (s.macd != null && s.macdSignal != null) ? s.macd! - s.macdSignal! : null;

    final buyConds = <Map<String, dynamic>>[];
    buyConds.add({'label': 'ADX > 25', 'pass': s.adx != null ? s.adx! > 25 : null, 'value': s.adx != null ? s.adx!.toStringAsFixed(1) : '—'});
    buyConds.add({'label': 'کلوز بالای SMA 5', 'pass': sma5 != null ? currentClose > sma5 : null, 'value': sma5 != null ? '${currentClose.toStringAsFixed(0)} vs ${sma5.toStringAsFixed(0)}' : '—'});
    if (s.rsi != null && s.prevRsi != null) {
      buyConds.add({'label': 'RSI عبور از ۳۰ یا تثبیت بالای ۵۰', 'pass': (s.prevRsi! <= 30 && s.rsi! > 30) || s.rsi! > 50, 'value': '${s.rsi!.toStringAsFixed(1)} (قبلی ${s.prevRsi!.toStringAsFixed(1)})'});
    } else {
      buyConds.add({'label': 'RSI عبور از ۳۰ یا تثبیت بالای ۵۰', 'pass': null, 'value': 'داده کافی نیست'});
    }
    if (s.macd != null && s.macdSignal != null && s.prevMacd != null && s.prevSignal != null && s.prevHist != null && curHist != null) {
      buyConds.add({'label': 'کراس صعودی MACD + هیستوگرام قرمز به سبز', 'pass': s.macd! > s.macdSignal! && s.prevMacd! <= s.prevSignal! && s.prevHist! <= 0 && curHist > 0, 'value': 'هیستوگرام: ${curHist.toStringAsFixed(1)}'});
    } else {
      buyConds.add({'label': 'کراس صعودی MACD + هیستوگرام قرمز به سبز', 'pass': null, 'value': 'داده کافی نیست'});
    }
    buyConds.add({'label': 'تایید حجم (۱.۲ برابر میانگین ۲۰ روزه)', 'pass': s.volumeConfirmed, 'value': s.volumeConfirmed == null ? 'داده کافی نیست' : (s.volumeConfirmed! ? 'تایید شده' : 'تایید نشده')});
    if (s.queueChecked == true) {
      buyConds.add({'label': 'نبود صف فروش سنگین', 'pass': !(s.hasSellQueue ?? true), 'value': (s.hasSellQueue ?? false) ? 'صف فروش' : 'بدون صف'});
    }
    s.buyConditions = buyConds;

    final sellConds = <Map<String, dynamic>>[];
    sellConds.add({'label': 'ADX > 25', 'pass': s.adx != null ? s.adx! > 25 : null, 'value': s.adx != null ? s.adx!.toStringAsFixed(1) : '—'});
    sellConds.add({'label': 'کلوز زیر SMA 5', 'pass': sma5 != null ? currentClose < sma5 : null, 'value': sma5 != null ? '${currentClose.toStringAsFixed(0)} vs ${sma5.toStringAsFixed(0)}' : '—'});
    if (s.rsi != null && s.prevRsi != null) {
      sellConds.add({'label': 'RSI عبور از ۷۰ به پایین یا از دست دادن ۵۰', 'pass': (s.prevRsi! >= 70 && s.rsi! < 70) || s.rsi! < 50, 'value': '${s.rsi!.toStringAsFixed(1)} (قبلی ${s.prevRsi!.toStringAsFixed(1)})'});
    } else {
      sellConds.add({'label': 'RSI عبور از ۷۰ به پایین یا از دست دادن ۵۰', 'pass': null, 'value': 'داده کافی نیست'});
    }
    if (s.macd != null && s.macdSignal != null && s.prevMacd != null && s.prevSignal != null && s.prevHist != null && curHist != null) {
      sellConds.add({'label': 'کراس نزولی MACD + هیستوگرام سبز به قرمز', 'pass': s.macd! < s.macdSignal! && s.prevMacd! >= s.prevSignal! && s.prevHist! >= 0 && curHist < 0, 'value': 'هیستوگرام: ${curHist.toStringAsFixed(1)}'});
    } else {
      sellConds.add({'label': 'کراس نزولی MACD + هیستوگرام سبز به قرمز', 'pass': null, 'value': 'داده کافی نیست'});
    }
    if (s.queueChecked == true) {
      sellConds.add({'label': 'صف فروش / عرضه سنگین', 'pass': s.hasSellQueue ?? false, 'value': (s.hasSellQueue ?? false) ? 'صف فروش' : 'بدون صف'});
    }
    s.sellConditions = sellConds;

    final buyEval = buyConds.where((c) => c['pass'] != null).toList();
    final buyPass = buyEval.where((c) => c['pass'] == true).length;
    final buyTotal = buyEval.length;
    final sellEval = sellConds.where((c) => c['pass'] != null).toList();
    final sellPass = sellEval.where((c) => c['pass'] == true).length;
    final sellTotal = sellEval.length;

    s.buyPassCount = buyPass;
    s.buyTotalCount = buyTotal;
    s.sellPassCount = sellPass;
    s.sellTotalCount = sellTotal;

    if (buyTotal < 5 && sellTotal < 4) {
      s.signalLabel = 'داده کافی نیست';
      s.signalColor = Colors.grey;
      return;
    }
    if (buyTotal >= 5 && buyPass == buyTotal) {
      s.signalLabel = 'خرید (همه شروط)';
      s.signalColor = const Color(0xFF22C55E);
      return;
    }
    if (sellTotal >= 4 && sellPass == sellTotal) {
      s.signalLabel = 'فروش (همه شروط)';
      s.signalColor = const Color(0xFFEF4444);
      return;
    }
    if (buyTotal >= 5 && buyPass == buyTotal - 1) {
      s.signalLabel = 'خرید مشروط ($buyPass/$buyTotal)';
      s.signalColor = const Color(0xFF84CC16);
      return;
    }
    if (sellTotal >= 4 && sellPass == sellTotal - 1) {
      s.signalLabel = 'هشدار فروش ($sellPass/$sellTotal)';
      s.signalColor = const Color(0xFFF59E0B);
      return;
    }
    s.signalLabel = 'بدون سیگنال';
    s.signalColor = Colors.grey;
  }

  static double calculateFundamentalScore(Stock s) {
    final pe = s.pe;
    double fScore = 0;
    if (s.isHold) {
      final pNav = s.pNav;
      if (pNav != null) {
        if (pNav < 0.5) fScore += 55;
        else if (pNav < 0.65) fScore += 40;
        else if (pNav < 0.8) fScore += 25;
        else fScore += 10;
      }
      if (s.roe >= 20) fScore += 15;
      else if (s.roe >= 15) fScore += 10;
      else if (s.roe >= 10) fScore += 5;
    } else {
      if (pe > 0 && pe < 6) fScore += 20;
      else if (pe >= 6 && pe < 12) fScore += 15;
      else if (pe >= 12 && pe < 20) fScore += 8;
      if (s.roe >= 25) fScore += 15;
      else if (s.roe >= 15) fScore += 10;
      else if (s.roe >= 10) fScore += 5;
      if (s.de <= 0.5) fScore += 10;
      else if (s.de <= 1.0) fScore += 7;
      else if (s.de <= 1.5) fScore += 4;
      if (s.margin >= 30) fScore += 10;
      else if (s.margin >= 15) fScore += 7;
      else if (s.margin >= 5) fScore += 4;
      if (s.salesGrowth >= 50) fScore += 8;
      else if (s.salesGrowth >= 20) fScore += 5;
      else if (s.salesGrowth >= 0) fScore += 3;
      if (s.div >= 40) fScore += 4;
      else if (s.div >= 20) fScore += 2;
      if (s.export >= 30) fScore += 3;
      else if (s.export >= 15) fScore += 1.5;
    }
    return fScore.clamp(0, 70).toDouble();
  }

  static double calculateTechnicalScore(Stock s) {
    double tScore = 0;
    if (s.rsi != null) {
      if (s.rsi! >= 40 && s.rsi! <= 60) tScore += 8;
      else if (s.rsi! >= 30 && s.rsi! < 40) tScore += 5;
      else if (s.rsi! > 60 && s.rsi! <= 70) tScore += 6;
      else if (s.rsi! > 70) tScore += 2;
    }
    if (s.macd != null && s.macdSignal != null && s.macd! > s.macdSignal!) tScore += 8;
    if (s.adx != null && s.adx! > 25) tScore += 6;
    if (s.sma5 != null && s.closes.isNotEmpty && s.closes.last > s.sma5!) tScore += 4;
    if (s.volumeConfirmed == true) tScore += 4;
    return tScore.clamp(0, 30).toDouble();
  }
}

// ═══════════════ UI ═══════════════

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
  List<Stock> _stocks = [];
  bool _loading = true;
  String _status = 'در حال اتصال به بورس...';
  int _tabIndex = 0;
  String _industryFilter = 'همه';
  String _signalFilter = 'all';
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  final Map<String, List<Stock>> _industryTop = {};

  @override
  void initState() {
    super.initState();
    _analyzeMarket();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _analyzeMarket() async {
    setState(() { _loading = true; _status = 'دریافت داده‌های بازار...'; });
    try {
      final allData = await TsetmcClient.fetchMarketWatch();
      if (allData.isEmpty) {
        setState(() { _loading = false; _status = 'ارتباط با سرور برقرار نشد. لطفاً اینترنت خود را بررسی کرده و دوباره تلاش کنید.'; });
        return;
      }
      final priceMap = <String, double>{};
      allData.forEach((sym, row) {
        final c = TsetmcClient.getDouble(row, ['pcl', 'pDrCotVal', 'pc', 'pdv', 'py']);
        if (c != null) priceMap[sym] = c;
      });
      final valid = <Stock>[];
      allData.forEach((sym, row) {
        if (sym.isEmpty) return;
        if (sym.startsWith('ض') || sym.startsWith('ط') || sym.startsWith('ح')) return;
        if (sym.startsWith('اراد')) return;
        if (RegExp(r'\d$').hasMatch(sym)) return;
        if (RegExp(r'^\d+$').hasMatch(sym)) return;
        if (sym.contains('-') || sym.contains('صکوک') || sym.contains('اجاره')) return;
        final val = TsetmcClient.getDouble(row, ['qtc', 'qtTotVal', 'qTotCap']) ?? 0;
        final close = TsetmcClient.getDouble(row, ['pcl', 'pDrCotVal', 'pc', 'pdv', 'py']);
        final pe = double.tryParse(row['pe']?.toString() ?? '0') ?? 0;
        final data = smartData[sym];
        final inSmart = data != null;
        if (!inSmart && val < 5e8) return;
        if (close == null || close <= 0) return;
        final isHold = inSmart && (data['isHold'] == true);
        double? pNav;
        if (isHold) {
          double pVal = 0;
          final port = data['portfolio'] as Map<String, double>;
          port.forEach((asset, shares) { pVal += (priceMap[asset] ?? 0) * shares; });
          final mCap = close * (data['totalShares'] as double);
          if (pVal > 0) pNav = mCap / pVal;
        }
        valid.add(Stock(
          symbol: sym,
          insCode: (row['insCode'] ?? row['InsCode'] ?? '').toString(),
          companyName: (row['lvc'] ?? row['Lvc'])?.toString(),
          data: inSmart ? Map<String, dynamic>.from(data) : null,
          hasFundamental: inSmart,
          isHold: isHold,
          close: close,
          value: val,
          pe: pe,
          pNav: pNav,
        ));
      });
      if (valid.isEmpty) {
        setState(() { _loading = false; _status = 'سهم معتبری یافت نشد.'; });
        return;
      }
      final smartStocks = valid.where((s) => s.hasFundamental).toList();
      final others = valid.where((s) => !s.hasFundamental).toList()..sort((a, b) => b.value.compareTo(a.value));
      final selected = <Stock>[];
      selected.addAll(smartStocks);
      for (final o in others) {
        if (selected.length >= 80) break;
        selected.add(o);
      }
      for (int i = 0; i < selected.length; i += 15) {
        final batch = selected.skip(i).take(15).toList();
        setState(() => _status = 'تاریخچه (${i + 1} تا ${(i + batch.length)} از ${selected.length})...');
        await Future.wait(batch.map((s) async {
          final bars = await TsetmcClient.fetchHistory(s.insCode);
          if (bars.isNotEmpty) {
            s.closes = bars.map((e) => e['c']!).toList();
            s.highs = bars.map((e) => e['h']!).toList();
            s.lows = bars.map((e) => e['l']!).toList();
            s.volumes = bars.map((e) => e['v']!).toList();
          }
        }));
        if (i + 15 < selected.length) await Future.delayed(const Duration(milliseconds: 400));
      }
      final byValue = [...selected]..sort((a, b) => b.value.compareTo(a.value));
      final queueTargets = byValue.take(40).toList();
      for (int i = 0; i < queueTargets.length; i += 10) {
        final batch = queueTargets.skip(i).take(10).toList();
        setState(() => _status = 'صف فروش (${i + 1} از ${queueTargets.length})...');
        await Future.wait(batch.map((s) async {
          final res = await TsetmcClient.checkSellQueue(s.insCode);
          if (res.hasSellQueue != null) { s.queueChecked = true; s.hasSellQueue = res.hasSellQueue; }
        }));
        if (i + 10 < queueTargets.length) await Future.delayed(const Duration(milliseconds: 350));
      }

      final fundTargets = selected.where((s) => s.hasFundamental).take(30).toList();
      for (int i = 0; i < fundTargets.length; i += 5) {
        final batch = fundTargets.skip(i).take(5).toList();
        setState(() => _status = 'بررسی کدال (${i + 1} از ${fundTargets.length})...');
        await Future.wait(batch.map((s) async {
          final res = await CodalClient.check9Month(s.symbol);
          s.codalHas9Month = res.has9Month;
          s.codalReportTitle = res.title;
          s.codalReportDate = res.date;
        }));
        if (i + 5 < fundTargets.length) await Future.delayed(const Duration(milliseconds: 400));
      }

      for (final s in selected) {
        s.fundamentalScore = s.hasFundamental ? SignalEngine.calculateFundamentalScore(s) : 0;
        SignalEngine.evaluate(s);
        s.technicalScore = SignalEngine.calculateTechnicalScore(s);
        s.finalScore = (s.fundamentalScore + s.technicalScore).round();
      }

      final withFund = selected.where((s) => s.hasFundamental).toList()
        ..sort((a, b) => b.fundamentalScore.compareTo(a.fundamentalScore));
      for (int i = 0; i < withFund.length; i++) {
        withFund[i].fundamentalRank = i + 1;
        withFund[i].inTop20 = i < 20;
      }

      _industryTop.clear();
      for (final ind in allIndustries) {
        final group = selected.where((s) => s.industry == ind).toList()
          ..sort((a, b) {
            final c = b.finalScore.compareTo(a.finalScore);
            return c != 0 ? c : b.fundamentalScore.compareTo(a.fundamentalScore);
          });
        for (int i = 0; i < group.length; i++) group[i].industryRank = i + 1;
        _industryTop[ind] = group.take(3).toList();
      }
      setState(() { _stocks = selected; _loading = false; _status = ''; });
    } catch (e) {
      setState(() { _loading = false; _status = 'خطا در دریافت داده: $e'; });
    }
  }

  List<Stock> _getFiltered() {
    final list = _stocks.where((s) {
      if (_industryFilter != 'همه' && s.industry != _industryFilter) return false;
      if (_signalFilter == 'buy' && !s.signalLabel.contains('خرید')) return false;
      if (_signalFilter == 'sell' && !(s.signalLabel.contains('فروش') || s.signalLabel.contains('هشدار'))) return false;
      if (_searchQuery.isNotEmpty) {
        final sym = s.symbol.toLowerCase();
        final name = (s.companyName ?? '').toLowerCase();
        if (!sym.contains(_searchQuery) && !name.contains(_searchQuery)) return false;
      }
      return true;
    }).toList();

    if (_tabIndex == 0) {
      list.sort((a, b) => b.finalScore.compareTo(a.finalScore));
    } else {
      list.sort((a, b) => b.fundamentalScore.compareTo(a.fundamentalScore));
    }
    return list;
  }

  String _industryTopLabel(String ind) {
    if (ind == 'همه') {
      if (_stocks.isEmpty) return '';
      final sorted = [..._stocks]..sort((a, b) => b.finalScore.compareTo(a.finalScore));
      return 'برتر: ${sorted.first.symbol} ${sorted.first.finalScore}';
    }
    final list = _industryTop[ind];
    if (list == null || list.isEmpty) return 'بدون سهم';
    return 'برتر: ${list.first.symbol} ${list.first.finalScore}';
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
    final filtered = _getFiltered();
    final withFundCount = _stocks.where((s) => s.hasFundamental).length;
    final buyCount = _stocks.where((s) => s.signalLabel.contains('خرید')).length;
    final sellCount = _stocks.where((s) => s.signalLabel.contains('فروش') || s.signalLabel.contains('هشدار')).length;
    final chips = ['همه', ...allIndustries];
    final top3 = _industryFilter == 'همه' ? <Stock>[] : (_industryTop[_industryFilter] ?? []);

    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
          decoration: InputDecoration(
            hintText: 'جستجوی نماد یا شرکت...',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); }) : null,
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.grey.withOpacity(0.1),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Row(children: [
          Expanded(child: _tabButton('ترکیبی (۷۰+۳۰)', 0)),
          const SizedBox(width: 6),
          Expanded(child: _tabButton('فقط بنیادی (۷۰)', 1)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Row(children: [
          Expanded(child: _signalChip('همه', 'all', Colors.blueGrey)),
          const SizedBox(width: 4),
          Expanded(child: _signalChip('خرید ($buyCount)', 'buy', const Color(0xFF22C55E))),
          const SizedBox(width: 4),
          Expanded(child: _signalChip('فروش ($sellCount)', 'sell', const Color(0xFFEF4444))),
        ]),
      ),
      Container(
        height: 64,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          itemCount: chips.length,
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (_, i) {
            final ind = chips[i];
            final active = _industryFilter == ind;
            return GestureDetector(
              onTap: () => setState(() => _industryFilter = ind),
              child: Container(
                width: 128,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: active ? Colors.blue : Colors.grey.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: active ? Colors.lightBlue : Colors.grey.withOpacity(0.4)),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(ind, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: active ? Colors.white : Colors.white70), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(_industryTopLabel(ind), style: TextStyle(fontSize: 9, color: active ? Colors.white : Colors.lightGreenAccent, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                ]),
              ),
            );
          },
        ),
      ),
      if (_industryFilter != 'همه' && top3.isNotEmpty)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(8, 4, 8, 0),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.blue.withOpacity(0.12), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.withOpacity(0.4))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('🏆 برترین‌های صنعت $_industryFilter', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.lightBlue)),
            const SizedBox(height: 4),
            Wrap(spacing: 10, runSpacing: 4, children: List.generate(top3.length, (i) {
              final s = top3[i];
              final medal = i == 0 ? '🥇' : (i == 1 ? '🥈' : '🥉');
              return Text('$medal ${s.symbol} (${s.finalScore}) - ${s.signalLabel}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold));
            })),
          ]),
        ),
      Container(
        width: double.infinity,
        color: Colors.blue.withOpacity(0.1),
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.all(6),
        child: Text(
          _tabIndex == 0
              ? '🏆 ${filtered.length} سهم — ترکیب بنیادی + تکنیکال'
              : '📊 رتبه‌بندی بنیادی — ${filtered.length} سهم (از $withFundCount با داده کامل)',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.bold),
        ),
      ),
      Expanded(child: filtered.isEmpty
        ? const Center(child: Text('سهمی با این فیلتر یافت نشد', style: TextStyle(color: Colors.grey)))
        : ListView.builder(itemCount: filtered.length, itemBuilder: (_, i) => _stockCard(filtered[i]))),
    ]);
  }

  Widget _tabButton(String label, int index) {
    final active = _tabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _tabIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: active ? Colors.blue : Colors.grey.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: active ? Colors.white : Colors.grey)),
      ),
    );
  }

  Widget _signalChip(String label, String value, Color color) {
    final active = _signalFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _signalFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(color: active ? color : color.withOpacity(0.15), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.5))),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: active ? Colors.white : color, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _stockCard(Stock s) {
    final score = _tabIndex == 0 ? s.finalScore : s.fundamentalScore.round();
    final maxScore = _tabIndex == 0 ? 100 : 70;
    Color scoreColor = Colors.red;
    if (_tabIndex == 0) {
      if (score >= 75) scoreColor = Colors.green;
      else if (score >= 55) scoreColor = Colors.lightGreen;
      else if (score >= 35) scoreColor = Colors.orange;
    } else {
      if (score >= 55) scoreColor = Colors.green;
      else if (score >= 40) scoreColor = Colors.lightGreen;
      else if (score >= 25) scoreColor = Colors.orange;
    }
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetails(s),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                const SizedBox(width: 6),
                if (s.industryRank == 1)
                  Container(margin: const EdgeInsets.only(left: 4), padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), decoration: BoxDecoration(color: Colors.amber.withOpacity(0.25), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.amber)), child: const Text('🥇', style: TextStyle(fontSize: 8))),
                if (s.isHold)
                  Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: Colors.indigo, borderRadius: BorderRadius.circular(4)), child: const Text('هلدینگ', style: TextStyle(fontSize: 9, color: Colors.white))),
                if (_tabIndex == 1 && s.inTop20)
                  Container(margin: const EdgeInsets.only(right: 4), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)), child: const Text('۲۰ برتر', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold))),
                if (s.industry != '—')
                  Container(margin: const EdgeInsets.only(right: 4), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: Colors.blueGrey.withOpacity(0.5), borderRadius: BorderRadius.circular(4)), child: Text(s.industry, style: const TextStyle(fontSize: 8, color: Colors.white))),
              ]),
              const SizedBox(height: 6),
              Text('قیمت: ${s.close.toStringAsFixed(0)} | RSI: ${s.rsi != null ? s.rsi!.toStringAsFixed(0) : "—"} | ADX: ${s.adx != null ? s.adx!.toStringAsFixed(0) : "—"}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 2),
              if (s.hasFundamental)
                Text(s.isHold ? 'P/NAV: ${s.pNav != null ? "${(s.pNav! * 100).toStringAsFixed(0)}٪" : "-"}' : 'P/E: ${s.pe <= 0 ? "-" : s.pe.toStringAsFixed(1)} | ROE: ${s.roe.toStringAsFixed(0)}٪', style: const TextStyle(fontSize: 10, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(s.fundamentalStatusLabel, style: TextStyle(fontSize: 9, color: s.fundamentalStatusColor, fontWeight: FontWeight.bold)),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: s.signalColor.withOpacity(0.25), borderRadius: BorderRadius.circular(6), border: Border.all(color: s.signalColor)),
                child: Text(s.signalLabel, style: TextStyle(fontSize: 10, color: s.signalColor, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 4),
              Directionality(textDirection: TextDirection.ltr, child: Text('$score/$maxScore', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: scoreColor))),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showDetails(Stock s) {
    final withFundCount = _stocks.where((x) => x.hasFundamental).length;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StockDetailsSheet(stock: s, withFundCount: withFundCount),
    );
  }
}

// ═══════════════ صفحه جزئیات ═══════════════

class StockDetailsSheet extends StatefulWidget {
  final Stock stock;
  final int withFundCount;
  const StockDetailsSheet({super.key, required this.stock, required this.withFundCount});
  @override
  State<StockDetailsSheet> createState() => _StockDetailsSheetState();
}

class _StockDetailsSheetState extends State<StockDetailsSheet> {
  bool _loadingExtra = true;
  List<Map<String, double>> _bids = [];
  List<Map<String, double>> _asks = [];
  double? _buyRealVol;
  double? _sellRealVol;

  @override
  void initState() {
    super.initState();
    _loadExtra();
  }

  Future<void> _loadExtra() async {
    final res = await TsetmcClient.fetchDetails(widget.stock.insCode);
    if (mounted) {
      setState(() {
        _bids = res.bids;
        _asks = res.asks;
        _buyRealVol = res.buyReal;
        _sellRealVol = res.sellReal;
        _loadingExtra = false;
      });
    }
  }

  String _fmtVol(double? v) {
    if (v == null) return '—';
    if (v >= 1e9) return '${(v / 1e9).toStringAsFixed(2)}B';
    if (v >= 1e6) return '${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return '${(v / 1e3).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }

  String _calcReturn(int daysAgo) {
    final prices = widget.stock.closes;
    if (prices.length <= daysAgo + 1) return '—';
    final current = prices.last;
    final past = prices[prices.length - 1 - daysAgo];
    if (past <= 0) return '—';
    final pct = ((current - past) / past) * 100;
    return '${pct >= 0 ? "+" : ""}${pct.toStringAsFixed(1)}٪';
  }

  Color _returnColor(int daysAgo) {
    final prices = widget.stock.closes;
    if (prices.length <= daysAgo + 1) return Colors.grey;
    final current = prices.last;
    final past = prices[prices.length - 1 - daysAgo];
    if (past <= 0) return Colors.grey;
    return current >= past ? Colors.green : Colors.red;
  }

  String get _buyerPowerText {
    if (_buyRealVol == null || _sellRealVol == null || _sellRealVol == 0) return '—';
    return (_buyRealVol! / _sellRealVol!).toStringAsFixed(2);
  }

  Color get _buyerPowerColor {
    if (_buyRealVol == null || _sellRealVol == null || _sellRealVol == 0) return Colors.grey;
    return _buyRealVol! > _sellRealVol! ? Colors.green : Colors.red;
  }

  void _openCalculator() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => PositionCalculatorSheet(currentPriceRial: widget.stock.close, symbol: widget.stock.symbol),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.stock;
    final currentClose = s.closes.isNotEmpty ? s.closes.last : s.close;
    final curHist = (s.macd != null && s.macdSignal != null) ? s.macd! - s.macdSignal! : null;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.all(20),
        children: [
          Row(children: [
            Text(s.symbol, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Spacer(),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.2), borderRadius: BorderRadius.circular(8)), child: Text('امتیاز: ${s.finalScore}/100', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
          ]),
          const SizedBox(height: 12),
          Container(
            margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: s.signalColor.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: s.signalColor, width: 2)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(s.signalLabel.contains('خرید') ? Icons.trending_up : (s.signalLabel == 'بدون سیگنال' || s.signalLabel == 'نامشخص (داده کافی نیست)' || s.signalLabel == 'داده کافی نیست' ? Icons.remove : Icons.trending_down), color: s.signalColor, size: 28),
              const SizedBox(width: 10),
              Text('سیگنال تکنیکال: ${s.signalLabel}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: s.signalColor)),
            ]),
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: s.fundamentalStatusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(8), border: Border.all(color: s.fundamentalStatusColor)),
            child: Row(children: [
              Icon(s.hasFundamental ? Icons.verified : Icons.error_outline, color: s.fundamentalStatusColor, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(s.fundamentalStatusLabel, style: TextStyle(color: s.fundamentalStatusColor, fontWeight: FontWeight.bold, fontSize: 13))),
            ]),
          ),
          if (s.codalReportTitle != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('گزارش کدال: ${s.codalReportTitle}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.lightBlue)),
                if (s.codalReportDate != null)
                  Text('تاریخ انتشار: ${s.codalReportDate}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ]),
            ),
          if (s.hasFundamental && s.inTop20)
            Container(
              margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green)),
              child: Row(children: [
                const Icon(Icons.verified, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text('جز ۲۰ سهم برتر بنیادی (رتبه ${s.fundamentalRank} از ${widget.withFundCount})', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13))),
              ]),
            ),
          const Divider(height: 24),
          _detailRow('قیمت پایانی', '${s.close.toStringAsFixed(0)} ریال'),
          _detailRow('ارزش معاملات', '${(s.value / 1e10).toStringAsFixed(1)} میلیارد تومان'),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('شروط سیگنال خرید', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green))),
          ...s.buyConditions.map((c) => _conditionRow(c['label'] as String, c['pass'] as bool?, c['value'] as String)),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('شروط سیگنال فروش', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.red))),
          ...s.sellConditions.map((c) => _conditionRow(c['label'] as String, c['pass'] as bool?, c['value'] as String)),
          const Divider(height: 24),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('تحلیل بنیادی (۷۰ امتیاز)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue))),
          if (s.hasFundamental) ...[
            _detailRow('امتیاز بنیادی', '${s.fundamentalScore.toStringAsFixed(1)} / 70'),
            if (s.isHold)
              _detailRow('P/NAV', s.pNav != null ? '${(s.pNav! * 100).toStringAsFixed(1)}٪' : '-')
            else
              _detailRow('P/E', s.pe > 0 ? s.pe.toStringAsFixed(1) : '-'),
            _detailRow('ROE', '${s.roe.toStringAsFixed(1)}٪'),
            _detailRow('D/E', s.de.toStringAsFixed(2)),
            _detailRow('حاشیه سود', '${s.margin.toStringAsFixed(1)}٪'),
            _detailRow('رشد فروش', '${s.salesGrowth.toStringAsFixed(0)}٪'),
            _detailRow('رشد سود', '${s.profitGrowth.toStringAsFixed(0)}٪'),
            _detailRow('درصد تقسیم سود', '${s.div.toStringAsFixed(0)}٪'),
            _detailRow('سهم صادرات', '${s.export.toStringAsFixed(0)}٪'),
            _detailRow('دوره وصول مطالبات', '${s.recv} روز'),
            _detailRow('صنعت', s.industry),
          ] else
            const Padding(padding: EdgeInsets.all(12), child: Text('این سهم در دیتابیس بنیادی نیست — فاقد اعتبار بنیادی', style: TextStyle(color: Colors.red, fontSize: 12))),
          const Divider(height: 24),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('تنظیمات اندیکاتورها', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blue))),
          _detailRow('MA', 'SMA 5 (بدون EMA)'),
          _detailRow('ADX', 'دوره 14 — شرط > 25'),
          _detailRow('RSI', 'استاندارد دوره 14'),
          _detailRow('MACD', 'فست 5 / اسلو 25 / سیگنال 5 — بر پایه SMA'),
          const Divider(height: 24),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('مقادیر لحظه‌ای (از TSETMC)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue))),
          _detailRow('امتیاز تکنیکال', '${s.technicalScore.toStringAsFixed(1)} / 30'),
          _detailRow('RSI (14)', s.rsi != null ? '${s.rsi!.toStringAsFixed(1)} (قبلی: ${s.prevRsi != null ? s.prevRsi!.toStringAsFixed(1) : "—"})' : '—'),
          _detailRow('ADX (14)', s.adx != null ? s.adx!.toStringAsFixed(1) : '—'),
          _detailRow('SMA 5', s.sma5 != null ? s.sma5!.toStringAsFixed(0) : '—'),
          _detailRow('کلوز vs SMA5', s.sma5 != null ? '${currentClose.toStringAsFixed(0)} vs ${s.sma5!.toStringAsFixed(0)}' : '—', color: s.sma5 != null ? (currentClose > s.sma5! ? Colors.green : Colors.red) : null),
          _detailRow('MACD (5,25,5 SMA)', s.macd != null ? '${s.macd!.toStringAsFixed(0)} / سیگنال ${s.macdSignal!.toStringAsFixed(0)}' : '—', color: s.macd != null && s.macdSignal != null ? (s.macd! > s.macdSignal! ? Colors.green : Colors.red) : null),
          _detailRow('هیستوگرام', curHist != null ? '${curHist >= 0 ? "سبز" : "قرمز"} (${curHist.toStringAsFixed(1)})' : '—', color: curHist != null ? (curHist >= 0 ? Colors.green : Colors.red) : null),
          _detailRow('تایید حجم', s.volumeConfirmed == null ? '—' : (s.volumeConfirmed! ? 'تایید شده ✓' : 'تایید نشده ✗'), color: s.volumeConfirmed == null ? Colors.grey : (s.volumeConfirmed! ? Colors.green : Colors.orange)),
          _detailRow('وضعیت صف', s.queueChecked == null ? 'بررسی نشده' : (s.hasSellQueue == true ? 'صف فروش سنگین' : 'بدون صف فروش'), color: s.queueChecked == null ? Colors.grey : (s.hasSellQueue == true ? Colors.red : Colors.green)),
          const Divider(height: 24),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('بازدهی تاریخی', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue))),
          if (s.closes.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('داده تاریخی کافی نیست', style: TextStyle(color: Colors.orange, fontSize: 12)))
          else
            Wrap(spacing: 8, runSpacing: 8, children: [
              _returnChip('۱ هفته', _calcReturn(5), _returnColor(5)),
              _returnChip('۱ ماه', _calcReturn(21), _returnColor(21)),
              _returnChip('۳ ماه', _calcReturn(63), _returnColor(63)),
              _returnChip('۶ ماه', _calcReturn(126), _returnColor(126)),
              _returnChip('۱ سال', _calcReturn(250), _returnColor(250)),
            ]),
          const Divider(height: 24),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('جریان پول حقیقی', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue))),
          if (_loadingExtra) _loadingRow('بارگذاری...')
          else Row(children: [
            Expanded(child: _flowCard('خرید حقیقی', _fmtVol(_buyRealVol), Colors.green)),
            const SizedBox(width: 8),
            Expanded(child: _flowCard('فروش حقیقی', _fmtVol(_sellRealVol), Colors.red)),
            const SizedBox(width: 8),
            Expanded(child: _flowCard('قدرت خریدار', _buyerPowerText, _buyerPowerColor)),
          ]),
          const Divider(height: 24),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('عرضه و تقاضا (۵ ردیف اول)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue))),
          if (_loadingExtra) _loadingRow('بارگذاری...')
          else Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _orderBookColumn('تقاضا (خرید)', _bids, Colors.green)),
            const SizedBox(width: 12),
            Expanded(child: _orderBookColumn('عرضه (فروش)', _asks, Colors.red)),
          ]),
          const SizedBox(height: 20),
          ElevatedButton.icon(onPressed: _openCalculator, icon: const Icon(Icons.calculate, size: 20), label: const Text('ماشین‌حساب پوزیشن', style: TextStyle(fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48), backgroundColor: Colors.blue, foregroundColor: Colors.white)),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: const Text('⚠️ تمام داده‌های تکنیکال از TSETMC لحظه‌ای استخراج شده — داده‌های بنیادی از دیتابیس داخلی بر اساس گزارش‌های کدال. سیگنال صرفاً آموزشی است.', style: TextStyle(fontSize: 11, color: Colors.grey))),
        ],
      ),
    );
  }

  Widget _conditionRow(String label, bool? pass, String value) {
    Color color; IconData icon;
    if (pass == null) { color = Colors.grey; icon = Icons.help_outline; }
    else if (pass) { color = Colors.green; icon = Icons.check_circle; }
    else { color = Colors.red; icon = Icons.cancel; }
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
      Text(value, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
    ]));
  }

  Widget _detailRow(String label, String value, {Color? color}) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)), Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color ?? Colors.white))]));

  Widget _returnChip(String period, String value, Color color) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.5))), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(period, style: const TextStyle(fontSize: 10, color: Colors.grey)), const SizedBox(height: 2), Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color))]));

  Widget _flowCard(String label, String value, Color color) => Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.4))), child: Column(children: [Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey), textAlign: TextAlign.center), const SizedBox(height: 4), Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color))]));

  Widget _orderBookColumn(String title, List<Map<String, double>> orders, Color color) => Column(children: [
    Container(padding: const EdgeInsets.symmetric(vertical: 6), decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(6)), child: Text(title, textAlign: TextAlign.center, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12))),
    const SizedBox(height: 6),
    ...orders.map((o) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_fmtVol(o['volume']), style: const TextStyle(fontSize: 11, color: Colors.grey)), Text((o['price'] ?? 0).toStringAsFixed(0), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color))]))),
    if (orders.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text('—', style: TextStyle(color: Colors.grey))),
  ]);

  Widget _loadingRow(String text) => Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)), const SizedBox(width: 8), Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey))]));
}

// ═══════════════ ماشین‌حساب ═══════════════

class PositionCalculatorSheet extends StatefulWidget {
  final double currentPriceRial;
  final String symbol;
  const PositionCalculatorSheet({super.key, required this.currentPriceRial, required this.symbol});
  @override
  State<PositionCalculatorSheet> createState() => _PositionCalculatorSheetState();
}

class _PositionCalculatorSheetState extends State<PositionCalculatorSheet> {
  late TextEditingController _capitalCtrl, _entryCtrl, _stopCtrl, _riskCtrl, _maxPosCtrl;
  Map<String, dynamic>? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _capitalCtrl = TextEditingController(text: '500000000');
    _entryCtrl = TextEditingController(text: widget.currentPriceRial > 0 ? widget.currentPriceRial.toStringAsFixed(0) : '');
    _stopCtrl = TextEditingController(text: widget.currentPriceRial > 0 ? (widget.currentPriceRial * 0.93).toStringAsFixed(0) : '');
    _riskCtrl = TextEditingController(text: '1.5');
    _maxPosCtrl = TextEditingController(text: '30');
  }

  @override
  void dispose() {
    _capitalCtrl.dispose(); _entryCtrl.dispose(); _stopCtrl.dispose();
    _riskCtrl.dispose(); _maxPosCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() { _error = null; _result = null; });
    final capital = double.tryParse(_capitalCtrl.text.replaceAll(',', '').trim());
    final entry = double.tryParse(_entryCtrl.text.replaceAll(',', '').trim());
    final stop = double.tryParse(_stopCtrl.text.replaceAll(',', '').trim());
    final riskPct = double.tryParse(_riskCtrl.text.trim());
    final maxPosPct = double.tryParse(_maxPosCtrl.text.trim());
    if (capital == null || entry == null || stop == null || riskPct == null || maxPosPct == null) { setState(() => _error = 'لطفاً تمام فیلدها را با اعداد معتبر پر کنید'); return; }
    if (capital <= 0 || entry <= 0 || stop <= 0) { setState(() => _error = 'مقادیر باید بزرگتر از صفر باشند'); return; }
    if (stop >= entry) { setState(() => _error = 'حد ضرر باید کمتر از قیمت ورود باشد'); return; }
    if (riskPct <= 0 || riskPct > 10) { setState(() => _error = 'ریسک مجاز باید بین ۰ تا ۱۰ درصد باشد'); return; }
    if (maxPosPct <= 0 || maxPosPct > 100) { setState(() => _error = 'سقف پوزیشن باید بین ۰ تا ۱۰۰ درصد باشد'); return; }
    final riskPerShare = entry - stop;
    final maxRiskRial = capital * (riskPct / 100) * 10;
    final sharesByRisk = maxRiskRial / riskPerShare;
    final maxPosRial = capital * (maxPosPct / 100) * 10;
    final sharesByCap = maxPosRial / entry;
    final shares = sharesByRisk < sharesByCap ? sharesByRisk : sharesByCap;
    final costToman = shares * entry / 10;
    final actualRiskToman = shares * riskPerShare / 10;
    final targetRial = entry + 2 * riskPerShare;
    final rewardToman = shares * riskPerShare * 2 / 10;
    setState(() { _result = {'shares': shares, 'costToman': costToman, 'riskToman': actualRiskToman, 'targetRial': targetRial, 'rewardToman': rewardToman, 'capped': sharesByCap < sharesByRisk}; });
  }

  String _fmt(double v) => v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false, initialChildSize: 0.85, maxChildSize: 0.95,
      builder: (_, controller) => ListView(controller: controller, padding: const EdgeInsets.all(20), children: [
        Row(children: [const Icon(Icons.calculate, color: Colors.blue), const SizedBox(width: 8), Text('ماشین‌حساب پوزیشن - ${widget.symbol}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: const Text('حجم خرید را بر اساس سرمایه، حد ضرر و درصد ریسک محاسبه می‌کند.', style: TextStyle(fontSize: 11, color: Colors.grey))),
        const SizedBox(height: 12),
        _inputField('سرمایه کل (تومان)', _capitalCtrl), const SizedBox(height: 10),
        _inputField('قیمت ورود (ریال)', _entryCtrl), const SizedBox(height: 10),
        _inputField('حد ضرر (ریال)', _stopCtrl), const SizedBox(height: 10),
        _inputField('ریسک مجاز (٪)', _riskCtrl), const SizedBox(height: 10),
        _inputField('سقف یک سهم (٪)', _maxPosCtrl), const SizedBox(height: 16),
        ElevatedButton.icon(onPressed: _calculate, icon: const Icon(Icons.play_arrow), label: const Text('محاسبه', style: TextStyle(fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48), backgroundColor: Colors.blue, foregroundColor: Colors.white)),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.red.withOpacity(0.15), borderRadius: BorderRadius.circular(8)), child: Row(children: [const Icon(Icons.error_outline, color: Colors.red, size: 18), const SizedBox(width: 8), Expanded(child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)))]))),
        if (_result != null) ...[
          const SizedBox(height: 16),
          _resultCard('تعداد سهام پیشنهادی', '${_fmt(_result!['shares'] as double)} سهم', Colors.green),
          _resultCard('هزینه کل خرید', '${_fmt(_result!['costToman'] as double)} تومان', Colors.blue),
          _resultCard('مبلغ ریسک', '${_fmt(_result!['riskToman'] as double)} تومان', Colors.red),
          _resultCard('قیمت هدف (۲:۱)', '${_fmt(_result!['targetRial'] as double)} ریال', Colors.green),
          _resultCard('سود بالقوه', '${_fmt(_result!['rewardToman'] as double)} تومان', Colors.green),
          if (_result!['capped'] == true) Padding(padding: const EdgeInsets.only(top: 8), child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), borderRadius: BorderRadius.circular(8)), child: const Row(children: [Icon(Icons.warning_amber, color: Colors.orange, size: 18), SizedBox(width: 8), Expanded(child: Text('سقف پوزیشن اعمال شد', style: TextStyle(color: Colors.orange, fontSize: 12)))]))),
        ],
        const SizedBox(height: 16),
        const Text('⚠️ این ابزار کمکی تصمیم‌گیری است.', style: TextStyle(fontSize: 11, color: Colors.grey)),
      ]),
    );
  }

  Widget _inputField(String label, TextEditingController c) => TextField(controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true));

  Widget _resultCard(String label, String value, Color color) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.4))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)), const SizedBox(height: 4), Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color))]));
}
