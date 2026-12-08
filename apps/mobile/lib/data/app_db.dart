import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_db.g.dart';

/// Local queue database. v2 adds sync columns; v1 rows are preserved and
/// their `createdAt` is normalized to UTC `updatedAt` on first open.
@DriftDatabase(tables: [PendingLogs])
class AppDb extends _$AppDb {
  AppDb() : super(driftDatabase(name: 'food_kcal'));

  AppDb.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(pendingLogs, pendingLogs.updatedAt);
            await m.addColumn(pendingLogs, pendingLogs.dirty);
            await m.addColumn(pendingLogs, pendingLogs.retryCount);
            await m.addColumn(pendingLogs, pendingLogs.serverId);
            // Backfill: keep every v1 log, normalize its timestamp to UTC.
            final rows = await select(pendingLogs).get();
            for (final row in rows) {
              await (update(pendingLogs)
                    ..where((t) => t.id.equals(row.id)))
                  .write(
                PendingLogsCompanion(
                  updatedAt: Value(toUtcIso(row.createdAt)),
                  dirty: const Value(true),
                  retryCount: const Value(0),
                ),
              );
            }
          }
        },
      );

  Future<List<PendingLog>> watchToday() {
    return (select(pendingLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<int> insertLog(PendingLogsCompanion entry) =>
      into(pendingLogs).insert(entry);

  Future<bool> markEnriched(
    String id, {
    required int kcal,
    required int carbs,
    required int fat,
    required int protein,
  }) {
    return (update(pendingLogs)..where((t) => t.id.equals(id))).write(
      PendingLogsCompanion(
        status: const Value('enriched'),
        kcal: Value(kcal),
        carbs: Value(carbs),
        fat: Value(fat),
        protein: Value(protein),
      ),
    ).then((count) => count > 0);
  }

  /// Logs still waiting for a successful sync round.
  Future<List<PendingLog>> dirtyLogs() {
    return (select(pendingLogs)..where((t) => t.dirty.equals(true))).get();
  }

  /// Marks rows as in-flight before hitting the network.
  Future<void> markQueued(Iterable<String> ids) {
    return (update(pendingLogs)
          ..where((t) => t.id.isIn(ids.toList())))
        .write(const PendingLogsCompanion(status: Value('queued_for_sync')));
  }

  /// Applies the server answer: no duplicates, rows confirmed by id.
  Future<void> applyServerEcho(
      String id, String serverId, ServerEcho echo) {
    return (update(pendingLogs)..where((t) => t.id.equals(id))).write(
      PendingLogsCompanion(
        status: const Value('enriched_by_server'),
        dirty: const Value(false),
        retryCount: const Value(0),
        serverId: Value(serverId),
        kcal: Value(echo.kcal),
        carbs: Value(echo.carbs),
        fat: Value(echo.fat),
        protein: Value(echo.protein),
      ),
    );
  }

  /// Failed attempt: same id, higher retry count, still dirty.
  Future<void> bumpRetry(String id, int retryCount) {
    return (update(pendingLogs)..where((t) => t.id.equals(id))).write(
      PendingLogsCompanion(
        retryCount: Value(retryCount + 1),
        dirty: const Value(true),
      ),
    );
  }
}

/// Server answer for one synced log. `serverId` is assigned by the api
/// (idempotent on re-send); the LLM hook fills macros in v0.x the stub
/// does. Real enrichment replaces the hook, never the shape.
class ServerEcho {
  const ServerEcho({
    required this.serverId,
    required this.kcal,
    required this.carbs,
    required this.fat,
    required this.protein,
  });

  final String serverId;
  final int kcal;
  final int carbs;
  final int fat;
  final int protein;
}

/// Normalizes any stored timestamp to UTC ISO-8601. Naive values (v1 wrote
/// local time without zone) are parsed as local and converted; unparseable
/// values fall back to the current UTC instant so sync never breaks.
String toUtcIso(String raw) {
  try {
    return DateTime.parse(raw).toUtc().toIso8601String();
  } catch (_) {
    return DateTime.now().toUtc().toIso8601String();
  }
}
