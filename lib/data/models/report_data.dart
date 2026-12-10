import 'daily_summary.dart';

/// Total satu hari di dalam laporan.
class DayTotal {
  const DayTotal({
    required this.day,
    required this.orders,
    required this.netIncome,
    required this.expenses,
  });

  final DateTime day;
  final int orders;

  /// Pendapatan bersih orderan hari itu (sebelum pengeluaran).
  final int netIncome;
  final int expenses;

  int get profit => netIncome - expenses;
  bool get adaAktivitas => orders > 0 || expenses > 0;
}

class ReportData {
  const ReportData({required this.summary, required this.days});

  final DailySummary summary;
  final List<DayTotal> days;

  /// Jumlah hari yang punya orderan.
  int get activeDays => days.where((d) => d.orders > 0).length;

  /// Rata-rata laba bersih per hari kerja (hari yang ada orderan).
  int get averageProfitPerActiveDay =>
      activeDays == 0 ? 0 : summary.netProfit ~/ activeDays;
}