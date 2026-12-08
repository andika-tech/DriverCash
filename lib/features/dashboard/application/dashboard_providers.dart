import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/models/daily_summary.dart';
import '../../../data/repositories/summary_repository.dart';
import '../../../shared/providers/database_provider.dart';

final summaryRepositoryProvider = Provider<SummaryRepository>(
  (ref) => SummaryRepository(ref.watch(databaseProvider)),
);

/// Ringkasan hari ini. Panggil ref.invalidate(todaySummaryProvider)
/// untuk memuat ulang (dipakai oleh tarik-untuk-muat-ulang).
final todaySummaryProvider = FutureProvider<DailySummary>((ref) {
  final sekarang = DateTime.now();
  return ref
      .watch(summaryRepositoryProvider)
      .summaryFor(awalHari(sekarang), awalHariBerikutnya(sekarang));
});