import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/report_range.dart';
import '../../../data/models/report_data.dart';
import '../../../data/repositories/report_repository.dart';
import '../../../shared/providers/database_provider.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(ref.watch(databaseProvider)),
);

/// Data laporan untuk satu rentang tanggal.
/// Panggil ref.invalidate(reportProvider) untuk memuat ulang semuanya.
final reportProvider = FutureProvider.family<ReportData, DateRange>(
  (ref, range) => ref.watch(reportRepositoryProvider).build(range),
);