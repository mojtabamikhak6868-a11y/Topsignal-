import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

void main() => runApp(const App());

// ═══════ دیتابیس بنیادی ۵۶ سهم ═══════
final Map<String, Map<String, dynamic>> smartData = {
  'ونیکی': {'isHold': true, 'totalShares': 100000000000.0, 'portfolio': {'فملی': 19500000000.0, 'شفنت': 1500000000.0, 'وغدیر': 400000000.0}, 'roe': 16.0, 'de': 0.7, 'margin': 65, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 65, 'export': 0, 'recv': 25, 'industry': 'سرمایه‌گذاری'},
  'وبانک': {'isHold': true, 'totalShares': 40000000000.0, 'portfolio': {'فولاد': 3000000000.0, 'فملی': 2000000000.0, 'شپنا': 5000000000.0}, 'roe': 14.0, 'de': 0.9, 'margin': 70, 'salesGrowth': 50, 'profitGrowth': 60, 'div': 45, 'export': 0, 'recv': 30, 'industry': 'سرمایه‌گذاری'},
  'وامید': {'isHold': true, 'totalShares': 15000000000.0, 'portfolio': {'فولاد': 1500000000.0, 'شتران': 2000000000.0}, 'roe': 18.0, 'de': 0.8, 'margin': 60, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 55, 'export': 0, 'recv': 20, 'industry': 'سرمایه‌گذاری'},
  'شستا': {'isHold': true, 'totalShares': 300000000000.0, 'portfolio': {'فملی': 5000000000.0, 'شپنا': 3000000000.0}, 'roe': 10.0, 'de': 1.0, 'margin': 60, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 35, 'export': 5, 'recv': 40, 'industry': 'سرمایه‌گذاری'},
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
  'وبملت': {'isHold': false, 'roe': 25.0, 'de': 1.2, 'margin': 35, 'salesGrowth': 60, 'profitGrowth': 55, 'div': 40, 'export': 0, 'recv': 90, 'industry': 'بانک'},
  'وبصادر': {'isHold': false, 'roe': 12.0, 'de': 1.4, 'margin': 30, 'salesGrowth': 45, 'profitGrowth': 40, 'div': 35, 'export': 0, 'recv': 85, 'industry': 'بانک'},
  'وتجارت': {'isHold': false, 'roe': 8.0, 'de': 1.8, 'margin': 15, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 20, 'export': 0, 'recv': 95, 'industry': 'بانک'},
  'وپاسار': {'isHold': false, 'roe': 18.0, 'de': 1.3, 'margin': 32, 'salesGrowth': 50, 'profitGrowth': 45, 'div': 35, 'export': 0, 'recv': 85, 'industry': 'بانک'},
  'ونوین': {'isHold': false, 'roe': 16.0, 'de': 1.2, 'margin': 30, 'salesGrowth': 45, 'profitGrowth': 40, 'div': 30, 'export': 0, 'recv': 80, 'industry': 'بانک'},
  'وکار': {'isHold': false, 'roe': 20.0, 'de': 1.1, 'margin': 28, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 30, 'export': 0, 'recv': 75, 'industry': 'بانک'},
  'وپست': {'isHold': false, 'roe': 8.0, 'de': 1.8, 'margin': 15, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 15, 'export': 0, 'recv': 90, 'industry': 'بانک'},
  'شپدیس': {'isHold': false, 'roe': 28.0, 'de': 0.4, 'margin': 45, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 60, 'export': 65, 'recv': 30, 'industry': 'پتروشیمی'},
  'فارس': {'isHold': false, 'roe': 14.0, 'de': 0.9, 'margin': 25, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 55, 'export': 45, 'recv': 40, 'industry': 'پتروشیمی'},
  'نوری': {'isHold': false, 'roe': 20.0, 'de': 0.6, 'margin': 15, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 35, 'export': 20, 'recv': 60, 'industry': 'پتروشیمی'},
  'پارس': {'isHold': false, 'roe': 25.0, 'de': 0.3, 'margin': 42, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 60, 'export': 60, 'recv': 35, 'industry': 'پتروشیمی'},
  'کرماشا': {'isHold': false, 'roe': 22.0, 'de': 0.4, 'margin': 38, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 55, 'export': 50, 'recv': 40, 'industry': 'پتروشیمی'},
  'شفن': {'isHold': false, 'roe': 20.0, 'de': 0.5, 'margin': 35, 'salesGrowth': 28, 'profitGrowth': 22, 'div': 45, 'export': 45, 'recv': 45, 'industry': 'پتروشیمی'},
  'شیراز': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 30, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 50, 'export': 40, 'recv': 50, 'industry': 'پتروشیمی'},
  'زاگرس': {'isHold': false, 'roe': 30.0, 'de': 0.4, 'margin': 45, 'salesGrowth': 40, 'profitGrowth': 35, 'div': 70, 'export': 70, 'recv': 30, 'industry': 'پتروشیمی'},
  'شپنا': {'isHold': false, 'roe': 15.0, 'de': 0.9, 'margin': 12, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 50, 'export': 40, 'recv': 50, 'industry': 'پالایشی'},
  'شبندر': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 15, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 50, 'export': 40, 'recv': 45, 'industry': 'پالایشی'},
  'شتران': {'isHold': false, 'roe': 10.0, 'de': 1.5, 'margin': 8, 'salesGrowth': 20, 'profitGrowth': 15, 'div': 40, 'export': 35, 'recv': 55, 'industry': 'پالایشی'},
  'شبریز': {'isHold': false, 'roe': 16.0, 'de': 0.7, 'margin': 10, 'salesGrowth': 28, 'profitGrowth': 22, 'div': 45, 'export': 35, 'recv': 55, 'industry': 'پالایشی'},
  'خودرو': {'isHold': false, 'roe': 5.0, 'de': 2.5, 'margin': -1, 'salesGrowth': 40, 'profitGrowth': 10, 'div': 0, 'export': 0, 'recv': 120, 'industry': 'خودرو'},
  'خساپا': {'isHold': false, 'roe': 3.0, 'de': 3.0, 'margin': -2, 'salesGrowth': 30, 'profitGrowth': 5, 'div': 0, 'export': 0, 'recv': 130, 'industry': 'خودرو'},
  'زامیاد': {'isHold': false, 'roe': 10.0, 'de': 1.2, 'margin': 12, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 20, 'export': 5, 'recv': 80, 'industry': 'خودرو'},
  'تاپیکو': {'isHold': false, 'roe': 12.0, 'de': 1.1, 'margin': 30, 'salesGrowth': 30, 'profitGrowth': 25, 'div': 55, 'export': 40, 'recv': 60, 'industry': 'سرمایه‌گذاری'},
  'تاصیکو': {'isHold': false, 'roe': 20.0, 'de': 0.6, 'margin': 40, 'salesGrowth': 50, 'profitGrowth': 45, 'div': 35, 'export': 30, 'recv': 40, 'industry': 'سرمایه‌گذاری'},
  'ومعادن': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 70, 'salesGrowth': 40, 'profitGrowth': 30, 'div': 50, 'export': 0, 'recv': 30, 'industry': 'سرمایه‌گذاری'},
  'وغدیر': {'isHold': false, 'roe': 15.0, 'de': 0.9, 'margin': 65, 'salesGrowth': 35, 'profitGrowth': 30, 'div': 50, 'export': 0, 'recv': 35, 'industry': 'سرمایه‌گذاری'},
  'دلر': {'isHold': false, 'roe': 32.0, 'de': 0.3, 'margin': 30, 'salesGrowth': 157, 'profitGrowth': 340, 'div': 45, 'export': 20, 'recv': 60, 'industry': 'دارو'},
  'دارو': {'isHold': false, 'roe': 20.0, 'de': 0.4, 'margin': 30, 'salesGrowth': 60, 'profitGrowth': 80, 'div': 40, 'export': 15, 'recv': 70, 'industry': 'دارو'},
  'دیران': {'isHold': false, 'roe': 22.0, 'de': 0.35, 'margin': 32, 'salesGrowth': 55, 'profitGrowth': 70, 'div': 45, 'export': 20, 'recv': 65, 'industry': 'دارو'},
  'سشرق': {'isHold': false, 'roe': 16.0, 'de': 0.7, 'margin': 20, 'salesGrowth': 60, 'profitGrowth': 105, 'div': 35, 'export': 5, 'recv': 70, 'industry': 'سیمان'},
  'سرود': {'isHold': false, 'roe': 18.0, 'de': 0.6, 'margin': 22, 'salesGrowth': 55, 'profitGrowth': 90, 'div': 30, 'export': 5, 'recv': 60, 'industry': 'سیمان'},
  'سپاها': {'isHold': false, 'roe': 20.0, 'de': 0.5, 'margin': 25, 'salesGrowth': 50, 'profitGrowth': 85, 'div': 35, 'export': 10, 'recv': 55, 'industry': 'سیمان'},
  'سخزر': {'isHold': false, 'roe': 15.0, 'de': 0.7, 'margin': 18, 'salesGrowth': 45, 'profitGrowth': 70, 'div': 25, 'export': 5, 'recv': 65, 'industry': 'سیمان'},
  'غدیس': {'isHold': false, 'roe': 18.0, 'de': 0.5, 'margin': 20, 'salesGrowth': 35, 'profitGrowth': 40, 'div': 40, 'export': 15, 'recv': 80, 'industry': 'غذایی'},
  'غپینو': {'isHold': false, 'roe': 15.0, 'de': 0.6, 'margin': 20, 'salesGrowth': 25, 'profitGrowth': 20, 'div': 30, 'export': 10, 'recv': 75, 'industry': 'غذایی'},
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

