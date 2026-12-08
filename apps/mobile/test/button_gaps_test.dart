import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:food_kcal_mobile/data/app_db.dart';
import 'package:food_kcal_mobile/features/challenges/challenges_screen.dart';
import 'package:food_kcal_mobile/features/home/home_screen.dart';
import 'package:food_kcal_mobile/features/log/log_queue.dart';
import 'package:food_kcal_mobile/features/stats/stats_screen.dart';

/// Verifies close-button-gaps 3.1/3.2/4.1/4.2/4.3 without a device.
void main() {
  test('4.1 addFood Huevo x1 lowers rest by 350', () async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    await container
        .read(logQueueProvider.notifier)
        .addFood('Huevo', 'piezas', 1, kcal: 350, carbs: 30, fat: 12, protein: 25);
    await container.read(logQueueProvider.future);
    expect(container.read(consumedKcalProvider), 350);
    expect(container.read(calRestProvider), 1738 - 350);
  });

  test('4.2 workout raises rest, water sums, weight and fasting derive',
      () async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    final before = container.read(calRestProvider);
    await container
        .read(logQueueProvider.notifier)
        .addWorkout('workout 30min');
    await container.read(logQueueProvider.future);
    expect(container.read(calRestProvider), before + 200);

    await container.read(logQueueProvider.notifier).addWater(250);
    await container.read(logQueueProvider.future);
    expect(container.read(waterMlProvider), 250);
    expect(container.read(waterGoalMlProvider), 1340); // 67% de 2000

    expect(container.read(latestWeightProvider), isNull);
    await container.read(logQueueProvider.notifier).addWeight(79.5);
    await container.read(logQueueProvider.future);
    expect(container.read(latestWeightProvider), 79.5);

    expect(container.read(fastingActiveProvider), isFalse);
    await container.read(logQueueProvider.notifier).startFasting('ayuno');
    await container.read(logQueueProvider.future);
    expect(container.read(fastingActiveProvider), isTrue);
  });

  testWidgets('3.1 derived challenges show COMPLETE_ and PTS breakdown',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(logQueueProvider.notifier);
    await notifier.addFood('a', 'piezas', 1,
        kcal: 100, carbs: 1, fat: 1, protein: 1);
    await notifier.addFood('b', 'piezas', 1,
        kcal: 100, carbs: 1, fat: 1, protein: 1);
    await notifier.addFood('c', 'piezas', 1,
        kcal: 100, carbs: 1, fat: 1, protein: 1);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ChallengesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('COMPLETE_'), findsWidgets);

    await tester.tap(find.textContaining('PTS:'));
    await tester.pumpAndSettle();
    expect(find.text('> DESGLOSE_PTS_'), findsOneWidget);
    expect(find.textContaining('sin paywall'), findsOneWidget);
  });

  testWidgets('3.1 challenge row opens its detail', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ChallengesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mantente constante'));
    await tester.pumpAndSettle();
    expect(find.textContaining('+25 pts'), findsWidgets);
  });

  testWidgets('3.2 previous week is empty and OVER_ reacts to macros',
      (tester) async {
    // Widget-test fonts measure much wider than the device monospace, so
    // the stats grid needs a wider logical surface here. Device truth for
    // arrow taps stays with the ADB checks of 3.4/4.3.
    tester.view.physicalSize = const Size(3600, 1800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await container.read(logQueueProvider.notifier).addFood(
        'Huevo', 'piezas', 1,
        kcal: 500, carbs: 90, fat: 5, protein: 5);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: StatsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('TOTAL\n1'), findsOneWidget);
    expect(find.textContaining('OVER_'), findsOneWidget);

    await tester.tap(find.text('[<]'));
    await tester.pumpAndSettle();
    expect(find.text('TOTAL\n0'), findsOneWidget);
    expect(find.textContaining('OVER_'), findsNothing);
  });

  testWidgets('4.3 history share shows the list', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await container.read(logQueueProvider.notifier).addText('huevo 640kcal');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Compartir'));
    await tester.pumpAndSettle();
    expect(find.textContaining('huevo 640kcal'), findsWidgets);
  });
}
