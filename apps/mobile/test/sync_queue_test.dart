import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:food_kcal_mobile/data/app_db.dart';
import 'package:food_kcal_mobile/features/log/log_queue.dart';

/// Verifies task 1.2: stable clientId, sync states, backoff retries.
void main() {
  test('clientId is stable per installation', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final first = await container.read(clientIdProvider.future);
    final second = await container.read(clientIdProvider.future);
    expect(first, isNotEmpty);
    expect(first, second);
  });

  test('backoff grows exponentially and caps at 60s', () {
    expect(backoffDelay(0), const Duration(seconds: 1));
    expect(backoffDelay(1), const Duration(seconds: 2));
    expect(backoffDelay(3), const Duration(seconds: 8));
    expect(backoffDelay(99), const Duration(seconds: 60));
  });

  test('failed sync keeps the same id and bumps retryCount', () async {
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    await container.read(logQueueProvider.notifier).addText('huevo');
    Future<Map<String, ServerEcho>> fail(List<PendingLog> _) =>
        Future.error(StateError('offline'));
    final outcome =
        await container.read(logQueueProvider.notifier).syncPending(fail);
    expect(outcome, SyncOutcome.failed);

    final rows = await db.watchToday();
    expect(rows, hasLength(1));
    expect(rows.first.retryCount, 1);
    expect(rows.first.dirty, isTrue);
    expect(rows.first.status, 'queued_for_sync');
    expect(rows.first.serverId, isNull);
  });

  test('successful sync marks enriched_by_server without duplicates',
      () async {
    final db = AppDb.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDbProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    await container.read(logQueueProvider.notifier).addText('huevo');
    Future<Map<String, ServerEcho>> ok(List<PendingLog> dirty) async => {
          for (final l in dirty)
            l.id: const ServerEcho(
                serverId: 'srv-1',
                kcal: 640,
                carbs: 2,
                fat: 42,
                protein: 52),
        };
    final outcome =
        await container.read(logQueueProvider.notifier).syncPending(ok);
    expect(outcome, SyncOutcome.synced);

    final rows = await db.watchToday();
    expect(rows, hasLength(1));
    expect(rows.first.status, 'enriched_by_server');
    expect(rows.first.serverId, 'srv-1');
    expect(rows.first.dirty, isFalse);
    expect(rows.first.retryCount, 0);
    expect(rows.first.kcal, 640);

    // Nothing left dirty: second round is a no-op, still one row.
    final again =
        await container.read(logQueueProvider.notifier).syncPending(ok);
    expect(again, SyncOutcome.nothingToDo);
    expect(await db.watchToday(), hasLength(1));
  });
}
