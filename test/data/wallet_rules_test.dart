import 'package:drivercash/data/models/enums.dart';
import 'package:drivercash/data/models/wallet_rules.dart';
import 'package:flutter_test/flutter_test.dart';

int jumlah(List<WalletEntry> e, WalletType t) =>
    e.where((x) => x.walletType == t).fold(0, (a, x) => a + x.amount);

int total(List<WalletEntry> e) => e.fold(0, (a, x) => a + x.amount);

List<WalletEntry> order({
  String platform = PlatformIds.maxim,
  PaymentMethod metode = PaymentMethod.cash,
  bool dariPlatform = true,
}) =>
    WalletRules.forOrder(
      platformId: platform,
      paymentMethod: metode,
      grossFare: 20000,
      commission: 4000,
      tax: 500,
      bonus: 1000,
      tip: 2000,
      cashDeductionFromPlatform: dariPlatform,
    );

void main() {
  test('Order tunai: komisi dipotong dari saldo platform', () {
    final e = order();
    expect(jumlah(e, WalletType.cashOnHand), 22000);
    expect(jumlah(e, WalletType.maximCredit), -4500 + 1000);
    expect(total(e), 18500); // sama dengan pendapatan bersih
  });

  test('Order tunai dengan saklar mati: komisi dipotong dari tunai', () {
    final e = order(dariPlatform: false);
    expect(jumlah(e, WalletType.cashOnHand), 17500);
    expect(jumlah(e, WalletType.maximCredit), 1000);
    expect(total(e), 18500);
  });

  test('Order non-tunai: masuk ke saldo platform, tunai tidak berubah', () {
    final e = order(metode: PaymentMethod.qris);
    expect(jumlah(e, WalletType.cashOnHand), 0);
    expect(jumlah(e, WalletType.maximCredit), 18500);
    expect(total(e), 18500);
  });

  test('Order Grab memakai dompet Grab, bukan Maxim', () {
    final e = order(platform: PlatformIds.grab);
    expect(jumlah(e, WalletType.grabDriver), -3500);
    expect(jumlah(e, WalletType.maximCredit), 0);
  });

  test('Pengeluaran mengurangi tunai di tangan', () {
    final e = WalletRules.forExpense(amount: 25000);
    expect(jumlah(e, WalletType.cashOnHand), -25000);
    expect(e.single.type, WalletTxType.expense);
  });
}