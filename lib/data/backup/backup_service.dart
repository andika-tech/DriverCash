import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/database.dart';
import '../models/enums.dart';

/// Kesalahan yang pesannya aman ditampilkan langsung ke pengguna.
class BackupException implements Exception {
  BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackupSummary {
  const BackupSummary({
    required this.orders,
    required this.expenses,
    required this.walletTransactions,
    required this.balanceSnapshots,
    this.exportedAt,
  });

  final int orders;
  final int expenses;
  final int walletTransactions;
  final int balanceSnapshots;
  final DateTime? exportedAt;
}

class _Parsed {
  _Parsed({
    required this.platforms,
    required this.sessions,
    required this.orders,
    required this.expenses,
    required this.snapshots,
    required this.transactions,
    required this.settings,
    required this.summary,
  });

  final List<PlatformsCompanion> platforms;
  final List<WorkingSessionsCompanion> sessions;
  final List<OrdersCompanion> orders;
  final List<ExpensesCompanion> expenses;
  final List<BalanceSnapshotsCompanion> snapshots;
  final List<WalletTransactionsCompanion> transactions;
  final List<AppSettingsCompanion> settings;
  final BackupSummary summary;
}

/// Ekspor dan impor seluruh data ke/dari JSON.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const appName = 'DriverCash';
  static const formatVersion = 1;

  String _t(DateTime d) => d.toUtc().toIso8601String();
  String? _tn(DateTime? d) => d == null ? null : _t(d);

  // ------------------------------------------------------------------ EKSPOR

  Future<String> exportJson() async {
    final platforms = await _db.select(_db.platforms).get();
    final sessions = await _db.select(_db.workingSessions).get();
    final orders = await _db.select(_db.orders).get();
    final expenses = await _db.select(_db.expenses).get();
    final snapshots = await _db.select(_db.balanceSnapshots).get();
    final txs = await _db.select(_db.walletTransactions).get();
    final settings = await _db.select(_db.appSettings).get();

    final data = <String, dynamic>{
      'app': appName,
      'formatVersion': formatVersion,
      'exportedAt': _t(DateTime.now()),
      'tables': {
        'platforms': [
          for (final r in platforms)
            {'id': r.id, 'name': r.name, 'createdAt': _t(r.createdAt)},
        ],
        'working_sessions': [
          for (final r in sessions)
            {
              'id': r.id,
              'startedAt': _t(r.startedAt),
              'endedAt': _tn(r.endedAt),
              'note': r.note,
              'createdAt': _t(r.createdAt),
            },
        ],
        'orders': [
          for (final r in orders)
            {
              'id': r.id,
              'platformId': r.platformId,
              'sessionId': r.sessionId,
              'orderedAt': _t(r.orderedAt),
              'grossFare': r.grossFare,
              'commission': r.commission,
              'tax': r.tax,
              'bonus': r.bonus,
              'tip': r.tip,
              'paymentMethod': r.paymentMethod.name,
              'notes': r.notes,
              'createdAt': _t(r.createdAt),
            },
        ],
        'expenses': [
          for (final r in expenses)
            {
              'id': r.id,
              'amount': r.amount,
              'category': r.category.name,
              'spentAt': _t(r.spentAt),
              'platformId': r.platformId,
              'description': r.description,
              'createdAt': _t(r.createdAt),
            },
        ],
        'balance_snapshots': [
          for (final r in snapshots)
            {
              'id': r.id,
              'walletType': r.walletType.name,
              'platformId': r.platformId,
              'amount': r.amount,
              'kind': r.kind.name,
              'sessionId': r.sessionId,
              'recordedAt': _t(r.recordedAt),
              'note': r.note,
              'createdAt': _t(r.createdAt),
            },
        ],
        'wallet_transactions': [
          for (final r in txs)
            {
              'id': r.id,
              'walletType': r.walletType.name,
              'platformId': r.platformId,
              'type': r.type.name,
              'amount': r.amount,
              'occurredAt': _t(r.occurredAt),
              'relatedOrderId': r.relatedOrderId,
              'relatedExpenseId': r.relatedExpenseId,
              'note': r.note,
              'createdAt': _t(r.createdAt),
            },
        ],
        'app_settings': [
          for (final r in settings)
            {'key': r.key, 'value': r.value, 'updatedAt': _t(r.updatedAt)},
        ],
      },
    };
    return jsonEncode(data);
  }

