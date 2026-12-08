import 'enums.dart';

/// Satu baris mutasi dompet yang akan dicatat. Positif = masuk, negatif = keluar.
class WalletEntry {
  const WalletEntry({
    required this.walletType,
    required this.amount,
    required this.type,
    required this.note,
    this.platformId,
  });

  final WalletType walletType;
  final int amount;
  final WalletTxType type;
  final String note;
  final String? platformId;
}

/// Aturan pembukuan murni (tanpa database) agar mudah diuji.
class WalletRules {
  WalletRules._();

  /// Dompet saldo milik platform tertentu. Maxim dan Grab tidak pernah dicampur.
  static WalletType platformWallet(String platformId) =>
      platformId == PlatformIds.grab
          ? WalletType.grabDriver
          : WalletType.maximCredit;

  /// Efek satu orderan pada dompet. Jumlah semua efek = pendapatan bersih orderan.
  static List<WalletEntry> forOrder({
    required String platformId,
    required PaymentMethod paymentMethod,
    required int grossFare,
    required int commission,
    required int tax,
    required int bonus,
    required int tip,
    required bool cashDeductionFromPlatform,
  }) {
    final platform = platformWallet(platformId);
    final hasil = <WalletEntry>[];

    void tambah(WalletType dompet, int jumlah, String catatan) {
      if (jumlah == 0) return;
      hasil.add(WalletEntry(
        walletType: dompet,
        platformId: platformId,
        amount: jumlah,
        type: WalletTxType.orderIncome,
        note: catatan,
      ));
    }

    final potongan = commission + tax;
    if (paymentMethod == PaymentMethod.cash) {
      // Pelanggan membayar tunai: uang fisik masuk ke tangan pengemudi.
      tambah(WalletType.cashOnHand, grossFare + tip, 'Uang tunai dari pelanggan');
      tambah(
        cashDeductionFromPlatform ? platform : WalletType.cashOnHand,
        -potongan,
        'Komisi dan pajak',
      );
    } else {
      // Non-tunai: uang masuk ke saldo platform, sudah dikurangi potongan.
      tambah(platform, grossFare - potongan + tip,
          'Pendapatan bersih (non-tunai)');
    }
    tambah(platform, bonus, 'Bonus');
    return hasil;
  }

  /// Pengeluaran dibayar dari uang tunai di tangan.
  static List<WalletEntry> forExpense({
    required int amount,
    String? platformId,
  }) {
    if (amount == 0) return const [];
    return [
      WalletEntry(
        walletType: WalletType.cashOnHand,
        platformId: platformId,
        amount: -amount,
        type: WalletTxType.expense,
        note: 'Pengeluaran',
      ),
    ];
  }
}