// ═══════ موتور سیگنال تکنیکال ═══════
enum TechSignal { strongBuy, buy, neutral, sell, strongSell }

extension TechSignalFa on TechSignal {
  String get fa => switch (this) {
    TechSignal.strongBuy => 'خرید قوی',
    TechSignal.buy => 'خرید',
    TechSignal.neutral => 'خنثی',
    TechSignal.sell => 'فروش',
    TechSignal.strongSell => 'فروش قوی',
  };
  Color get color => switch (this) {
    TechSignal.strongBuy => const Color(0xFF22C55E),
    TechSignal.buy => const Color(0xFF84CC16),
    TechSignal.neutral => Colors.orange,
    TechSignal.sell => const Color(0xFFF59E0B),
    TechSignal.strongSell => const Color(0xFFEF4444),
  };
}

class ADXCalculator {
  /// ADX به روش Wilder — نیازمند H, L, C حداقل 2*period
  static double? calculate(
    List<double> highs, List<double> lows, List<double> closes,
    {int period = 14}
  ) {
    if (closes.length < period * 2 + 1) return null;
    if (highs.length != closes.length || lows.length != closes.length) return null;

    final tr = <double>[];
    final plusDM = <double>[];
    final minusDM = <double>[];

    for (int i = 1; i < closes.length; i++) {
      final highDiff = highs[i] - highs[i - 1];
      final lowDiff = lows[i - 1] - lows[i];
      final pDM = (highDiff > lowDiff && highDiff > 0) ? highDiff : 0.0;
      final mDM = (lowDiff > highDiff && lowDiff > 0) ? lowDiff : 0.0;
      final trVal = [
        highs[i] - lows[i],
        (highs[i] - closes[i - 1]).abs(),
        (lows[i] - closes[i - 1]).abs(),
      ].reduce((a, b) => a > b ? a : b);
      tr.add(trVal);
      plusDM.add(pDM);
      minusDM.add(mDM);
    }

    if (tr.length < period + 1) return null;

    double trSum = 0, pDMSum = 0, mDMSum = 0;
    for (int i = 0; i < period; i++) {
      trSum += tr[i];
      pDMSum += plusDM[i];
      mDMSum += minusDM[i];
    }

    final diPlus = <double>[];
    final diMinus = <double>[];

    for (int i = period; i < tr.length; i++) {
      trSum = trSum - trSum / period + tr[i];
      pDMSum = pDMSum - pDMSum / period + plusDM[i];
      mDMSum = mDMSum - mDMSum / period + minusDM[i];
      final pDI = trSum > 0 ? 100 * pDMSum / trSum : 0.0;
      final mDI = trSum > 0 ? 100 * mDMSum / trSum : 0.0;
      diPlus.add(pDI);
      diMinus.add(mDI);
    }

    if (diPlus.length < period) return null;

    final dx = <double>[];
    for (int i = 0; i < diPlus.length; i++) {
      final sum = diPlus[i] + diMinus[i];
      final diff = (diPlus[i] - diMinus[i]).abs();
      dx.add(sum > 0 ? 100 * diff / sum : 0.0);
    }

    if (dx.length < period) return null;

    double adx = dx.take(period).reduce((a, b) => a + b) / period;
    for (int i = period; i < dx.length; i++) {
      adx = (adx * (period - 1) + dx[i]) / period;
    }
    return adx;
  }
}

