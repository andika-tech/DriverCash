import 'package:drift/native.dart';
import 'package:drivercash/app/app.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/shared/providers/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Ada 5 tab dan bisa berpindah tab', (tester) async {
    // Database di memori, supaya tes tidak menyentuh penyimpanan HP.
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const DriverCashApp(),
      ),
    );
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    for (final label in [
      'Beranda',
      'Orderan',
      'Laporan',
      'Dompet',
      'Pengaturan',
    ]) {
      expect(
        find.descendant(of: navBar, matching: find.text(label)),
        findsOneWidget,
      );
    }

    // Tab awal adalah Beranda, dan menampilkan kartu laba bersih.
    expect(
      find.descendant(
          of: find.byType(AppBar), matching: find.text('Beranda')),
      findsOneWidget,
    );
    expect(find.text('Laba Bersih Hari Ini'), findsOneWidget);

    // Pindah ke Dompet.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Dompet')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Dompet')),
      findsOneWidget,
    );
  });
}