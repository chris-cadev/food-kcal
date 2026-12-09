import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../data/app_db.dart';

/// Database singleton provider.
final appDbProvider = Provider<AppDb>((ref) {
  final db = AppDb();
  ref.onDispose(db.close);
  return db;
});

/// Stable per-installation id. Sent as `deviceId` so the api can answer
/// idempotently; generated once and persisted.
final clientIdProvider = FutureProvider<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  var id = prefs.getString('client_id');
  if (id == null || id.isEmpty) {
    id = const Uuid().v4();
    await prefs.setString('client_id', id);
  }
  return id;
});

/// Outcome of one sync round, for UI feedback (`log saved_` stays local).
enum SyncOutcome { synced, nothingToDo, failed }

/// Exponential backoff between retries: 1s, 2s, 4s ... capped at 60s.
Duration backoffDelay(int retryCount) {
  final seconds = 1 << retryCount.clamp(0, 6);
  return Duration(seconds: seconds > 60 ? 60 : seconds);
}

/// Log queue state: today's entries plus fake enrichment.
class LogQueue extends AsyncNotifier<List<PendingLog>> {
  @override
  Future<List<PendingLog>> build() {
    return ref.watch(appDbProvider).watchToday();
  }

  Future<void> addText(String text) async {
    final db = ref.read(appDbProvider);
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await db.insertLog(
      PendingLogsCompanion.insert(
        id: const Uuid().v4(),
        createdAt: nowUtc,
        kind: 'text',
        content: Value(text),
        status: 'pending',
        updatedAt: Value(nowUtc),
      ),
    );
    ref.invalidateSelf();
  }

  Future<void> addPhoto(String photoPath) async {
    final db = ref.read(appDbProvider);
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await db.insertLog(
      PendingLogsCompanion.insert(
        id: const Uuid().v4(),
        createdAt: nowUtc,
        kind: 'photo',
        photoPath: Value(photoPath),
        status: 'pending',
        updatedAt: Value(nowUtc),
      ),
    );
    ref.invalidateSelf();
  }

  Future<void> _addKind(String kind, String content, {int? kcal}) async {
    final db = ref.read(appDbProvider);
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await db.insertLog(
      PendingLogsCompanion.insert(
        id: const Uuid().v4(),
        createdAt: nowUtc,
        kind: kind,
        content: Value(content),
        kcal: Value(kcal ?? 0),
        status: 'pending',
        updatedAt: Value(nowUtc),
      ),
    );
    ref.invalidateSelf();
  }

  Future<void> addFood(String name, String unit, int amount,
      {required int kcal,
      required int carbs,
      required int fat,
      required int protein}) async {
    final db = ref.read(appDbProvider);
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await db.insertLog(
      PendingLogsCompanion.insert(
        id: const Uuid().v4(),
        createdAt: nowUtc,
        kind: 'food',
        content: Value('$name x$amount $unit'),
        kcal: Value(kcal),
        carbs: Value(carbs),
        fat: Value(fat),
        protein: Value(protein),
        status: 'pending',
        updatedAt: Value(nowUtc),
      ),
    );
    ref.invalidateSelf();
  }

  Future<void> addWater(int ml) =>
      _addKind('water', 'agua ${ml}ml', kcal: 0);

  Future<void> addWeight(double kg) =>
      _addKind('weight', 'peso $kg kg', kcal: 0);

  /// Workout burns calories: stored as negative kcal so `rest` grows.
  /// Default 200 matches the sheet hint "201 kcal restantes"-style UX.
  Future<void> addWorkout(String label, {int burned = 200}) =>
      _addKind('workout', label, kcal: -burned);

  Future<void> startFasting(String label) =>
      _addKind('fasting', label, kcal: 0);

  Future<void> clearRecents() async {
    // Recents are UI-level; queue keeps real logs. No-op hook for spec.
    ref.invalidateSelf();
  }

  /// Fake enrichment: marks a pending log with sample macros.
  Future<void> enrich(String id) async {
    final db = ref.read(appDbProvider);
    await db.markEnriched(id, kcal: 350, carbs: 30, fat: 12, protein: 25);
    ref.invalidateSelf();
  }

  /// One sync round against the real api service over HTTP.
  ///
  /// Posts the dirty batch, then asks `POST /v1/enrich` per log so the
  /// mobile receives kcal/macros. Any transport or server failure counts
  /// as [SyncOutcome.failed] (same id, `retryCount + 1`).
  Future<SyncOutcome> syncWithApi(String baseUrl) {
    return syncPending((dirty) => _sendBatch(baseUrl, dirty));
  }

