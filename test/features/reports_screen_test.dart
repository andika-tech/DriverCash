import 'package:drift/native.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/features/reports/presentation/reports_screen.dart';
import 'package:drivercash/shared/providers/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Laporan menampilkan pilihan periode dan laba bersih', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: ReportsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    for (final label in ['Harian', 'Mingguan', 'Bulanan', 'Kustom']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Laba Bersih'), findsOneWidget);

    await tester.tap(find.text('Mingguan'));
    await tester.pumpAndSettle();
    expect(find.text('Laba Bersih'), findsOneWidget);
    expect(find.text('Perbandingan Platform'), findsOneWidget);
  });
}