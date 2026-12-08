/// ID tetap untuk dua platform bawaan.
class PlatformIds {
  PlatformIds._();

  static const maxim = 'maxim';
  static const grab = 'grab';
}

enum PaymentMethod {
  cash,
  qris,
  other;

  String get label => switch (this) {
        PaymentMethod.cash => 'Tunai',
        PaymentMethod.qris => 'QRIS',
        PaymentMethod.other => 'Lainnya',
      };
}

enum ExpenseCategory {
  fuel,
  parking,
  food,
  maintenance,
  other;

  String get label => switch (this) {
        ExpenseCategory.fuel => 'Bensin',
        ExpenseCategory.parking => 'Parkir',
        ExpenseCategory.food => 'Makan',
        ExpenseCategory.maintenance => 'Servis Motor',
        ExpenseCategory.other => 'Lainnya',
      };
}

/// Jenis "kantong" uang yang dilacak terpisah.
enum WalletType {
  maximCredit,
  maximCash,
  grabDriver,
  cashOnHand,
  qris,
  personalCash,
  otherWallet;

  String get label => switch (this) {
        WalletType.maximCredit => 'Saldo Kredit Maxim',
        WalletType.maximCash => 'Dompet Tunai Maxim',
        WalletType.grabDriver => 'Saldo Driver Grab',
        WalletType.cashOnHand => 'Uang Tunai dari Pelanggan',
        WalletType.qris => 'Penerimaan QRIS',
        WalletType.personalCash => 'Kas Pribadi',
        WalletType.otherWallet => 'Dompet Lain',
      };
}

/// Jenis mutasi pada sebuah kantong uang.
enum WalletTxType {
  orderIncome,
  expense,
  topUp,
  withdrawal,
  adjustment;

  String get label => switch (this) {
        WalletTxType.orderIncome => 'Pendapatan Orderan',
        WalletTxType.expense => 'Pengeluaran',
        WalletTxType.topUp => 'Isi Saldo',
        WalletTxType.withdrawal => 'Tarik Saldo',
        WalletTxType.adjustment => 'Penyesuaian',
      };
}

/// starting = saldo awal kerja, reconciliation = hasil cocokkan dengan aplikasi platform.
enum SnapshotKind {
  starting,
  reconciliation;

  String get label => switch (this) {
        SnapshotKind.starting => 'Saldo Awal',
        SnapshotKind.reconciliation => 'Rekonsiliasi',
      };
}