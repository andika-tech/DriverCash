import 'package:drivercash/core/utils/currency_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatRupiah memakai titik sebagai pemisah ribuan', () {
    expect(formatRupiah(1250000), 'Rp 1.250.000');
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(500), 'Rp 500');
  });

  test('formatRupiah menangani angka negatif', () {
    expect(formatRupiah(-35000), '-Rp 35.000');
  });
}