  Future<Map<String, ServerEcho>> _sendBatch(
      String baseUrl, List<PendingLog> dirty) async {
    final deviceId = await ref.read(clientIdProvider.future);
    final base = baseUrl.replaceAll(RegExp(r'/$'), '');
    final client = HttpClient()..connectionTimeout =
        const Duration(seconds: 10);
    try {
      final batchBody = jsonEncode({
        'deviceId': deviceId,
        'logs': [
          for (final l in dirty)
            {
              'clientId': l.id,
              'name': l.content ?? l.photoPath ?? l.kind,
              'kind': l.kind,
              'kcal': l.kcal,
              'carbs': l.carbs,
              'fat': l.fat,
              'protein': l.protein,
              'createdAt': l.createdAt,
            },
        ],
      });
      final batchJson = await _postJson(
          client, '$base/v1/logs/batch', batchBody);
      final results = batchJson['results'] as List;
      final echoes = <String, ServerEcho>{};
      for (final r in results) {
        final item = r as Map<String, dynamic>;
        final clientId = item['clientId'] as String;
        final enrichJson = await _postJson(
          client,
          '$base/v1/enrich',
          jsonEncode({'deviceId': deviceId, 'clientId': clientId}),
        );
        echoes[clientId] = ServerEcho(
          serverId: enrichJson['serverId'] as String? ??
              item['serverId'] as String,
          kcal: (enrichJson['kcal'] as num).toInt(),
          carbs: (enrichJson['carbs'] as num).toInt(),
          fat: (enrichJson['fat'] as num).toInt(),
          protein: (enrichJson['protein'] as num).toInt(),
        );
      }
      return echoes;
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<String, dynamic>> _postJson(
      HttpClient client, String url, String body) async {
    final req = await client.postUrl(Uri.parse(url));
    req.headers.contentType = ContentType.json;
    req.write(body);
    final resp =
        await req.close().timeout(const Duration(seconds: 15));
    final text = await resp.transform(utf8.decoder).join();
    if (resp.statusCode != HttpStatus.ok) {
      throw StateError('POST $url -> ${resp.statusCode}: $text');
    }
    return jsonDecode(text) as Map<String, dynamic>;
  }

  /// One injectable sync round. `sender` performs the batch and returns one
  /// echo per log id; kept injectable so tests and offline mode run without
  /// network. Any throw counts as a failed attempt.
  Future<SyncOutcome> syncPending(
    Future<Map<String, ServerEcho>> Function(List<PendingLog> dirty) sender,
  ) async {
    final db = ref.read(appDbProvider);
    final dirty = await db.dirtyLogs();
    if (dirty.isEmpty) return SyncOutcome.nothingToDo;
    await db.markQueued(dirty.map((l) => l.id));
    try {
      final echoes = await sender(dirty);
      for (final log in dirty) {
        final echo = echoes[log.id];
        if (echo == null) continue;
        await db.applyServerEcho(log.id, echo.serverId, echo);
      }
      ref.invalidateSelf();
      return SyncOutcome.synced;
    } catch (_) {
      for (final log in dirty) {
        await db.bumpRetry(log.id, log.retryCount);
      }
      ref.invalidateSelf();
      return SyncOutcome.failed;
    }
  }
}

final logQueueProvider =
    AsyncNotifierProvider<LogQueue, List<PendingLog>>(LogQueue.new);

/// Goal target in kcal (persisted via goals screen, default 1738).
class GoalKcal extends Notifier<int> {
  @override
  int build() => 1738;
  set value(int v) => state = v;
}

final goalKcalProvider = NotifierProvider<GoalKcal, int>(GoalKcal.new);

List<PendingLog> _logsOf(AsyncValue<List<PendingLog>> a) =>
    a.asData?.value ?? const [];

/// Derived totals from today's queue.
final consumedKcalProvider = Provider<int>((ref) {
  final logs = _logsOf(ref.watch(logQueueProvider));
  var total = 0;
  for (final l in logs) {
    total += l.kcal ?? 0;
  }
  return total;
});

final calRestProvider = Provider<int>((ref) {
  return ref.watch(goalKcalProvider) - ref.watch(consumedKcalProvider);
});

/// Derived macro totals from today's queue (all `kind`s with macros).
final consumedCarbsProvider = Provider<int>((ref) {
  var total = 0;
  for (final l in _logsOf(ref.watch(logQueueProvider))) {
    total += l.carbs ?? 0;
  }
  return total;
});

final consumedFatProvider = Provider<int>((ref) {
  var total = 0;
  for (final l in _logsOf(ref.watch(logQueueProvider))) {
    total += l.fat ?? 0;
  }
  return total;
});

final consumedProteinProvider = Provider<int>((ref) {
  var total = 0;
  for (final l in _logsOf(ref.watch(logQueueProvider))) {
    total += l.protein ?? 0;
  }
  return total;
});

final waterMlProvider = Provider<int>((ref) {
  final logs = _logsOf(ref.watch(logQueueProvider));
  var ml = 0;
  final re = RegExp(r'(\d+)\s*ml');
  for (final l in logs) {
    if (l.kind != 'water') continue;
    final m = re.firstMatch(l.content ?? '');
    if (m != null) ml += int.tryParse(m.group(1)!) ?? 0;
  }
  return ml;
});

/// Water goal in percent (persisted via goals screen, default 67).
/// Meta (%) lives here, ingesta (ml) in [waterMlProvider]: never mixed.
class WaterGoalPct extends Notifier<double> {
  @override
  double build() => 67;
  set value(double v) => state = v;
}

final waterGoalPctProvider =
    NotifierProvider<WaterGoalPct, double>(WaterGoalPct.new);

/// Water goal in ml: percent of the 2000ml base.
final waterGoalMlProvider = Provider<int>((ref) {
  return (ref.watch(waterGoalPctProvider) / 100 * 2000).round();
});

/// Latest weighed value in kg, parsed from the newest `kind=weight` log.
/// Null when nothing was ever weighed: the HUD shows `—`, never a fixed.
final latestWeightProvider = Provider<double?>((ref) {
  final re = RegExp(r'([\d]+(?:[.,]\d+)?)\s*kg');
  for (final l in _logsOf(ref.watch(logQueueProvider)).reversed) {
    if (l.kind != 'weight') continue;
    final m = re.firstMatch(l.content ?? '');
    if (m != null) {
      return double.tryParse(m.group(1)!.replaceAll(',', '.'));
    }
  }
  return null;
});

/// Whether a fasting window was opened (any `kind=fasting` log).
final fastingActiveProvider = Provider<bool>((ref) {
  return _logsOf(ref.watch(logQueueProvider))
      .any((l) => l.kind == 'fasting');
});

/// HP 0..6: comidas (max 3) + agua>=1500 + en rango + ayuno/log peso.
final hpProvider = Provider<int>((ref) {
  final logs = _logsOf(ref.watch(logQueueProvider));
  final meals = logs.where((l) => (l.kcal ?? 0) > 0).length.clamp(0, 3);
  var hp = meals;
  if (ref.watch(waterMlProvider) >= 1500) hp += 1;
  final rest = ref.watch(calRestProvider);
  if (rest >= 0 && rest <= ref.watch(goalKcalProvider)) hp += 1;
  if (logs.any((l) => l.kind == 'fasting' || l.kind == 'weight')) hp += 1;
  return hp.clamp(0, 6);
});

/// Calories burned today: -kcal of `kind=workout` logs (stored negative).
final burnedKcalProvider = Provider<int>((ref) {
  var total = 0;
  for (final l in _logsOf(ref.watch(logQueueProvider))) {
    if (l.kind == 'workout') total += -((l.kcal ?? 0));
  }
  return total < 0 ? 0 : total;
});

/// Minutes trained today, parsed from `content` like "Fútbol 30min".
final burnedMinProvider = Provider<int>((ref) {
  final re = RegExp(r'(\d+)\s*m(?:in)?\b');
  var min = 0;
  for (final l in _logsOf(ref.watch(logQueueProvider))) {
    if (l.kind != 'workout') continue;
    final m = re.firstMatch(l.content ?? '');
    if (m != null) min += int.tryParse(m.group(1)!) ?? 0;
  }
  return min;
});

/// Burn meta in kcal (read-only, spec goals-settings).
const burnMetaKcal = 209;

/// Surplus over meta: max(0, burned - 209). Pure for unit testing.
int calcSurplus(int burned, [int meta = burnMetaKcal]) =>
    burned - meta <= 0 ? 0 : burned - meta;

final burnSurplusProvider = Provider<int>((ref) {
  return calcSurplus(ref.watch(burnedKcalProvider));
});

/// Safe HH:mm formatting, tolerates UTC `Z` suffix.
String formatTime(String iso) {
  try {
    final dt = DateTime.parse(iso).toLocal();
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  } catch (_) {
    return iso.length >= 16 ? iso.substring(11, 16) : iso;
  }
}
