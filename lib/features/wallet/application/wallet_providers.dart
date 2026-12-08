import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/wallet_repository.dart';
import '../../../shared/providers/database_provider.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => WalletRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

/// Saldo semua dompet.
final balancesProvider = FutureProvider<Map<WalletType, int>>(
  (ref) => ref.watch(walletRepositoryProvider).balances(),
);

/// Riwayat mutasi terbaru.
final walletHistoryProvider = FutureProvider<List<WalletTransaction>>(
  (ref) => ref.watch(walletRepositoryProvider).recent(),
);

/// Pengaturan per platform: komisi orderan tunai dipotong dari saldo platform?
final cashCommissionFromPlatformProvider =
    FutureProvider.family<bool, String>((ref, platformId) {
  return ref.watch(settingsRepositoryProvider).getBool(
        SettingsRepository.cashCommissionKey(platformId),
        defaultValue: true,
      );
});

/// Dipanggil setelah data yang memengaruhi saldo berubah.
void invalidateWalletData(Ref ref) {
  ref.invalidate(balancesProvider);
  ref.invalidate(walletHistoryProvider);
}

class WalletController {
  WalletController(this._ref);

  final Ref _ref;

  WalletRepository get _repo => _ref.read(walletRepositoryProvider);

  Future<int> setBalance({
    required WalletType walletType,
    String? platformId,
    required int actual,
    required SnapshotKind kind,
  }) async {
    final selisih = await _repo.setBalance(
      walletType: walletType,
      platformId: platformId,
      actual: actual,
      kind: kind,
    );
    invalidateWalletData(_ref);
    return selisih;
  }

  Future<void> addManual({
    required WalletType walletType,
    String? platformId,
    required WalletTxType type,
    required int jumlah,
  }) async {
    await _repo.addManual(
      walletType: walletType,
      platformId: platformId,
      type: type,
      jumlah: jumlah,
    );
    invalidateWalletData(_ref);
  }

  Future<void> setCashCommissionFromPlatform(
      String platformId, bool nilai) async {
    await _ref.read(settingsRepositoryProvider).setBool(
          SettingsRepository.cashCommissionKey(platformId),
          nilai,
        );
    _ref.invalidate(cashCommissionFromPlatformProvider(platformId));
  }
}

final walletControllerProvider =
    Provider<WalletController>((ref) => WalletController(ref));