import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:food_kcal_mobile/core/config/api_config.dart';
import 'package:food_kcal_mobile/data/app_db.dart';
import 'package:food_kcal_mobile/features/home/home_screen.dart';
import 'package:food_kcal_mobile/features/log/log_queue.dart';

/// Verifies task 1.1: opening the app never breaks, with or without api.
///
/// - Without `--dart-define=API_BASE_URL` (default `flutter test`): the
///   home opens in local-only mode and attempts no network.
/// - With `--dart-define=API_BASE_URL=<anything>` (widget tests mock
///   HttpClient, so no stub server here): the home still opens normally
///   and the failed launch sync stays silent by spec.
/// - Real transport (batch + enrich + kcal applied) is proven in
///   `sync_api_test.dart` with an in-process HttpServer (VM test).
void main() {
  testWidgets('open without api stays local and renders', (tester) async {
    if (ApiConfig.hasApi) markTestSkipped('run without dart-define');
    SharedPreferences.setMockInitialValues({});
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
    expect(await db.watchToday(), isEmpty);
  });

  testWidgets('open with api does not break the launch', (tester) async {
    if (!ApiConfig.hasApi) {
      markTestSkipped('run with --dart-define=API_BASE_URL=<url>');
    }
    SharedPreferences.setMockInitialValues({});
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await container.read(logQueueProvider.notifier).addText('huevo');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    // Launch sync failed silently (mock HttpClient): same id, still dirty.
    final rows = await db.watchToday();
    expect(rows, hasLength(1));
    expect(rows.first.status, isNot('enriched_by_server'));
    expect(find.textContaining('huevo'), findsWidgets);
  });
}
