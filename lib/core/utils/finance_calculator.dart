/// Rumus keuangan murni (tanpa database) agar mudah diuji.
/// Semua angka adalah bilangan bulat Rupiah.
class FinanceCalculator {
  FinanceCalculator._();

  /// Pendapatan bersih satu orderan:
  /// Ongkos kotor - Komisi - Pajak + Bonus + Tip.
  /// Uang makanan/belanja pelanggan TIDAK termasuk di sini.
  static int netOrderIncome({
    required int grossFare,
    required int commission,
    required int tax,
    required int bonus,
    required int tip,
  }) {
    return grossFare - commission - tax + bonus + tip;
  }

  /// Laba bersih = total pendapatan bersih orderan - total pengeluaran.
  static int netProfit({
    required int totalNetOrderIncome,
    required int totalExpenses,
  }) {
    return totalNetOrderIncome - totalExpenses;
  }
}