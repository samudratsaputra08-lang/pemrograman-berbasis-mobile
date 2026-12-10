import 'package:flutter_test/flutter_test.dart';
import 'package:budgeta/utils/currency.dart';

void main() {
  group('formatRupiah', () {
    test('memformat ribuan dengan pemisah titik', () {
      expect(formatRupiah(545974), 'Rp 545.974');
    });

    test('memformat angka nol', () {
      expect(formatRupiah(0), 'Rp 0');
    });

    test('memformat jutaan', () {
      expect(formatRupiah(1000000), 'Rp 1.000.000');
    });
  });
}
