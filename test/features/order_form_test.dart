import 'package:drift/native.dart';
import 'package:drivercash/data/database/database.dart';
import 'package:drivercash/features/orders/presentation/order_form_screen.dart';
import 'package:drivercash/shared/providers/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Pendapatan bersih dihitung langsung saat mengetik', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: OrderFormScreen()),
      ),
    );

    expect(find.text('Rp 0'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('field_ongkos')), '20000');
    await tester.enterText(find.byKey(const Key('field_komisi')), '4000');
    await tester.enterText(find.byKey(const Key('field_pajak')), '500');
    await tester.enterText(find.byKey(const Key('field_bonus')), '1000');
    await tester.enterText(find.byKey(const Key('field_tip')), '2000');
    await tester.pump();

    // 20.000 - 4.000 - 500 + 1.000 + 2.000
    expect(find.text('Rp 18.500'), findsOneWidget);
  });
}