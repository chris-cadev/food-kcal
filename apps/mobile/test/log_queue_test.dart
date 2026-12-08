import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_kcal_mobile/data/app_db.dart';
import 'package:food_kcal_mobile/features/goals/goals_screen.dart';
import 'package:food_kcal_mobile/features/home/home_screen.dart';
import 'package:food_kcal_mobile/features/log/ingredient_modal.dart';
import 'package:food_kcal_mobile/features/log/log_queue.dart';

/// Verification for close-button-gaps without a device.
void main() {
  testWidgets('derived: 640kcal log lowers rest and recomputes HP',
      (tester) async {
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDbProvider.overrideWithValue(db)],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sin registros hoy'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    // Simulate a 640kcal food log via direct insert (modal path uses addText).
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await db.insertLog(
      PendingLogsCompanion.insert(
        id: 't1',
        createdAt: nowUtc,
        kind: 'food',
        content: const Value('huevo'),
        kcal: const Value(640),
        status: 'pending',
        updatedAt: Value(nowUtc),
      ),
    );
    container.read(logQueueProvider.notifier).clearRecents();
    await tester.pumpAndSettle();

    expect(container.read(consumedKcalProvider), 640);
    expect(container.read(calRestProvider), 1738 - 640);
    expect(container.read(hpProvider), greaterThan(0));
  });

  testWidgets('water kind: 250ml sums in HUD provider', (tester) async {
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDbProvider.overrideWithValue(db)],
        child: Consumer(builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return const MaterialApp(home: HomeScreen());
        }),
      ),
    );
    await tester.pumpAndSettle();
    await container.read(logQueueProvider.notifier).addWater(250);
    await tester.pumpAndSettle();
    expect(container.read(waterMlProvider), 250);
    expect(find.textContaining('250ml'), findsWidgets);
  });

  testWidgets('ingredient modal is Spanish and scales kcal', (tester) async {
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDbProvider.overrideWithValue(db)],
        child: const MaterialApp(home: Scaffold(body: IngredientModal(name: 'Huevo'))),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Piezas'), findsOneWidget);
    expect(find.text('Gramos'), findsOneWidget);
    expect(find.text('Agregar'), findsOneWidget);
    expect(find.textContaining('350 kcal'), findsOneWidget);
    await tester.tap(find.text('[+]'));
    await tester.pump();
    expect(find.textContaining('700 kcal'), findsOneWidget);
  });

  testWidgets('goals: 0 shows out-of-range', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: GoalsScreen())),
    );
    await tester.pumpAndSettle();
    final field = find.byType(TextField).first;
    await tester.enterText(field, '0');
    await tester.pump();
    await tester.tap(find.text('[Guardar]'));
    await tester.pump();
    expect(find.text('VALOR_FUERA_DE_RANGO_'), findsOneWidget);
  });
}