  // ------------------------------------------------------------------ IMPOR

  /// Memeriksa isi file tanpa mengubah database. Melempar [BackupException]
  /// jika file tidak valid.
  BackupSummary inspect(String json) => _parse(json).summary;

  /// Mengganti SEMUA data dengan isi backup, dalam satu transaksi.
  /// Jika gagal di tengah jalan, data lama tetap utuh.
  Future<BackupSummary> restore(String json) async {
    final p = _parse(json);
    await _db.transaction(() async {
      // Urutan hapus: dari tabel yang bergantung ke tabel induk.
      await _db.delete(_db.walletTransactions).go();
      await _db.delete(_db.balanceSnapshots).go();
      await _db.delete(_db.orders).go();
      await _db.delete(_db.expenses).go();
      await _db.delete(_db.workingSessions).go();
      await _db.delete(_db.appSettings).go();

      await _db.batch((b) {
        b.insertAllOnConflictUpdate(_db.platforms, p.platforms);
        b.insertAll(_db.workingSessions, p.sessions);
        b.insertAll(_db.orders, p.orders);
        b.insertAll(_db.expenses, p.expenses);
        b.insertAll(_db.balanceSnapshots, p.snapshots);
        b.insertAll(_db.walletTransactions, p.transactions);
        b.insertAll(_db.appSettings, p.settings);
      });
    });
    return p.summary;
  }

  // ---------------------------------------------------------------- PEMBACA

