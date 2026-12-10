import 'date_format.dart';
import 'date_utils.dart';

enum ReportPeriod {
  harian,
  mingguan,
  bulanan,
  kustom;

  String get label => switch (this) {
        ReportPeriod.harian => 'Harian',
        ReportPeriod.mingguan => 'Mingguan',
        ReportPeriod.bulanan => 'Bulanan',
        ReportPeriod.kustom => 'Kustom',
      };
}

/// Rentang waktu [from, toExclusive): batas bawah ikut, batas atas tidak.
class DateRange {
  const DateRange(this.from, this.toExclusive);

  final DateTime from;
  final DateTime toExclusive;

  /// Setiap hari (jam 00:00) di dalam rentang.
  List<DateTime> get days {
    final hasil = <DateTime>[];
    var d = from;
    while (d.isBefore(toExclusive)) {
      hasil.add(d);
      d = DateTime(d.year, d.month, d.day + 1);
    }
    return hasil;
  }

  int get dayCount => days.length;

  @override
  bool operator ==(Object other) =>
      other is DateRange &&
      other.from == from &&
      other.toExclusive == toExclusive;

  @override
  int get hashCode => Object.hash(from, toExclusive);
}

/// Rentang untuk sebuah periode di sekitar tanggal [anchor].
/// Minggu dimulai hari Senin.
DateRange rangeFor(ReportPeriod p, DateTime anchor, {DateRange? custom}) {
  final a = awalHari(anchor);
  switch (p) {
    case ReportPeriod.harian:
      return DateRange(a, awalHariBerikutnya(a));
    case ReportPeriod.mingguan:
      final senin = DateTime(a.year, a.month, a.day - (a.weekday - 1));
      return DateRange(senin, DateTime(senin.year, senin.month, senin.day + 7));
    case ReportPeriod.bulanan:
      return DateRange(DateTime(a.year, a.month, 1), DateTime(a.year, a.month + 1, 1));
    case ReportPeriod.kustom:
      return custom ?? DateRange(a, awalHariBerikutnya(a));
  }
}

/// Menggeser tanggal acuan satu periode ke depan (+1) atau ke belakang (-1).
DateTime geserAnchor(ReportPeriod p, DateTime anchor, int arah) {
  switch (p) {
    case ReportPeriod.harian:
      return DateTime(anchor.year, anchor.month, anchor.day + arah);
    case ReportPeriod.mingguan:
      return DateTime(anchor.year, anchor.month, anchor.day + 7 * arah);
    case ReportPeriod.bulanan:
      return DateTime(anchor.year, anchor.month + arah, 1);
    case ReportPeriod.kustom:
      return anchor;
  }
}

const _bulanPenuh = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String labelRange(ReportPeriod p, DateRange r) {
  switch (p) {
    case ReportPeriod.harian:
      return formatTanggal(r.from);
    case ReportPeriod.bulanan:
      return '${_bulanPenuh[r.from.month - 1]} ${r.from.year}';
    case ReportPeriod.mingguan:
    case ReportPeriod.kustom:
      final akhir = DateTime(
          r.toExclusive.year, r.toExclusive.month, r.toExclusive.day - 1);
      return '${formatTanggalPendek(r.from)} - ${formatTanggalPendek(akhir)}';
  }
}