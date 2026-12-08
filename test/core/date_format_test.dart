import 'package:drivercash/core/utils/date_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatTanggal memakai nama hari dan bulan Indonesia', () {
    expect(formatTanggal(DateTime(2026, 12, 9)), 'Rabu, 9 Des 2026');
    expect(formatTanggalPendek(DateTime(2026, 8, 17)), '17 Agu 2026');
  });

  test('formatJam memakai 24 jam dengan nol di depan', () {
    expect(formatJam(DateTime(2026, 12, 9, 8, 5)), '08:05');
    expect(formatJam(DateTime(2026, 12, 9, 21, 30)), '21:30');
  });

  test('labelHari: Hari ini, Kemarin, atau tanggal lengkap', () {
    final sekarang = DateTime(2026, 12, 9, 10);
    expect(labelHari(DateTime(2026, 12, 9, 23), sekarang: sekarang), 'Hari ini');
    expect(labelHari(DateTime(2026, 12, 8, 7), sekarang: sekarang), 'Kemarin');
    expect(labelHari(DateTime(2026, 12, 1), sekarang: sekarang), 'Selasa, 1 Des 2026');
  });
}