  String _s(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v is String) return v;
    throw BackupException('File backup rusak: kolom "$k" tidak valid.');
  }

  String? _sn(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v == null) return null;
    if (v is String) return v;
    throw BackupException('File backup rusak: kolom "$k" tidak valid.');
  }

  int _i(Map<String, dynamic> m, String k) {
    final v = m[k];
    if (v is int) return v;
    throw BackupException('File backup rusak: angka "$k" tidak valid.');
  }

  DateTime _d(Map<String, dynamic> m, String k) {
    final teks = _s(m, k);
    final d = DateTime.tryParse(teks);
    if (d == null) {
      throw BackupException('File backup rusak: tanggal "$k" tidak valid.');
    }
    return d.toLocal();
  }

  DateTime? _dn(Map<String, dynamic> m, String k) =>
      m[k] == null ? null : _d(m, k);

  T _enum<T extends Enum>(List<T> values, Map<String, dynamic> m, String k) {
    final nama = _s(m, k);
    for (final v in values) {
      if (v.name == nama) return v;
    }
    throw BackupException('File backup rusak: nilai "$nama" pada "$k" tidak dikenal.');
  }

  _Parsed _parse(String json) {
    final Object? raw;
    try {
      raw = jsonDecode(json);
    } on FormatException {
      throw BackupException('File bukan format JSON yang valid.');
    }
    if (raw is! Map<String, dynamic>) {
      throw BackupException('File ini bukan backup DriverCash.');
    }
    if (raw['app'] != appName) {
      throw BackupException('File ini bukan backup DriverCash.');
    }
    final versi = raw['formatVersion'];
    if (versi is! int) {
      throw BackupException('File backup rusak: versi format tidak ada.');
    }
    if (versi > formatVersion) {
      throw BackupException(
          'Backup dibuat oleh versi DriverCash yang lebih baru. Perbarui aplikasi dulu.');
    }
    final tabel = raw['tables'];
    if (tabel is! Map<String, dynamic>) {
      throw BackupException('File backup rusak: data tabel tidak ada.');
    }

    List<Map<String, dynamic>> baris(String nama) {
      final v = tabel[nama];
      if (v is! List) {
        throw BackupException('File backup rusak: tabel "$nama" tidak ditemukan.');
      }
      return [
        for (final e in v)
          e is Map<String, dynamic>
              ? e
              : throw BackupException('File backup rusak: isi tabel "$nama" tidak valid.'),
      ];
    }

    final platforms = [
      for (final m in baris('platforms'))
        PlatformsCompanion.insert(
          id: _s(m, 'id'),
          name: _s(m, 'name'),
          createdAt: Value(_d(m, 'createdAt')),
        ),
    ];
    final sessions = [
      for (final m in baris('working_sessions'))
        WorkingSessionsCompanion.insert(
          id: _s(m, 'id'),
          startedAt: _d(m, 'startedAt'),
          endedAt: Value(_dn(m, 'endedAt')),
          note: Value(_sn(m, 'note')),
          createdAt: Value(_d(m, 'createdAt')),
        ),
    ];
    final orders = [
      for (final m in baris('orders'))
        OrdersCompanion.insert(
          id: _s(m, 'id'),
          platformId: _s(m, 'platformId'),
          sessionId: Value(_sn(m, 'sessionId')),
          orderedAt: _d(m, 'orderedAt'),
          grossFare: _i(m, 'grossFare'),
          commission: Value(_i(m, 'commission')),
          tax: Value(_i(m, 'tax')),
          bonus: Value(_i(m, 'bonus')),
          tip: Value(_i(m, 'tip')),
          paymentMethod: _enum(PaymentMethod.values, m, 'paymentMethod'),
          notes: Value(_sn(m, 'notes')),
          createdAt: Value(_d(m, 'createdAt')),
        ),
    ];
    final expenses = [
      for (final m in baris('expenses'))
        ExpensesCompanion.insert(
          id: _s(m, 'id'),
          amount: _i(m, 'amount'),
          category: _enum(ExpenseCategory.values, m, 'category'),
          spentAt: _d(m, 'spentAt'),
          platformId: Value(_sn(m, 'platformId')),
          description: Value(_sn(m, 'description')),
          createdAt: Value(_d(m, 'createdAt')),
        ),
    ];
    final snapshots = [
      for (final m in baris('balance_snapshots'))
        BalanceSnapshotsCompanion.insert(
          id: _s(m, 'id'),
          walletType: _enum(WalletType.values, m, 'walletType'),
          platformId: Value(_sn(m, 'platformId')),
          amount: _i(m, 'amount'),
          kind: _enum(SnapshotKind.values, m, 'kind'),
          sessionId: Value(_sn(m, 'sessionId')),
          recordedAt: _d(m, 'recordedAt'),
          note: Value(_sn(m, 'note')),
          createdAt: Value(_d(m, 'createdAt')),
        ),
    ];
    final transactions = [
      for (final m in baris('wallet_transactions'))
        WalletTransactionsCompanion.insert(
          id: _s(m, 'id'),
          walletType: _enum(WalletType.values, m, 'walletType'),
          platformId: Value(_sn(m, 'platformId')),
          type: _enum(WalletTxType.values, m, 'type'),
          amount: _i(m, 'amount'),
          occurredAt: _d(m, 'occurredAt'),
          relatedOrderId: Value(_sn(m, 'relatedOrderId')),
          relatedExpenseId: Value(_sn(m, 'relatedExpenseId')),
          note: Value(_sn(m, 'note')),
          createdAt: Value(_d(m, 'createdAt')),
        ),
    ];
    final settings = [
      for (final m in baris('app_settings'))
        AppSettingsCompanion.insert(
          key: _s(m, 'key'),
          value: _s(m, 'value'),
          updatedAt: Value(_d(m, 'updatedAt')),
        ),
    ];

    final waktuEkspor = raw['exportedAt'] is String
        ? DateTime.tryParse(raw['exportedAt'] as String)?.toLocal()
        : null;

    return _Parsed(
      platforms: platforms,
      sessions: sessions,
      orders: orders,
      expenses: expenses,
      snapshots: snapshots,
      transactions: transactions,
      settings: settings,
      summary: BackupSummary(
        orders: orders.length,
        expenses: expenses.length,
        walletTransactions: transactions.length,
        balanceSnapshots: snapshots.length,
        exportedAt: waktuEkspor,
      ),
    );
  }
}