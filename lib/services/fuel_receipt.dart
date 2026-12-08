class FuelReceipt {
  const FuelReceipt({
    this.date,
    this.fuelType,
    this.station,
    this.liters,
    this.price,
    this.total,
  });

  final DateTime? date;
  final String? fuelType;
  final String? station;
  final double? liters;
  final double? price;
  final double? total;
}

FuelReceipt? parseFuelReceipt(List<String> lines, {required DateTime now}) {
  final text = lines.join(' ').toUpperCase();
  final dateMatch = RegExp(
    r'\b(\d{1,2})\s*[/.-]\s*(\d{1,2})\s*[/.-]\s*(\d{4})\b'
    r'(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?',
  ).firstMatch(text);
  DateTime? date;
  if (dateMatch != null) {
    final day = int.parse(dateMatch[1]!);
    final month = int.parse(dateMatch[2]!);
    final printedYear = int.parse(dateMatch[3]!);
    final year = printedYear >= 2500 ? printedYear - 543 : printedYear;
    final hour = int.parse(dateMatch[4] ?? '0');
    final minute = int.parse(dateMatch[5] ?? '0');
    final second = int.parse(dateMatch[6] ?? '0');
    final candidate = DateTime(year, month, day, hour, minute, second);
    if (candidate.day == day &&
        candidate.month == month &&
        hour < 24 &&
        minute < 60 &&
        second < 60 &&
        year >= 2000 &&
        candidate.isBefore(DateTime(now.year, now.month, now.day + 2))) {
      date = candidate;
    }
  }

  final fuelType = switch (RegExp(
    r'\b(E20|E85|B7|LPG|NGV)\b',
  ).firstMatch(text)?[0]) {
    'E20' => 'แก๊สโซฮอล์ E20',
    'E85' => 'แก๊สโซฮอล์ E85',
    'B7' => 'ดีเซล B7',
    final type => type,
  };
  final station = RegExp(r'\bPT\s+MAX\b').hasMatch(text) ? 'PT' : null;
  const decimal = r'(\d[\d,]*\.\d{2})(?!\d)';
  final amounts = RegExp('$decimal\\s*L\\b.{0,90}?@\\s*$decimal\\s+$decimal');
  final amountMatches = amounts.allMatches(text).toList();
  for (final match in amountMatches) {
    final liters = double.parse(match[1]!.replaceAll(',', ''));
    final price = double.parse(match[2]!.replaceAll(',', ''));
    final total = double.parse(match[3]!.replaceAll(',', ''));
    // The displayed volume can be rounded to two decimal places.
    if (liters > 0 &&
        price > 0 &&
        total > 0 &&
        (liters * price - total).abs() <= price * 0.005 + 0.01) {
      return FuelReceipt(
        date: date,
        fuelType: fuelType,
        station: station,
        liters: liters,
        price: price,
        total: total,
      );
    }
  }
  // If the volume was unreadable, require a price marker and a currency
  // marker so an unrelated number cannot become the total.
  final pricePairs =
      RegExp(
        '@\\s*$decimal\\s+$decimal\\s*(?:฿|บาท|THB\\b|B\\b)',
      ).allMatches(text).toList();
  if (amountMatches.isEmpty && pricePairs.length == 1) {
    final match = pricePairs.single;
    final price = double.parse(match[1]!.replaceAll(',', ''));
    final total = double.parse(match[2]!.replaceAll(',', ''));
    if (price.isFinite && total.isFinite && price > 0 && total > 0) {
      return FuelReceipt(
        date: date,
        fuelType: fuelType,
        station: station,
        price: price,
        total: total,
      );
    }
  }
  if (date == null && fuelType == null && station == null) return null;
  return FuelReceipt(date: date, fuelType: fuelType, station: station);
}
