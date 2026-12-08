import 'package:drift/drift.dart';

import '../database/database.dart';

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// Kunci pengaturan: apakah komisi orderan tunai dipotong dari saldo platform.
  static String cashCommissionKey(String platformId) =>
      'cash_commission_from_platform_$platformId';

  Future<bool> getBool(String key, {required bool defaultValue}) async {
    final row = await (_db.select(_db.appSettings)
          ..where((s) => s.key.equals(key)))
        .getSingleOrNull();
    if (row == null) return defaultValue;
    return row.value == 'true';
  }

  Future<void> setBool(String key, bool value) async {
    await _db.into(_db.appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: key,
            value: value.toString(),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }
}