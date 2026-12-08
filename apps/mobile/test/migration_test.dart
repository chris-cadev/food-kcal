import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:food_kcal_mobile/data/app_db.dart';

/// Verifies the Drift v1 -> v2 migration: old phones keep every log and
/// their timestamps are normalized to UTC `updatedAt`.
void main() {
  test('v1 database migrates to v2 without losing logs', () async {
    final dir =
        await Directory.systemTemp.createTemp('drift_v1_migration');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/food_kcal.sqlite';

    // Build an exact v1 database with raw SQL, as old app versions left it.
    final raw = sqlite.sqlite3.open(path);
    raw.execute('''
      CREATE TABLE pending_logs (
        id TEXT NOT NULL PRIMARY KEY,
        created_at TEXT NOT NULL,
        kind TEXT NOT NULL,
        photo_path TEXT,
        text TEXT,
        status TEXT NOT NULL,
        kcal INTEGER,
        carbs INTEGER,
        fat INTEGER,
        protein INTEGER
      );
    ''');
    // A v1 row written in local time without zone, as old versions did.
    const legacyLocal = '2024-05-01T10:00:00.000';
    raw.execute(
      "INSERT INTO pending_logs (id, created_at, kind, text, status, kcal) "
      "VALUES ('legacy-1', '$legacyLocal', 'food', 'huevo', 'pending', 640);",
    );
    raw.execute('PRAGMA user_version = 1;');
    raw.dispose();

    final db = AppDb.forTesting(NativeDatabase(File(path)));
    addTearDown(db.close);

    final logs = await db.watchToday();
    expect(logs, hasLength(1));
    final migrated = logs.first;
    expect(migrated.content, 'huevo');
    expect(migrated.kcal, 640);
    // Timestamp normalized to UTC and stored in the new column.
    expect(migrated.updatedAt,
        DateTime.parse(legacyLocal).toUtc().toIso8601String());
    expect(DateTime.parse(migrated.updatedAt).isUtc, isTrue);
    // Sync defaults for a freshly migrated row.
    expect(migrated.dirty, isTrue);
    expect(migrated.retryCount, 0);
    expect(migrated.serverId, isNull);
  });

  test('toUtcIso keeps UTC instants equivalent', () {
    expect(
        toUtcIso('2024-05-01T10:00:00.000Z'), '2024-05-01T10:00:00.000Z');
  });
}
