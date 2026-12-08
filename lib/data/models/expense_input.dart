import 'enums.dart';

/// Data pengeluaran yang diisi pengguna di form (belum tersimpan).
class ExpenseInput {
  const ExpenseInput({
    required this.amount,
    required this.category,
    required this.spentAt,
    this.platformId,
    this.description,
  });

  final int amount;
  final ExpenseCategory category;
  final DateTime spentAt;

  /// null = tidak terkait platform tertentu.
  final String? platformId;
  final String? description;

  /// Mengembalikan pesan kesalahan, atau null jika data sudah benar.
  String? validate({DateTime? sekarang}) {
    final now = sekarang ?? DateTime.now();
    if (amount <= 0) {
      return 'Jumlah pengeluaran harus lebih dari Rp 0.';
    }
    if (spentAt.isAfter(now.add(const Duration(minutes: 5)))) {
      return 'Waktu pengeluaran tidak boleh di masa depan.';
    }
    return null;
  }
}