import '../../data/app_db.dart';

/// Shared log contract between Dart and TypeScript.
///
/// JSON shape mirrors `apps/web/src/lib/day_entry.ts` field by field:
/// `id/serverId/name/status/kcal/macros{c,f,p}/updatedAt`, `since` always
/// UTC RFC3339. Any shape change MUST land on both sides together.
class DayEntry {
  const DayEntry({
    required this.id,
    this.serverId,
    required this.name,
    required this.status,
    this.kcal,
    this.carbs,
    this.fat,
    this.protein,
    required this.updatedAt,
  });

  final String id;
  final String? serverId;
  final String name;
  final DayEntryStatus status;
  final int? kcal;
  final int? carbs;
  final int? fat;
  final int? protein;
  final String updatedAt;

  factory DayEntry.fromPendingLog(PendingLog log) {
    final enriched =
        log.status == 'enriched_by_server' || log.status == 'enriched';
    return DayEntry(
      id: log.id,
      serverId: log.serverId,
      name: log.content ?? log.photoPath ?? log.kind,
      status: enriched ? DayEntryStatus.enriched : DayEntryStatus.pending,
      kcal: log.kcal,
      carbs: log.carbs,
      fat: log.fat,
      protein: log.protein,
      updatedAt: log.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'serverId': serverId,
        'name': name,
        'status': status.name,
        'kcal': kcal,
        'macros': (carbs == null && fat == null && protein == null)
            ? null
            : {'c': carbs, 'f': fat, 'p': protein},
        'updatedAt': updatedAt,
      };

  factory DayEntry.fromJson(Map<String, dynamic> json) {
    final macros = json['macros'] as Map<String, dynamic>?;
    return DayEntry(
      id: json['id'] as String,
      serverId: json['serverId'] as String?,
      name: json['name'] as String,
      status: (json['status'] as String) == 'enriched'
          ? DayEntryStatus.enriched
          : DayEntryStatus.pending,
      kcal: json['kcal'] as int?,
      carbs: macros?['c'] as int?,
      fat: macros?['f'] as int?,
      protein: macros?['p'] as int?,
      updatedAt: json['updatedAt'] as String,
    );
  }
}

enum DayEntryStatus { pending, enriched }