class SignalDetector {
  /// محاسبه سیگنال بر اساس شروط
  static TechSignal detect({
    required List<double> closes,
    required List<double> highs,
    required List<double> lows,
    required List<double> volumes,
    required double? currentRSI,
    required double? previousRSI,
    required double? currentMACD,
    required double? currentSignal,
    required double? previousMACD,
    required double? previousSignal,
    required bool? hasSellQueue, // null = بررسی نشده
  }) {
    if (closes.isEmpty) return TechSignal.neutral;

    final currentClose = closes.last;
    final adx = ADXCalculator.calculate(highs, lows, closes);
    final sma5 = closes.length >= 5
        ? closes.sublist(closes.length - 5).reduce((a, b) => a + b) / 5
        : null;
    final avgVol20 = volumes.length >= 20
        ? volumes.sublist(volumes.length - 20).reduce((a, b) => a + b) / 20
        : null;
    final volumeConfirmed = avgVol20 != null && volumes.last > avgVol20 * 1.2;

    // ═══ شروط خرید (۶ شرط) ═══
    int buyPassed = 0, buyTotal = 0;

    if (adx != null) { buyTotal++; if (adx > 25) buyPassed++; }
    if (sma5 != null) { buyTotal++; if (currentClose > sma5) buyPassed++; }
    if (currentRSI != null) {
      buyTotal++;
      final rsiUp = (previousRSI != null && previousRSI <= 30 && currentRSI > 30);
      final rsiAbove50 = currentRSI > 50;
      if (rsiUp || rsiAbove50) buyPassed++;
    }
    if (currentMACD != null && currentSignal != null) {
      buyTotal++;
      final macdCrossUp = previousMACD != null && previousSignal != null &&
          currentMACD > currentSignal && previousMACD <= previousSignal;
      if (macdCrossUp) buyPassed++;
    }
    if (avgVol20 != null) { buyTotal++; if (volumeConfirmed) buyPassed++; }
    if (hasSellQueue != null) {
      buyTotal++;
      if (hasSellQueue == false) buyPassed++;
    }

    // ═══ شروط فروش (۵ شرط) ═══
    int sellPassed = 0, sellTotal = 0;

    if (adx != null) { sellTotal++; if (adx > 25) sellPassed++; }
    if (sma5 != null) { sellTotal++; if (currentClose < sma5) sellPassed++; }
    if (currentRSI != null) {
      sellTotal++;
      final rsiDown = (previousRSI != null && previousRSI >= 70 && currentRSI < 70);
      final rsiBelow50 = currentRSI < 50;
      if (rsiDown || rsiBelow50) sellPassed++;
    }
    if (currentMACD != null && currentSignal != null) {
      sellTotal++;
      final macdCrossDown = previousMACD != null && previousSignal != null &&
          currentMACD < currentSignal && previousMACD >= previousSignal;
      if (macdCrossDown) sellPassed++;
    }
    if (hasSellQueue != null) {
      sellTotal++;
      if (hasSellQueue == true) sellPassed++;
    }

    if (buyTotal == 0 || sellTotal == 0) return TechSignal.neutral;

    final buyRatio = buyPassed / buyTotal;
    final sellRatio = sellPassed / sellTotal;

    // تصمیم نهایی بر اساس نسبت‌ها
    if (sellRatio >= 0.8 && buyRatio < 0.6) return TechSignal.strongSell;
    if (sellRatio >= 0.6 && buyRatio < 0.4) return TechSignal.sell;
    if (buyRatio >= 0.8 && sellRatio < 0.6) return TechSignal.strongBuy;
    if (buyRatio >= 0.6 && sellRatio < 0.4) return TechSignal.buy;
    return TechSignal.neutral;
  }
}

