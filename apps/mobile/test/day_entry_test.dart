import 'package:flutter_test/flutter_test.dart';

import 'package:food_kcal_mobile/data/app_db.dart';
import 'package:food_kcal_mobile/features/log/day_entry.dart';

/// Verifies task 1.3: the Dart DayEntry matches the TS contract shape.
void main() {
  test('DayEntry JSON matches the shared TS field names', () {
    const entry = DayEntry(
      id: 'abc',
      serverId: 'srv-1',
      name: 'huevo',
      status: DayEntryStatus.enriched,
      kcal: 640,
      carbs: 2,
      fat: 42,
      protein: 52,
      updatedAt: '2024-05-01T10:00:00.000Z',
    );
    final json = entry.toJson();
    expect(
      json.keys,
      containsAll(
          ['id', 'serverId', 'name', 'status', 'kcal', 'macros', 'updatedAt']),
    );
    expect(json['macros'], {'c': 2, 'f': 42, 'p': 52});

    final roundTrip =
        DayEntry.fromJson(Map<String, dynamic>.from(json));
    expect(roundTrip.id, 'abc');
    expect(roundTrip.status, DayEntryStatus.enriched);
    expect(roundTrip.kcal, 640);
  });

  test('fromPendingLog maps statuses and falls back to kind', () {
    final pending = PendingLog(
      id: 'p1',
      createdAt: '2024-05-01T10:00:00.000Z',
      kind: 'text',
      photoPath: null,
      content: null,
      status: 'queued_for_sync',
      kcal: null,
      carbs: null,
      fat: null,
      protein: null,
      updatedAt: '2024-05-01T10:00:00.000Z',
      dirty: true,
      retryCount: 0,
      serverId: null,
    );
    final entry = DayEntry.fromPendingLog(pending);
    expect(entry.status, DayEntryStatus.pending);
    expect(entry.name, 'text');
  });
}
