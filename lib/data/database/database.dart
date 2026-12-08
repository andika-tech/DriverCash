import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/enums.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  Platforms,
  WorkingSessions,
  Orders,
  Expenses,
  BalanceSnapshots,
  WalletTransactions,
  AppSettings,
])
class AppDatabase extends _$AppDatabase {
  /// Tanpa argumen = database asli di HP. Untuk tes, berikan database di memori.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'drivercash'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _isiPlatformAwal();
        },
        beforeOpen: (details) async {
          // Aktifkan pengecekan hubungan antar tabel.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _isiPlatformAwal() async {
    await batch((b) {
      b.insertAll(platforms, [
        PlatformsCompanion.insert(id: PlatformIds.maxim, name: 'Maxim'),
        PlatformsCompanion.insert(id: PlatformIds.grab, name: 'Grab'),
      ]);
    });
  }
}