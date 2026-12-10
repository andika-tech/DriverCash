import 'package:drift/native.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/features/settings/presentation/settings_screen.dart';
import 'package:drivercash/shared/providers/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Pengaturan menampilkan aturan dompet dan bagian backup', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aturan Dompet'), findsOneWidget);
    expect(find.text('Backup dan Restore'), findsOneWidget);
    expect(find.text('Backup & Bagikan'), findsOneWidget);
    expect(find.text('Pulihkan dari File'), findsOneWidget);
  });
}