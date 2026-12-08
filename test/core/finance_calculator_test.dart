import 'package:drivercash/core/utils/finance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Pendapatan bersih orderan sesuai rumus', () {
    final hasil = FinanceCalculator.netOrderIncome(
      grossFare: 20000,
      commission: 4000,
      tax: 500,
      bonus: 1000,
      tip: 2000,
    );
    // 20000 - 4000 - 500 + 1000 + 2000
    expect(hasil, 18500);
  });

  test('Laba bersih = pendapatan bersih - pengeluaran', () {
    expect(
      FinanceCalculator.netProfit(totalNetOrderIncome: 100000, totalExpenses: 30000),
      70000,
    );
  });

  test('Laba bersih bisa negatif jika pengeluaran lebih besar', () {
    expect(
      FinanceCalculator.netProfit(totalNetOrderIncome: 10000, totalExpenses: 25000),
      -15000,
    );
  });
}