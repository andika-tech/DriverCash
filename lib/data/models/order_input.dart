import '../../core/utils/finance_calculator.dart';
import 'enums.dart';

/// Data orderan yang diisi pengguna di form (belum tersimpan).
class OrderInput {
  const OrderInput({
    required this.platformId,
    required this.orderedAt,
    required this.grossFare,
    required this.paymentMethod,
    this.commission = 0,
    this.tax = 0,
    this.bonus = 0,
    this.tip = 0,
    this.notes,
  });

  final String platformId;
  final DateTime orderedAt;
  final int grossFare;
  final int commission;
  final int tax;
  final int bonus;
  final int tip;
  final PaymentMethod paymentMethod;
  final String? notes;

  /// Pendapatan bersih = Ongkos - Komisi - Pajak + Bonus + Tip.
  int get netIncome => FinanceCalculator.netOrderIncome(
        grossFare: grossFare,
        commission: commission,
        tax: tax,
        bonus: bonus,
        tip: tip,
      );

  /// Mengembalikan pesan kesalahan, atau null jika data sudah benar.
  String? validate({DateTime? sekarang}) {
    final now = sekarang ?? DateTime.now();
    if (grossFare <= 0) {
      return 'Ongkos jasa harus lebih dari Rp 0.';
    }
    if (commission + tax > grossFare) {
      return 'Komisi + pajak tidak boleh lebih besar dari ongkos jasa. '
          'Periksa lagi angkanya.';
    }
    if (orderedAt.isAfter(now.add(const Duration(minutes: 5)))) {
      return 'Waktu orderan tidak boleh di masa depan.';
    }
    return null;
  }
}