/// Ringkasan keuangan untuk satu platform.
class PlatformSummary {
  const PlatformSummary({
    required this.platformId,
    required this.platformName,
    this.orderCount = 0,
    this.grossFare = 0,
    this.commission = 0,
    this.tax = 0,
    this.bonus = 0,
    this.tip = 0,
    this.expenses = 0,
    this.netOrderIncome = 0,
  });

  final String platformId;
  final String platformName;
  final int orderCount;
  final int grossFare;
  final int commission;
  final int tax;
  final int bonus;
  final int tip;

  /// Pengeluaran yang dikaitkan ke platform ini (opsional saat mencatat).
  final int expenses;
  final int netOrderIncome;

  int get netProfit => netOrderIncome - expenses;
}

/// Ringkasan seluruh platform untuk satu rentang waktu.
class DailySummary {
  const DailySummary({
    required this.platforms,
    required this.unassignedExpenses,
  });

  final List<PlatformSummary> platforms;

  /// Pengeluaran yang tidak dikaitkan ke platform mana pun.
  final int unassignedExpenses;

  int get orderCount => platforms.fold(0, (a, p) => a + p.orderCount);
  int get grossFare => platforms.fold(0, (a, p) => a + p.grossFare);
  int get commission => platforms.fold(0, (a, p) => a + p.commission);
  int get tax => platforms.fold(0, (a, p) => a + p.tax);
  int get bonus => platforms.fold(0, (a, p) => a + p.bonus);
  int get tip => platforms.fold(0, (a, p) => a + p.tip);
  int get netOrderIncome => platforms.fold(0, (a, p) => a + p.netOrderIncome);

  int get totalExpenses =>
      platforms.fold(0, (a, p) => a + p.expenses) + unassignedExpenses;

  int get netProfit => netOrderIncome - totalExpenses;
}