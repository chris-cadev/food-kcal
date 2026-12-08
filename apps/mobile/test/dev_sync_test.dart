import 'dart:convert';
import 'dart:io';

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
/// - With `--dart-define=API_BASE_URL=http://127.0.0.1:18080`: the home
///   performs one silent sync round against the stub below on open.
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
    expect((await db.watchToday()), isEmpty);
  });

  testWidgets('open with api syncs silently on launch', (tester) async {
    if (!ApiConfig.hasApi) {
      markTestSkipped('run with --dart-define=API_BASE_URL=http://127.0.0.1:18080');
    }
    SharedPreferences.setMockInitialValues({});
    final server = await HttpServer.bind('127.0.0.1', 18080);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      final body = await utf8.decoder.bind(req).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      req.response.headers.contentType = ContentType.json;
      if (req.uri.path == '/v1/logs/batch') {
        final logs = json['logs'] as List;
        req.response.write(jsonEncode({
          'results': [
            for (final l in logs)
              {
                'clientId': (l as Map)['clientId'],
                'serverId': 'srv-${(l)['clientId']}'
              },
          ],
        }));
      } else {
        req.response.write(jsonEncode({
          'clientId': json['clientId'],
          'serverId': 'srv-${json['clientId']}',
          'kcal': 640,
          'carbs': 2,
          'fat': 42,
          'protein': 52,
        }));
      }
      await req.response.close();
    });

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
    final rows = await db.watchToday();
    expect(rows, hasLength(1));
    expect(rows.first.status, 'enriched_by_server');
  });
}
