import 'package:drift/drift.dart';

/// Log queue table. Code stays in English, user strings live in l10n.
///
/// v2 adds sync columns: `updatedAt` (UTC ISO-8601), `dirty` (needs sync),
/// `retryCount` (backoff attempts) and `serverId` (id from the api service).
class PendingLogs extends Table {
  TextColumn get id => text()();
  TextColumn get createdAt => text()();
  TextColumn get kind => text().withLength(min: 1, max: 16)();
  TextColumn get photoPath => text().nullable()();
  TextColumn get content => text().nullable().named('text')();
  TextColumn get status => text()();
  IntColumn get kcal => integer().nullable()();
  IntColumn get carbs => integer().nullable()();
  IntColumn get fat => integer().nullable()();
  IntColumn get protein => integer().nullable()();
  // `withDefault('')` exists only so the v1 -> v2 ALTER TABLE succeeds on
  // non-empty phones; app code MUST always set an explicit UTC value and
  // the migration backfills it immediately.
  TextColumn get updatedAt =>
      text().named('updated_at').withDefault(const Constant(''))();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  IntColumn get retryCount =>
      integer().named('retry_count').withDefault(const Constant(0))();
  TextColumn get serverId => text().named('server_id').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
