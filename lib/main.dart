(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.science, size: 80, color: Colors.grey), const SizedBox(height: 24),
      const Text('آیا سیستم کار می‌کند؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 8),
      const Text('با زدن دکمه زیر، امتیازهای گذشته با بازدهی آینده مقایسه می‌شوند.', textAlign: TextAlign.center),
      const SizedBox(height: 24), FilledButton(onPressed: _do, child: const Text('اجرای بک‌تست')),
    ]));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(color: _res!.hasPredictivePower ? Colors.green.withOpacity(.2) : Colors.red.withOpacity(.2), child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Icon(_res!.hasPredictivePower ? Icons.check_circle : Icons.warning, size: 48, color: _res!.hasPredictivePower ? Colors.green : Colors.red),
        const SizedBox(height: 8),
        Text(_res!.hasPredictivePower ? 'سیستم معتبر است' : 'سیستم ضعیف است', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text('همبستگی: ${_res!.correlation?.toStringAsFixed(3) ?? "—"}'),
      ]))),
      const SizedBox(height: 16), Center(child: OutlinedButton(onPressed: _do, child: const Text('اجرای مجدد'))),
    ]);