// ═══════ UI ═══════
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
  String _signalFilter = 'همه';
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  final Map<String, List<Map<String, dynamic>>> _industryTop = {};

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
        setState(() { _loading = false; _status = 'ارتباط با سرور برقرار نشد.'; });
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
        if (sym.contains('صکوک') || sym.contains('اجاره')) return;

        final val = _getDouble(row, ['qtc', 'qtTotVal', 'qTotCap']) ?? 0;
        final close = _getDouble(row, ['pcl', 'pDrCotVal', 'pc', 'pdv', 'py']);
        final pe = double.tryParse(row['pe']?.toString() ?? '0') ?? 0;

        final data = smartData[sym];
        final inSmartData = data != null;

        if (!inSmartData && val < 1e8) return;
        if (close == null || close <= 0) return;

        final isHold = inSmartData && (data['isHold'] == true);
        double? pNav;
        if (isHold) {
          double pVal = 0;
          final port = data['portfolio'] as Map<String, double>;
          port.forEach((asset, shares) { pVal += (priceMap[asset] ?? 0) * shares; });
          final mCap = close * (data['totalShares'] as double);
          if (pVal > 0) pNav = mCap / pVal;
        }

        validStocks.add({
          'symbol': sym, 'close': close, 'val': val, 'pe': pe,
          'isHold': isHold, 'pNav': pNav, 'data': data,
          'hasFundamental': inSmartData,
          'insCode': (row['insCode'] ?? row['InsCode'] ?? '').toString(),
          'rsi': 50.0, 'prevRsi': 50.0,
          'macd': 0.0, 'macd_signal': 0.0,
          'prevMacd': 0.0, 'prevSignal': 0.0,
          'adx': null, 'sma5': null,
          'volumeConfirmed': false,
          'hasSellQueue': null, // null = بررسی نشده
          'queueChecked': false,
          'signal': TechSignal.neutral,
          'historyPrices': <double>[],
          'highs': <double>[], 'lows': <double>[], 'volumes': <double>[],
          'fundamentalScore': 0.0, 'technicalScore': 0.0, 'finalScore': 0,
          'fundamentalRank': 0, 'inTop20': false, 'industryRank': 0,
        });
      });

      if (validStocks.isEmpty) {
        setState(() { _loading = false; _status = 'هیچ سهم معتبری یافت نشد.'; });
        return;
      }

      validStocks.sort((a, b) => (b['val'] as double).compareTo(a['val'] as double));
      final smartStocks = validStocks.where((s) => s['hasFundamental'] == true).toList();
      final otherStocks = validStocks.where((s) => s['hasFundamental'] != true).toList()
        ..sort((a, b) => (b['val'] as double).compareTo(a['val'] as double));

      final topStocks = <Map<String, dynamic>>[];
      topStocks.addAll(smartStocks);
      for (var o in otherStocks) {
        if (topStocks.length >= 70) break;
        topStocks.add(o);
      }

      // دریافت تاریخچه (H/L/C/V) در بچ‌های ۱۵تایی
      for (var i = 0; i < topStocks.length; i += 15) {
        final batch = topStocks.skip(i).take(15).toList();
        setState(() => _status = 'تحلیل تکنیکال (${i + 1} تا ${(i + batch.length)} از ${topStocks.length})...');
        await Future.wait(batch.map((s) async {
          final insCode = s['insCode'] as String;
          if (insCode.isEmpty) return;
          try {
            final url = Uri.parse('https://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDailyList/$insCode/300');
            final res = await client.get(url, headers: {
              'User-Agent': 'Mozilla/5.0',
              'Referer': 'https://www.tsetmc.com/',
            }).timeout(const Duration(seconds: 10));
            if (res.statusCode == 200) {
              final data = jsonDecode(utf8.decode(res.bodyBytes));
              final List rows = data['closingPriceDaily'] ?? [];
              final bars = rows.map((r) {
                final close = double.tryParse(r['pDrCotVal']?.toString() ?? r['pcl']?.toString() ?? '0') ?? 0;
                final high = double.tryParse(r['priceMax']?.toString() ?? r['pmax']?.toString() ?? '0') ?? 0;
                final low = double.tryParse(r['priceMin']?.toString() ?? r['pmin']?.toString() ?? '0') ?? 0;
                final vol = double.tryParse(r['qTotTran5J']?.toString() ?? r['qtc']?.toString() ?? '0') ?? 0;
                return {'c': close, 'h': high > 0 ? high : close, 'l': low > 0 ? low : close, 'v': vol};
              }).where((b) => (b['c'] as double) > 0).toList().reversed.toList();

              final closes = bars.map((b) => b['c'] as double).toList();
              final highs = bars.map((b) => b['h'] as double).toList();
              final lows = bars.map((b) => b['l'] as double).toList();
              final volumes = bars.map((b) => b['v'] as double).toList();

              s['historyPrices'] = closes;
              s['highs'] = highs;
              s['lows'] = lows;
              s['volumes'] = volumes;

              if (closes.length > 36) {
                // RSI جاری و قبلی
                double calcRsi(List<double> p) {
                  double g = 0, l = 0;
                  for (int j = p.length - 14; j < p.length; j++) {
                    final d = p[j] - p[j - 1];
                    if (d >= 0) g += d; else l -= d;
                  }
                  final ag = g / 14, al = l / 14;
                  return al == 0 ? 100.0 : 100 - (100 / (1 + (ag / al)));
                }
                s['rsi'] = calcRsi(closes);
                s['prevRsi'] = calcRsi(closes.sublist(0, closes.length - 1));

                // MACD جاری و قبلی
                ({double macd, double signal}) calcMacd(List<double> p) {
                  List<double> ema(List<double> arr, int period) {
                    double k = 2 / (period + 1);
                    List<double> e = [arr[0]];
                    for (int j = 1; j < arr.length; j++) e.add((arr[j] * k) + (e.last * (1 - k)));
                    return e;
                  }
                  final e12 = ema(p, 12), e26 = ema(p, 26);
                  final line = List.generate(p.length, (j) => e12[j] - e26[j]);
                  final sig = ema(line, 9);
                  return (macd: line.last, signal: sig.last);
                }
                final cur = calcMacd(closes);
                final prev = calcMacd(closes.sublist(0, closes.length - 1));
                s['macd'] = cur.macd;
                s['macd_signal'] = cur.signal;
                s['prevMacd'] = prev.macd;
                s['prevSignal'] = prev.signal;
              }
            }
          } catch (_) {}
        }));
        if (i + 15 < topStocks.length) {
          await Future.delayed(const Duration(milliseconds: 400));
        }
      }

      // ⭐ بررسی صف فروش برای ۳۰ سهم پرنقدشونده
      setState(() => _status = 'بررسی صف فروش ۳۰ سهم...');
      final byVolume = [...topStocks]..sort((a, b) => (b['val'] as double).compareTo(a['val'] as double));
      final queueTargets = byVolume.take(30).toList();
      for (var i = 0; i < queueTargets.length; i += 10) {
        final batch = queueTargets.skip(i).take(10).toList();
        await Future.wait(batch.map((s) async {
          final insCode = s['insCode'] as String;
          if (insCode.isEmpty) return;
          try {
            final url = Uri.parse('https://cdn.tsetmc.com/api/BestLimits/$insCode');
            final res = await client.get(url, headers: {
              'User-Agent': 'Mozilla/5.0',
              'Referer': 'https://www.tsetmc.com/',
            }).timeout(const Duration(seconds: 8));
            if (res.statusCode == 200) {
              final data = jsonDecode(utf8.decode(res.bodyBytes));
              final List list = data['bestLimits'] ?? [];
              if (list.isNotEmpty) {
                final Map m = Map<String, dynamic>.from(list.first);
                final pdPrice1 = _getDouble(m, ['pdPrice1']);
                final qdVolume1 = _getDouble(m, ['qdVolume1']);
                final qoVolume1 = _getDouble(m, ['qoVolume1']);
                final hasSellQueue = (pdPrice1 == null || pdPrice1 == 0) ||
                    (qdVolume1 != null && qoVolume1 != null && qoVolume1 > qdVolume1 * 5);
                s['hasSellQueue'] = hasSellQueue;
                s['queueChecked'] = true;
              }
            }
          } catch (_) {}
        }));
        if (i + 10 < queueTargets.length) {
          await Future.delayed(const Duration(milliseconds: 400));
        }
      }

      // ⭐ محاسبه سیگنال تکنیکال برای همه
      for (var s in topStocks) {
        final closes = (s['historyPrices'] as List).whereType<double>().toList();
        final highs = (s['highs'] as List).whereType<double>().toList();
        final lows = (s['lows'] as List).whereType<double>().toList();
        final volumes = (s['volumes'] as List).whereType<double>().toList();

        final signal = SignalDetector.detect(
          closes: closes,
          highs: highs,
          lows: lows,
          volumes: volumes,
          currentRSI: s['rsi'] as double?,
          previousRSI: s['prevRsi'] as double?,
          currentMACD: s['macd'] as double?,
          currentSignal: s['macd_signal'] as double?,
          previousMACD: s['prevMacd'] as double?,
          previousSignal: s['prevSignal'] as double?,
          hasSellQueue: s['queueChecked'] == true ? s['hasSellQueue'] as bool? : null,
        );

        s['signal'] = signal;

        // ذخیره ADX و SMA5 برای نمایش
        final adx = ADXCalculator.calculate(highs, lows, closes);
        s['adx'] = adx;
        final sma5 = closes.length >= 5 ? closes.sublist(closes.length - 5).reduce((a, b) => a + b) / 5 : null;
        s['sma5'] = sma5;

        // حجم تایید شده
        final avgVol20 = volumes.length >= 20 ? volumes.sublist(volumes.length - 20).reduce((a, b) => a + b) / 20 : null;
        s['volumeConfirmed'] = avgVol20 != null && volumes.isNotEmpty && volumes.last > avgVol20 * 1.2;
      }

      // ═══ امتیاز بنیادی و تکنیکال (طبق نسخه قبلی) ═══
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

      final withFund = topStocks.where((s) => s['hasFundamental'] == true).toList();
      withFund.sort((a, b) => (b['fundamentalScore'] as double).compareTo(a['fundamentalScore'] as double));
      for (int i = 0; i < withFund.length; i++) {
        withFund[i]['fundamentalRank'] = i + 1;
        withFund[i]['inTop20'] = i < 20;
      }

      _industryTop.clear();
      for (final ind in allIndustries) {
        final group = topStocks.where((s) {
          final d = s['data'];
          return d != null && d['industry'] == ind;
        }).toList();
        group.sort((a, b) {
          final c = (b['finalScore'] as int).compareTo(a['finalScore'] as int);
          if (c != 0) return c;
          return (b['fundamentalScore'] as double).compareTo(a['fundamentalScore'] as double);
        });
        for (int i = 0; i < group.length; i++) group[i]['industryRank'] = i + 1;
        _industryTop[ind] = group.take(3).toList();
      }

      setState(() { _stocks = topStocks; _loading = false; _status = ''; });
    } catch (e) {
      setState(() { _loading = false; _status = 'خطا: $e'; });
    }
  }

  List<Map<String, dynamic>> _getFiltered() {
    var list = _stocks.where((s) {
      if (_industryFilter != 'همه') {
        final data = s['data'];
        if (data == null || data['industry'] != _industryFilter) return false;
      }
      if (_searchQuery.isNotEmpty) {
        final sym = (s['symbol']?.toString() ?? '').toLowerCase();
        final name = (s['data']?['industry']?.toString() ?? '').toLowerCase();
        if (!sym.contains(_searchQuery) && !name.contains(_searchQuery)) return false;
      }
      if (_signalFilter != 'همه') {
        final sig = s['signal'] as TechSignal;
        if (_signalFilter == 'buy' && sig != TechSignal.strongBuy && sig != TechSignal.buy) return false;
        if (_signalFilter == 'sell' && sig != TechSignal.strongSell && sig != TechSignal.sell) return false;
      }
      return true;
    }).toList();

    if (_tabIndex == 0) {
      list.sort((a, b) => (b['finalScore'] as int).compareTo(a['finalScore'] as int));
    } else {
      list.sort((a, b) => (b['fundamentalScore'] as double).compareTo(a['fundamentalScore'] as double));
    }
    return list;
  }

  String _industryTopLabel(String ind) {
    if (ind == 'همه') {
      if (_stocks.isEmpty) return '';
      final sorted = _stocks.toList()..sort((a, b) => (b['finalScore'] as int).compareTo(a['finalScore'] as int));
      return 'برتر: ${sorted.first['symbol']} ${sorted.first['finalScore']}';
    }
    final list = _industryTop[ind];
    if (list == null || list.isEmpty) return 'بدون سهم';
    return 'برتر: ${list.first['symbol']} ${list.first['finalScore']}';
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

    final filteredStocks = _getFiltered();
    final withFundCount = _stocks.where((x) => x['hasFundamental'] == true).length;
    final chips = ['همه', ...allIndustries];
    final top3 = _industryFilter == 'همه' ? <Map<String, dynamic>>[] : (_industryTop[_industryFilter] ?? []);
    final buyCount = _stocks.where((s) => s['signal'] == TechSignal.strongBuy || s['signal'] == TechSignal.buy).length;
    final sellCount = _stocks.where((s) => s['signal'] == TechSignal.strongSell || s['signal'] == TechSignal.sell).length;

    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
          decoration: InputDecoration(
            hintText: 'جستجوی نماد...',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); })
                : null,
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.grey.withOpacity(0.1),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(children: [
          Expanded(child: _tabButton('ترکیبی', 0)),
          const SizedBox(width: 6),
          Expanded(child: _tabButton('بنیادی', 1)),
        ]),
      ),
      // ⭐ فیلتر سیگنال تکنیکال
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          Expanded(child: _signalChip('همه سیگنال‌ها', 'همه', Colors.blueGrey)),
          const SizedBox(width: 4),
          Expanded(child: _signalChip('خرید ($buyCount)', 'buy', TechSignal.strongBuy.color)),
          const SizedBox(width: 4),
          Expanded(child: _signalChip('فروش ($sellCount)', 'sell', TechSignal.strongSell.color)),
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(ind, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: active ? Colors.white : Colors.white70), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Text(_industryTopLabel(ind), style: TextStyle(fontSize: 9, color: active ? Colors.white : Colors.lightGreenAccent, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                  ],
                ),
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
              return Text('$medal ${s['symbol']} (${s['finalScore']})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold));
            })),
          ]),
        ),
      Container(
        width: double.infinity,
        color: Colors.blue.withOpacity(0.1),
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.all(6),
        child: Text(
          '${filteredStocks.length} سهم — ${_tabIndex == 0 ? "ترکیبی بنیادی+تکنیکال" : "فقط بنیادی"} (از $withFundCount با داده کامل)',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.bold),
        ),
      ),
      Expanded(
        child: filteredStocks.isEmpty
            ? const Center(child: Text('سهمی با این فیلتر یافت نشد', style: TextStyle(color: Colors.grey)))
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
        decoration: BoxDecoration(
          color: active ? color : color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: active ? Colors.white : color, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _stockCard(Map<String, dynamic> s) {
    final isHold = s['isHold'] as bool;
    final score = _tabIndex == 0 ? (s['finalScore'] as int) : (s['fundamentalScore'] as double).round();
    final maxScore = _tabIndex == 0 ? 100 : 70;
    final data = s['data'] as Map<String, dynamic>?;
    final hasData = data != null;
    final indRank = s['industryRank'] as int? ?? 0;
    final signal = s['signal'] as TechSignal;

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
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                  Text(s['symbol'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                  const SizedBox(width: 4),
                  if (indRank == 1) Container(margin: const EdgeInsets.only(left: 4), padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), decoration: BoxDecoration(color: Colors.amber.withOpacity(0.25), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.amber)), child: const Text('🥇', style: TextStyle(fontSize: 8))),
                  if (isHold) Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: Colors.indigo, borderRadius: BorderRadius.circular(4)), child: const Text('هلدینگ', style: TextStyle(fontSize: 9, color: Colors.white))),
                  if (_tabIndex == 1 && s['inTop20'] == true) Container(margin: const EdgeInsets.only(right: 4), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)), child: const Text('۲۰ برتر', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold))),
                  if (hasData) Container(margin: const EdgeInsets.only(right: 4), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: Colors.blueGrey.withOpacity(0.5), borderRadius: BorderRadius.circular(4)), child: Text(data['industry'].toString(), style: const TextStyle(fontSize: 8, color: Colors.white))),
                ]),
                const SizedBox(height: 6),
                Text(
                  'قیمت: ${(s['close'] as double).toStringAsFixed(0)} | RSI: ${(s['rsi'] as double).toStringAsFixed(0)} | ADX: ${s['adx'] != null ? (s['adx'] as double).toStringAsFixed(0) : "-"}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                if (hasData)
                  Text(
                    isHold
                        ? 'P/NAV: ${s['pNav'] != null ? "${((s['pNav'] as double) * 100).toStringAsFixed(0)}٪" : "-"}'
                        : 'P/E: ${(s['pe'] as double) == 0 ? "-" : (s['pe'] as double).toStringAsFixed(1)} | ROE: ${(data['roe'] as num?)?.toStringAsFixed(0) ?? "-"}٪',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              // ⭐ برچسب سیگنال تکنیکال
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: signal.color.withOpacity(0.25), borderRadius: BorderRadius.circular(6), border: Border.all(color: signal.color)),
                child: Text(signal.fa, style: TextStyle(fontSize: 10, color: signal.color, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 4),
              Directionality(textDirection: TextDirection.ltr, child: Text('$score/$maxScore', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: scoreColor))),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> s) {
    final withFundCount = _stocks.where((x) => x['hasFundamental'] == true).length;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StockDetailsSheet(stock: s, withFundCount: withFundCount),
    );
  }
}

