import 'package:drivercash/core/utils/report_range.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 9 Des 2026 adalah hari Rabu.
  final rabu = DateTime(2026, 12, 9, 15, 30);

  test('Harian: satu hari penuh', () {
    final r = rangeFor(ReportPeriod.harian, rabu);
    expect(r.from, DateTime(2026, 12, 9));
    expect(r.toExclusive, DateTime(2026, 12, 10));
    expect(r.dayCount, 1);
  });

  test('Mingguan: Senin sampai Minggu', () {
    final r = rangeFor(ReportPeriod.mingguan, rabu);
    expect(r.from, DateTime(2026, 12, 7));
    expect(r.toExclusive, DateTime(2026, 12, 14));
    expect(r.dayCount, 7);
  });

  test('Bulanan: tanggal 1 sampai akhir bulan', () {
    final r = rangeFor(ReportPeriod.bulanan, rabu);
    expect(r.from, DateTime(2026, 12, 1));
    expect(r.toExclusive, DateTime(2027, 1, 1));
    expect(r.dayCount, 31);
  });

  test('Menggeser periode, termasuk pergantian tahun', () {
    expect(geserAnchor(ReportPeriod.bulanan, rabu, 1), DateTime(2027, 1, 1));
    expect(geserAnchor(ReportPeriod.bulanan, DateTime(2026, 1, 15), -1),
        DateTime(2025, 12, 1));
    expect(geserAnchor(ReportPeriod.mingguan, rabu, -1), DateTime(2026, 12, 2));
    expect(geserAnchor(ReportPeriod.harian, rabu, 1), DateTime(2026, 12, 10));
  });

  test('Label rentang dan kesamaan DateRange', () {
    expect(labelRange(ReportPeriod.bulanan, rangeFor(ReportPeriod.bulanan, rabu)),
        'Desember 2026');
    expect(labelRange(ReportPeriod.mingguan, rangeFor(ReportPeriod.mingguan, rabu)),
        '7 Des 2026 - 13 Des 2026');
    expect(rangeFor(ReportPeriod.harian, rabu),
        rangeFor(ReportPeriod.harian, DateTime(2026, 12, 9, 1)));
  });
}