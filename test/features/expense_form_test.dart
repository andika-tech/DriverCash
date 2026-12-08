import 'package:drift/native.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/features/expenses/presentation/expense_form_screen.dart';
import 'package:drivercash/shared/providers/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Jumlah pengeluaran tampil negatif saat mengetik', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: ExpenseFormScreen()),
      ),
    );

    expect(find.text('Rp 0'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('field_jumlah')), '25000');
    await tester.pump();

    expect(find.text('-Rp 25.000'), findsOneWidget);
  });
}