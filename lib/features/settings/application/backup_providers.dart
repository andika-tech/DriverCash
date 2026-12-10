import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/backup/backup_service.dart';
import '../../../shared/providers/database_provider.dart';
import '../../dashboard/application/dashboard_providers.dart';
import '../../expenses/application/expense_providers.dart';
import '../../orders/application/order_providers.dart';
import '../../reports/application/report_providers.dart';
import '../../wallet/application/wallet_providers.dart';
import 'backup_files.dart';

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider)),
);

class BackupController {
  BackupController(this._ref);

  final Ref _ref;

  BackupService get _service => _ref.read(backupServiceProvider);

  /// Membuat file backup lalu membuka menu bagikan.
  Future<BackupSummary> backupDanBagikan() async {
    final json = await _service.exportJson();
    final file = await BackupFiles.tulis(json, BackupFiles.namaFile(DateTime.now()));
    await BackupFiles.bagikan(file);
    return _service.inspect(json);
  }

  Future<String?> pilihFile() => BackupFiles.pilihFileTeks();

  BackupSummary inspect(String json) => _service.inspect(json);

  /// Memulihkan data. Urutan: periksa file -> simpan salinan data sekarang
  /// -> ganti data (satu transaksi) -> muat ulang semua layar.
  Future<BackupSummary> pulihkan(String json) async {
    _service.inspect(json); // gagal lebih awal jika file tidak valid
    final cadangan = await _service.exportJson();
    await BackupFiles.tulis(
      cadangan,
      BackupFiles.namaFile(DateTime.now(), prefix: 'drivercash_sebelum_restore'),
    );
    final ringkasan = await _service.restore(json);
    _muatUlang();
    return ringkasan;
  }

  void _muatUlang() {
    _ref.invalidate(todaySummaryProvider);
    _ref.invalidate(balancesProvider);
    _ref.invalidate(walletHistoryProvider);
    _ref.invalidate(reportProvider);
    _ref.invalidate(ordersStreamProvider);
    _ref.invalidate(expensesStreamProvider);
    _ref.invalidate(cashCommissionFromPlatformProvider);
  }
}

final backupControllerProvider =
    Provider<BackupController>((ref) => BackupController(ref));