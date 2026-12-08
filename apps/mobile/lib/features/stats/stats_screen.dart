import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/terminal_tokens.dart';
import '../../core/widgets/term_widgets.dart';
import '../log/log_queue.dart';

/// Stats with week navigation, real totals, L-D chart, OVER_ flag.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});
  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int _weekOffset = 0;
  bool _pressedLeft = false;
  bool _pressedRight = false;

  Widget _arrow(
    String label,
    bool pressed,
    VoidCallback onTap,
    void Function(bool) setPressed,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => setPressed(true)),
      onTapUp: (_) => setState(() => setPressed(false)),
      onTapCancel: () => setState(() => setPressed(false)),
      onTap: () {
        setState(() => setPressed(false));
        onTap();
      },
      child: Container(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        alignment: Alignment.center,
        color: pressed ? TerminalTokens.panel : Colors.transparent,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'monospace',
            color: pressed ? TerminalTokens.text : TerminalTokens.cyan,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(logQueueProvider).asData?.value ?? const [];
    // Semana real Lun-Dom según _weekOffset (0 = actual).
    final now = DateTime.now();
    final monday = now
        .subtract(Duration(days: now.weekday - 1))
        .copyWith(hour: 0, minute: 0, second: 0, millisecond: 0)
        .add(Duration(days: _weekOffset * 7));
    final nextMonday = monday.add(const Duration(days: 7));
    bool inWeek(String iso) {
      try {
        final dt = DateTime.parse(iso);
        return !dt.isBefore(monday) && dt.isBefore(nextMonday);
      } catch (_) {
        return _weekOffset == 0;
      }
    }

    final logs = all.where((l) => inWeek(l.createdAt)).toList();
    final prevMonday = monday.subtract(const Duration(days: 7));
    var prevKcal = 0;
    for (final l in all) {
      try {
        final dt = DateTime.parse(l.createdAt);
        if (!dt.isBefore(prevMonday) && dt.isBefore(monday)) {
          prevKcal += l.kcal ?? 0;
        }
      } catch (_) {}
    }
    final total = logs.length;
    final meals = logs.where((l) => (l.kcal ?? 0) > 0).length;
    final kcal = logs.fold<int>(0, (a, l) => a + (l.kcal ?? 0));
    const days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    final perDay = List<int>.filled(7, 0);
    for (final l in logs) {
      try {
        final dt = DateTime.parse(l.createdAt);
        perDay[(dt.weekday - 1).clamp(0, 6)] += (l.kcal ?? 0);
      } catch (_) {}
    }
    final maxV = perDay.fold<int>(1, (a, b) => a > b ? a : b);
    final chart = days
        .asMap()
        .entries
        .map((e) {
          final fill = (perDay[e.key] / maxV * 8).round().clamp(0, 8);
          return '${e.value} [${'#' * fill}${'.' * (8 - fill)}]';
        })
        .join(' ');
    // Score derivado: prom = media kcal/log, max = pico, delta = semana - previa.
    final prom = total == 0 ? 0 : (kcal / total).round();
    var maxLog = 0;
    var carbs = 0, fat = 0, protein = 0;
    for (final l in logs) {
      final k = l.kcal ?? 0;
      if (k > maxLog) maxLog = k;
      carbs += l.carbs ?? 0;
      fat += l.fat ?? 0;
      protein += l.protein ?? 0;
    }
    final delta = kcal - prevKcal;
    final macroTotal = carbs + fat + protein;
    final carbPct = macroTotal == 0 ? 0 : ((carbs / macroTotal * 100).round());
    final fatPct = macroTotal == 0 ? 0 : ((fat / macroTotal * 100).round());
    final protPct = macroTotal == 0
        ? 0
        : (100 - carbPct - fatPct).clamp(0, 100);
    final over = carbPct > 40;
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        TermPanel(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Semantics(
                  label: '> STATS_',
                  excludeSemantics: true,
                  container: true,
                  child: Text(
                    _weekOffset == 0
                        ? '> STATS_ ESTA_SEMANA'
                        : '> STATS_ SEMANA $_weekOffset',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Semantics(
                    label: 'Semana anterior',
                    button: true,
                    child: _arrow(
                      '[<]',
                      _pressedLeft,
                      () => setState(() => _weekOffset--),
                      (v) => _pressedLeft = v,
                    ),
                  ),
                  Semantics(
                    label: 'Semana siguiente',
                    button: true,
                    child: _arrow(
                      '[>]',
                      _pressedRight,
                      () => setState(() => _weekOffset++),
                      (v) => _pressedRight = v,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TermPanel(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    'TOTAL\n$total',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                    ),
                  ),
                  Text(
                    'COMIDAS\n$meals',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                    ),
                  ),
                  Text(
                    'KCAL\n$kcal',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                    ),
                  ),
                  Text(
                    'SEMANA\n$_weekOffset',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.dim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _weekOffset--),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const Text(
                    'weekly_recap_ ver semana previa',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.cyan,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TermPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PUNT_PROM $prom  PUNT_MAX $maxLog  DELTA ${delta >= 0 ? '+' : ''}$delta',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                chart,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.lime,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TermPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'BALANCE_MACROS',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12,
                ),
              ),
              TermBar(current: carbPct, total: 100),
              Text(
                'CARB $carbPct%${over ? ' OVER_' : ''}',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: over ? TerminalTokens.magenta : TerminalTokens.dim,
                  fontSize: 12,
                ),
              ),
              TermBar(current: fatPct, total: 100),
              Text(
                'GRASA $fatPct%',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12,
                ),
              ),
              TermBar(current: protPct, total: 100),
              Text(
                'PROT $protPct%',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
