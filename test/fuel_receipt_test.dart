import 'package:carcare/services/fuel_receipt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 8);

  test('reads the fuel line and ignores payment and loyalty numbers', () {
    final result =
        parseFuelReceipt([
          'Tran No: 26125262G2527A002431',
          '06/12/2026 13:46:30',
          '27.47 L PT MAX E20 @29.85 820.00 B',
          '820.00 B',
          'Max Card: 124XXX6651',
          '1,018',
        ], now: now)!;

    expect(result.date, DateTime(2026, 12, 6, 13, 46, 30));
    expect(result.fuelType, 'แก๊สโซฮอล์ E20');
    expect(result.station, 'PT');
    expect(result.liters, 27.47);
    expect(result.price, 29.85);
    expect(result.total, 820);
  });

  test('rejects inconsistent amounts and keeps a valid Buddhist date', () {
    final result =
        parseFuelReceipt([
          '06/12/2569',
          '27.47 L E20 @29.85 1,820.00 B',
        ], now: now)!;

    expect(result.date, DateTime(2026, 12, 6));
    expect(result.total, isNull);
    expect(result.liters, isNull);
  });

  test('reads both prices when the volume is missing', () {
    final result =
        parseFuelReceipt([
          'PT MAX E20 @29.85 820.00 B',
          'Max Card: 124XXX6651',
        ], now: now)!;

    expect(result.price, 29.85);
    expect(result.total, 820);
    expect(result.liters, isNull);
  });

  test('ignores unrelated identifiers and invalid dates', () {
    expect(
      parseFuelReceipt(['31/02/2026', '1246651', '1,018'], now: now),
      isNull,
    );
  });
}