// ═══════ صفحه جزئیات ═══════
class StockDetailsSheet extends StatefulWidget {
  final Map<String, dynamic> stock;
  final int withFundCount;
  const StockDetailsSheet({super.key, required this.stock, required this.withFundCount});
  @override State<StockDetailsSheet> createState() => _StockDetailsSheetState();
}

class _StockDetailsSheetState extends State<StockDetailsSheet> {
  bool _loadingExtra = true;
  List<Map<String, dynamic>> _bids = [];
  List<Map<String, dynamic>> _asks = [];
  double? _buyRealVol, _sellRealVol;

  static const _h = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Referer': 'https://www.tsetmc.com/',
  };

  @override
  void initState() { super.initState(); _loadExtra(); }

  Future<void> _loadExtra() async {
    final insCode = widget.stock['insCode'] as String? ?? '';
    if (insCode.isEmpty) { if (mounted) setState(() => _loadingExtra = false); return; }
    try {
      final httpClient = HttpClient();
      httpClient.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
      final client = IOClient(httpClient);
      await Future.wait([
        _fetchOrderBook(client, insCode),
        _fetchMoneyFlow(client, insCode),
      ]);
    } catch (_) {}
    if (mounted) setState(() => _loadingExtra = false);
  }

  Future<void> _fetchOrderBook(http.Client client, String insCode) async {
    try {
      final res = await client.get(Uri.parse('https://cdn.tsetmc.com/api/BestLimits/$insCode'), headers: _h).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return;
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      final List list = data['bestLimits'] ?? [];
      if (list.isEmpty) return;
      final Map m = Map<String, dynamic>.from(list.first);
      if (mounted) {
        setState(() {
          _bids = _extractOrders(m, 'pd', 'qd');
          _asks = _extractOrders(m, 'po', 'qo');
        });
      }
    } catch (_) {}
  }

  List<Map<String, dynamic>> _extractOrders(Map m, String priceKey, String volKey) {
    final list = <Map<String, dynamic>>[];
    for (int i = 1; i <= 5; i++) {
      final price = _tryDouble(m, ['${priceKey}Price$i']);
      final volume = _tryDouble(m, ['${volKey}Volume$i']);
      if (price != null && price > 0) list.add({'price': price, 'volume': volume ?? 0.0});
    }
    return list;
  }

  Future<void> _fetchMoneyFlow(http.Client client, String insCode) async {
    for (final path in [
      'https://cdn.tsetmc.com/api/ClientType/GetClientType/$insCode/1/0',
      'https://cdn.tsetmc.com/api/ClientType/GetClientTypeHistory/$insCode',
    ]) {
      try {
        final res = await client.get(Uri.parse(path), headers: _h).timeout(const Duration(seconds: 10));
        if (res.statusCode != 200) continue;
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        final dynamic raw = data['clientType'];
        if (raw == null) continue;
        Map m = {};
        if (raw is List && raw.isNotEmpty) m = Map<String, dynamic>.from(raw.first);
        else if (raw is Map) m = Map<String, dynamic>.from(raw);
        final buyVol = _tryDouble(m, ['buy_I_Volume', 'Buy_I_Volume']);
        final sellVol = _tryDouble(m, ['sell_I_Volume', 'Sell_I_Volume']);
        if (buyVol != null || sellVol != null) {
          if (mounted) setState(() { _buyRealVol = buyVol; _sellRealVol = sellVol; });
          return;
        }
      } catch (_) {}
    }
  }

  double? _tryDouble(Map m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v == null) continue;
      final d = double.tryParse(v.toString());
      if (d != null && !d.isNaN && !d.isInfinite) return d;
    }
    return null;
  }

  String _calcReturn(List<double> prices, int daysAgo) {
    if (prices.length <= daysAgo + 1) return '—';
    final current = prices.last;
    final past = prices[prices.length - 1 - daysAgo];
    if (past <= 0) return '—';
    final pct = ((current - past) / past) * 100;
    return '${pct >= 0 ? "+" : ""}${pct.toStringAsFixed(1)}٪';
  }

  Color _returnColor(List<double> prices, int daysAgo) {
    if (prices.length <= daysAgo + 1) return Colors.grey;
    final current = prices.last;
    final past = prices[prices.length - 1 - daysAgo];
    if (past <= 0) return Colors.grey;
    return current >= past ? Colors.green : Colors.red;
  }

  String _fmtVol(double? v) {
    if (v == null) return '—';
    if (v >= 1e9) return '${(v / 1e9).toStringAsFixed(2)}B';
    if (v >= 1e6) return '${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return '${(v / 1e3).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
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
    final price = (widget.stock['close'] as num?)?.toDouble() ?? 0;
    final symbol = widget.stock['symbol']?.toString() ?? '';
    showModalBottomSheet(context: context, isScrollControlled: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => PositionCalculatorSheet(currentPriceRial: price, symbol: symbol));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.stock;
    final data = s['data'] as Map<String, dynamic>?;
    final isHold = s['isHold'] as bool? ?? false;
    final historyPrices = (s['historyPrices'] as List?)?.whereType<double>().toList() ?? <double>[];
    final signal = s['signal'] as TechSignal;
    final closes = historyPrices;
    final currentClose = closes.isNotEmpty ? closes.last : (s['close'] as double);
    final sma5 = s['sma5'] as double?;
    final adx = s['adx'] as double?;
    final rsi = s['rsi'] as double;
    final prevRsi = s['prevRsi'] as double;
    final macd = s['macd'] as double;
    final macdSignal = s['macd_signal'] as double;
    final prevMacd = s['prevMacd'] as double;
    final prevSignal = s['prevSignal'] as double;
    final hasSellQueue = s['hasSellQueue'] as bool?;
    final queueChecked = s['queueChecked'] as bool? ?? false;
    final volumeConfirmed = s['volumeConfirmed'] as bool? ?? false;

    // شروط خرید
    final buyConditions = <Map<String, dynamic>>[
      {'label': 'ADX > 25', 'pass': adx != null && adx > 25, 'value': adx != null ? adx.toStringAsFixed(1) : '—'},
      {'label': 'کلوز بالای SMA5', 'pass': sma5 != null && currentClose > sma5, 'value': sma5 != null ? '${currentClose.toStringAsFixed(0)} vs ${sma5.toStringAsFixed(0)}' : '—'},
      {'label': 'RSI > 30 یا تثبیت بالای 50', 'pass': (prevRsi <= 30 && rsi > 30) || rsi > 50, 'value': '${rsi.toStringAsFixed(1)} (قبلی ${prevRsi.toStringAsFixed(1)})'},
      {'label': 'کراس صعودی MACD', 'pass': macd > macdSignal && prevMacd <= prevSignal, 'value': '${macd.toStringAsFixed(0)} vs ${macdSignal.toStringAsFixed(0)}'},
      {'label': 'تایید حجم (بالای میانگین 20 روز)', 'pass': volumeConfirmed, 'value': volumeConfirmed ? '✓' : '✗'},
      if (queueChecked) {'label': 'بدون صف فروش سنگین', 'pass': hasSellQueue == false, 'value': hasSellQueue == true ? 'صف فروش' : 'بدون صف'},
    ];

    // شروط فروش
    final sellConditions = <Map<String, dynamic>>[
      {'label': 'ADX > 25', 'pass': adx != null && adx > 25, 'value': adx != null ? adx.toStringAsFixed(1) : '—'},
      {'label': 'کلوز زیر SMA5', 'pass': sma5 != null && currentClose < sma5, 'value': sma5 != null ? '${currentClose.toStringAsFixed(0)} vs ${sma5.toStringAsFixed(0)}' : '—'},
      {'label': 'RSI < 70 یا از دست دادن 50', 'pass': (prevRsi >= 70 && rsi < 70) || rsi < 50, 'value': '${rsi.toStringAsFixed(1)}'},
      {'label': 'کراس نزولی MACD', 'pass': macd < macdSignal && prevMacd >= prevSignal, 'value': '${macd.toStringAsFixed(0)} vs ${macdSignal.toStringAsFixed(0)}'},
      if (queueChecked) {'label': 'صف فروش یا عرضه سنگین', 'pass': hasSellQueue == true, 'value': hasSellQueue == true ? 'صف فروش' : 'بدون صف'},
    ];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.all(20),
        children: [
          Row(children: [
            Text(s['symbol'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Spacer(),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.2), borderRadius: BorderRadius.circular(8)), child: Text('امتیاز: ${s['finalScore']}/100', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
          ]),
          const SizedBox(height: 12),

          // ⭐ سیگنال تکنیکال
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: signal.color.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: signal.color, width: 2)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(signal == TechSignal.strongBuy || signal == TechSignal.buy ? Icons.trending_up : (signal == TechSignal.neutral ? Icons.remove : Icons.trending_down), color: signal.color, size: 28),
              const SizedBox(width: 10),
              Text('سیگنال تکنیکال: ${signal.fa}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: signal.color)),
            ]),
          ),

          if (data != null && s['inTop20'] == true)
            Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green)), child: Row(children: [const Icon(Icons.verified, color: Colors.green, size: 20), const SizedBox(width: 8), Expanded(child: Text('جز ۲۰ سهم برتر بنیادی (رتبه ${s['fundamentalRank']} از ${widget.withFundCount})', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)))])),

          const Divider(height: 24),
          _detailRow('قیمت پایانی', '${(s['close'] as double).toStringAsFixed(0)} ریال'),
          _detailRow('ارزش معاملات', '${((s['val'] as double) / 1e10).toStringAsFixed(1)} میلیارد تومان'),

          // ⭐ شروط خرید
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('شروط سیگنال خرید', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.green))),
          ...buyConditions.map((c) => _conditionRow(c['label'], c['pass'] as bool, c['value'] as String)),

          // ⭐ شروط فروش
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('شروط سیگنال فروش', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.red))),
          ...sellConditions.map((c) => _conditionRow(c['label'], c['pass'] as bool, c['value'] as String)),

          const Divider(height: 24),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('تحلیل بنیادی (۷۰ امتیاز)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue))),
          if (data != null) ...[
            _detailRow('امتیاز بنیادی', '${(s['fundamentalScore'] as double).toStringAsFixed(1)} / 70'),
            _detailRow('ROE', '${(data['roe'] as num?)?.toStringAsFixed(1) ?? '-'}٪'),
            _detailRow('D/E', '${(data['de'] as num?)?.toStringAsFixed(2) ?? '-'}'),
            _detailRow('حاشیه سود', '${(data['margin'] as num?)?.toStringAsFixed(1) ?? '-'}٪'),
            _detailRow('رشد فروش', '${(data['salesGrowth'] as num?)?.toStringAsFixed(0) ?? '-'}٪'),
            _detailRow('درصد تقسیم سود', '${(data['div'] as num?)?.toStringAsFixed(0) ?? '-'}٪'),
            _detailRow('صنعت', data['industry']?.toString() ?? '-'),
          ] else
            const Padding(padding: EdgeInsets.all(12), child: Text('داده‌های بنیادی کامل نیست', style: TextStyle(color: Colors.orange, fontSize: 12))),

          const Divider(height: 24),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('تحلیل تکنیکال', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue))),
          _detailRow('RSI (14)', '${rsi.toStringAsFixed(1)} (قبلی: ${prevRsi.toStringAsFixed(1)})'),
          _detailRow('ADX', adx != null ? adx.toStringAsFixed(1) : '—'),
          _detailRow('SMA 5', sma5 != null ? sma5.toStringAsFixed(0) : '—'),
          _detailRow('MACD', '${macd.toStringAsFixed(0)} / سیگنال ${macdSignal.toStringAsFixed(0)}', color: macd > macdSignal ? Colors.green : Colors.red),

          const Divider(height: 24),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('بازدهی تاریخی', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue))),
          if (historyPrices.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('داده تاریخی کافی نیست', style: TextStyle(color: Colors.orange, fontSize: 12)))
          else Wrap(spacing: 8, runSpacing: 8, children: [
            _returnChip('۱ هفته', _calcReturn(historyPrices, 5), _returnColor(historyPrices, 5)),
            _returnChip('۱ ماه', _calcReturn(historyPrices, 21), _returnColor(historyPrices, 21)),
            _returnChip('۳ ماه', _calcReturn(historyPrices, 63), _returnColor(historyPrices, 63)),
            _returnChip('۶ ماه', _calcReturn(historyPrices, 126), _returnColor(historyPrices, 126)),
            _returnChip('۱ سال', _calcReturn(historyPrices, 250), _returnColor(historyPrices, 250)),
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
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('عرضه و تقاضا', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blue))),
          if (_loadingExtra) _loadingRow('بارگذاری...')
          else Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _orderBookColumn('تقاضا', _bids, Colors.green)),
            const SizedBox(width: 12),
            Expanded(child: _orderBookColumn('عرضه', _asks, Colors.red)),
          ]),

          const SizedBox(height: 20),
          ElevatedButton.icon(onPressed: _openCalculator, icon: const Icon(Icons.calculate, size: 20), label: const Text('ماشین‌حساب پوزیشن', style: TextStyle(fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48), backgroundColor: Colors.blue, foregroundColor: Colors.white)),

          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: const Text('⚠️ سیگنال‌ها بر اساس RSI، MACD، ADX، SMA5، حجم و صف فروش است. تحلیل صرفاً آموزشی است.', style: TextStyle(fontSize: 11, color: Colors.grey))),
        ],
      ),
    );
  }

  Widget _conditionRow(String label, bool pass, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Icon(pass ? Icons.check_circle : Icons.cancel, color: pass ? Colors.green : Colors.red, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
        Text(value, style: TextStyle(fontSize: 11, color: pass ? Colors.green : Colors.grey, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _detailRow(String label, String value, {Color? color}) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)), Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color ?? Colors.white))]));
  }

  Widget _returnChip(String period, String value, Color color) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.5))), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(period, style: const TextStyle(fontSize: 10, color: Colors.grey)), const SizedBox(height: 2), Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color))]));
  }

  Widget _flowCard(String label, String value, Color color) {
    return Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.4))), child: Column(children: [Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey), textAlign: TextAlign.center), const SizedBox(height: 4), Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color))]));
  }

  Widget _orderBookColumn(String title, List<Map<String, dynamic>> orders, Color color) {
    return Column(children: [
      Container(padding: const EdgeInsets.symmetric(vertical: 6), decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(6)), child: Text(title, textAlign: TextAlign.center, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12))),
      const SizedBox(height: 6),
      ...orders.map((o) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_fmtVol(o['volume'] as double), style: const TextStyle(fontSize: 11, color: Colors.grey)), Text((o['price'] as double).toStringAsFixed(0), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color))]))),
      if (orders.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text('—', style: TextStyle(color: Colors.grey))),
    ]);
  }

  Widget _loadingRow(String text) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)), const SizedBox(width: 8), Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey))]));
  }
}

// ═══════ ماشین‌حساب پوزیشن ═══════
class PositionCalculatorSheet extends StatefulWidget {
  final double currentPriceRial;
  final String symbol;
  const PositionCalculatorSheet({super.key, required this.currentPriceRial, required this.symbol});
  @override State<PositionCalculatorSheet> createState() => _PositionCalculatorSheetState();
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
    if (riskPct <= 0 || riskPct > 10) { setState(() => _error = 'ریسک باید بین ۰ تا ۱۰ درصد باشد'); return; }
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
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: const Text('حجم خرید بر اساس سرمایه، حد ضرر و ریسک.', style: TextStyle(fontSize: 11, color: Colors.grey))),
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
