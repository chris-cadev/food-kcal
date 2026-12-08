import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:food_kcal_mobile/data/app_db.dart';
import 'package:food_kcal_mobile/features/log/log_queue.dart';

/// Verifies task 2.2 end to end (in-process): the mobile posts its batch to
/// the api shape, asks enrich per log and stores the returned kcal/macros
/// with the server id, without duplicating the row.
void main() {
  test('syncWithApi stores server kcal/macros without duplicates',
      () async {
    SharedPreferences.setMockInitialValues({});
    final server = await HttpServer.bind('127.0.0.1', 0);
    addTearDown(() => server.close(force: true));
    final seenBatches = <Map<String, dynamic>>[];

    server.listen((req) async {
      final body = await utf8.decoder.bind(req).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      req.response.headers.contentType = ContentType.json;
      if (req.uri.path == '/v1/logs/batch') {
        seenBatches.add(json);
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
      } else if (req.uri.path == '/v1/enrich') {
        req.response.write(jsonEncode({
          'clientId': json['clientId'],
          'serverId': 'srv-${json['clientId']}',
          'kcal': 640,
          'carbs': 2,
          'fat': 42,
          'protein': 52,
        }));
      } else {
        req.response.statusCode = HttpStatus.notFound;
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
    final outcome = await container
        .read(logQueueProvider.notifier)
        .syncWithApi('http://127.0.0.1:${server.port}');
    expect(outcome, SyncOutcome.synced);
    expect(seenBatches, hasLength(1));
    expect(seenBatches.first['deviceId'], isNotEmpty);

    final rows = await db.watchToday();
    expect(rows, hasLength(1));
    expect(rows.first.status, 'enriched_by_server');
    expect(rows.first.serverId, startsWith('srv-'));
    expect(rows.first.kcal, 640);
    expect(rows.first.dirty, isFalse);
  });

  test('syncWithApi failure keeps the row and bumps retry', () async {
    final server = await HttpServer.bind('127.0.0.1', 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      req.response.statusCode = HttpStatus.internalServerError;
      await req.response.close();
    });

    SharedPreferences.setMockInitialValues({});
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    await container.read(logQueueProvider.notifier).addText('huevo');
    final outcome = await container
        .read(logQueueProvider.notifier)
        .syncWithApi('http://127.0.0.1:${server.port}');
    expect(outcome, SyncOutcome.failed);
    final rows = await db.watchToday();
    expect(rows, hasLength(1));
    expect(rows.first.retryCount, 1);
    expect(rows.first.dirty, isTrue);
  });
}
