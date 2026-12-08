import 'package:drift/drift.dart';

import '../../core/utils/id_generator.dart';
import '../database/database.dart';
import '../models/enums.dart';
import '../models/expense_input.dart';
import '../models/order_input.dart';
import '../models/wallet_rules.dart';
import 'settings_repository.dart';

/// Pintu ke tabel wallet_transactions dan balance_snapshots.
/// Saldo sebuah dompet = jumlah SEMUA mutasinya (satu sumber kebenaran).
class WalletRepository {
  WalletRepository(this._db) : _settings = SettingsRepository(_db);

  final AppDatabase _db;
  final SettingsRepository _settings;

  Future<void> _catat(
    WalletEntry e, {
    required DateTime waktu,
    String? orderId,
    String? expenseId,
  }) async {
    await _db.into(_db.walletTransactions).insert(
          WalletTransactionsCompanion.insert(
            id: newId(),
            walletType: e.walletType,
            platformId: Value(e.platformId),
            type: e.type,
            amount: e.amount,
            occurredAt: waktu,
            relatedOrderId: Value(orderId),
            relatedExpenseId: Value(expenseId),
            note: Value(e.note),
          ),
        );
  }

  /// Panggil di dalam transaksi database milik pemanggil.
  Future<void> postOrder({
    required String orderId,
    required OrderInput input,
  }) async {
    final dariPlatform = await _settings.getBool(
      SettingsRepository.cashCommissionKey(input.platformId),
      defaultValue: true,
    );
    final daftar = WalletRules.forOrder(
      platformId: input.platformId,
      paymentMethod: input.paymentMethod,
      grossFare: input.grossFare,
      commission: input.commission,
      tax: input.tax,
      bonus: input.bonus,
      tip: input.tip,
      cashDeductionFromPlatform: dariPlatform,
    );
    for (final e in daftar) {
      await _catat(e, waktu: input.orderedAt, orderId: orderId);
    }
  }

  Future<void> postExpense({
    required String expenseId,
    required ExpenseInput input,
  }) async {
    final daftar = WalletRules.forExpense(
      amount: input.amount,
      platformId: input.platformId,
    );
    for (final e in daftar) {
      await _catat(e, waktu: input.spentAt, expenseId: expenseId);
    }
  }

  Future<void> removeForOrder(String orderId) async {
    await (_db.delete(_db.walletTransactions)
          ..where((t) => t.relatedOrderId.equals(orderId)))
        .go();
  }

  Future<void> removeForExpense(String expenseId) async {
    await (_db.delete(_db.walletTransactions)
          ..where((t) => t.relatedExpenseId.equals(expenseId)))
        .go();
  }

  /// Saldo semua dompet (dompet tanpa mutasi = 0).
  Future<Map<WalletType, int>> balances() async {
    final hasil = {for (final t in WalletType.values) t: 0};
    final rows = await _db.select(_db.walletTransactions).get();
    for (final r in rows) {
      hasil[r.walletType] = (hasil[r.walletType] ?? 0) + r.amount;
    }
    return hasil;
  }

  Future<int> balanceOf(WalletType t) async => (await balances())[t] ?? 0;

  /// Mencatat saldo (awal atau hasil rekonsiliasi).
  /// - Riwayat saldo disimpan sebagai baris BARU (tidak menimpa).
  /// - Selisih terhadap hitungan aplikasi dicatat sebagai penyesuaian.
  /// Mengembalikan selisih (aktual - hitungan aplikasi).
  Future<int> setBalance({
    required WalletType walletType,
    String? platformId,
    required int actual,
    required SnapshotKind kind,
  }) {
    return _db.transaction(() async {
      final hitungan = await balanceOf(walletType);
      final selisih = actual - hitungan;
      final sekarang = DateTime.now();

      await _db.into(_db.balanceSnapshots).insert(
            BalanceSnapshotsCompanion.insert(
              id: newId(),
              walletType: walletType,
              platformId: Value(platformId),
              amount: actual,
              kind: kind,
              recordedAt: sekarang,
            ),
          );

      if (selisih != 0) {
        await _catat(
          WalletEntry(
            walletType: walletType,
            platformId: platformId,
            amount: selisih,
            type: WalletTxType.adjustment,
            note: kind == SnapshotKind.starting
                ? 'Saldo awal'
                : 'Penyesuaian rekonsiliasi',
          ),
          waktu: sekarang,
        );
      }
      return selisih;
    });
  }

  /// Isi saldo (masuk) atau tarik saldo (keluar). [jumlah] harus positif.
  Future<void> addManual({
    required WalletType walletType,
    String? platformId,
    required WalletTxType type,
    required int jumlah,
  }) async {
    final bertanda = type == WalletTxType.withdrawal ? -jumlah : jumlah;
    await _catat(
      WalletEntry(
        walletType: walletType,
        platformId: platformId,
        amount: bertanda,
        type: type,
        note: type.label,
      ),
      waktu: DateTime.now(),
    );
  }

  Future<List<WalletTransaction>> recent({int limit = 40}) {
    return (_db.select(_db.walletTransactions)
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ])
          ..limit(limit))
        .get();
  }
}