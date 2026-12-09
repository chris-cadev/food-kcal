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
        const SizedBox(height: 8),
        const _PuntLinePanel(),
        const SizedBox(height: 8),
        const _StackedMacrosPanel(),
        const SizedBox(height: 8),
        const _CalBarsPanel(),
        const SizedBox(height: 8),
        const _FastingWaterEmptyPanel(),
        const SizedBox(height: 8),
        const _ProteinFiberPanel(),
        const SizedBox(height: 8),
        const _DiversityPanel(),
        const SizedBox(height: 8),
        const _WeightPanel(),
      ],
    );
  }
}

class _PuntLinePanel extends StatelessWidget {
  const _PuntLinePanel();
  @override
  Widget build(BuildContext context) {
    return TermPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('PUNTUACIÓN NUTRICIONAL',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
          const Text('54 prom. · 87 máx · -18 semana',
              style: TextStyle(
                  fontFamily: 'monospace', color: TerminalTokens.text)),
          const SizedBox(height: 4),
          SizedBox(
            height: 110,
            width: double.infinity,
            child: CustomPaint(painter: _PuntPainter()),
          ),
          const Text('Línea con promedio · vacíos en M/M (long-press: valor día)',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 11)),
        ],
      ),
    );
  }
}

class _PuntPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final axis = Paint()
      ..color = TerminalTokens.border
      ..strokeWidth = 1;
    canvas.drawLine(
        const Offset(24, 8), Offset(24, size.height - 18), axis);
    canvas.drawLine(Offset(24, size.height - 18),
        Offset(size.width - 4, size.height - 18), axis);
    // promedio dashed
    final promY = size.height * 0.45;
    final dash = Paint()
      ..color = TerminalTokens.dim
      ..strokeWidth = 1;
    for (var x = 24.0; x < size.width - 4; x += 6) {
      canvas.drawLine(Offset(x, promY), Offset(x + 3, promY), dash);
    }
    // serie L-D con huecos en M/M
    final vals = [68.0, null, null, 60.0, 62.0, 60.0, 48.0];
    final xs = List.generate(
        7, (i) => 34.0 + i * ((size.width - 44) / 6));
    double yOf(double v) =>
        size.height - 18 - ((v - 30) / 65).clamp(0, 1) * (size.height - 30);
    final line = Paint()
      ..color = TerminalTokens.cyan
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path();
    var started = false;
    for (var i = 0; i < 7; i++) {
      final v = vals[i];
      if (v == null) {
        started = false;
        continue;
      }
      final p = Offset(xs[i], yOf(v));
      if (!started) {
        path.moveTo(p.dx, p.dy);
        started = true;
      } else {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawCircle(
          p, 3, Paint()..color = TerminalTokens.cyan);
    }
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StackedMacrosPanel extends StatelessWidget {
  const _StackedMacrosPanel();
  static const days = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  static const prot = [18, 20, 30, 19, 18, 21, 18];
  static const fat = [32, 40, 43, 42, 44, 41, 52];
  static const carb = [50, 40, 27, 39, 38, 38, 30];

  @override
  Widget build(BuildContext context) {
    return TermPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('BALANCE_MACROS 7 días (P/G/C apiladas)',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: GestureDetector(
                    onLongPress: () => ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(
                            content: Text(
                                '${days[i]} · P ${prot[i]}% · G ${fat[i]}% · C ${carb[i]}%'))),
                    child: Column(
                      children: [
                        Container(
                          height: 96,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: const BoxDecoration(
                            border: Border.fromBorderSide(
                                TerminalTokens.borderSide),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                  height: 96 * carb[i] / 100,
                                  color: const Color(0xFFFFC531)),
                              Container(
                                  height: 96 * fat[i] / 100,
                                  color: const Color(0xFF3B82F6)),
                              Container(
                                  height: 96 * prot[i] / 100,
                                  color: const Color(0xFF22C55E)),
                            ],
                          ),
                        ),
                        Text(days[i],
                            style: const TextStyle(
                                fontFamily: 'monospace',
                                color: TerminalTokens.dim,
                                fontSize: 11)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalBarsPanel extends StatelessWidget {
  const _CalBarsPanel();
  static const days = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  static const kcal = [0, 0, 0, 2150, 1600, 2200, 600];

  @override
  Widget build(BuildContext context) {
    return TermPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('CALORÍAS — 1750 prom. diario',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: GestureDetector(
                    onLongPress: () => ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(
                            content: Text(kcal[i] == 0
                                ? '${days[i]} · sin datos'
                                : '${days[i]} · ${kcal[i]} kcal'))),
                    child: Column(
                      children: [
                        Container(
                          height: 64,
                          margin:
                              const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            border: const Border.fromBorderSide(
                                TerminalTokens.borderSide),
                            color: kcal[i] == 0
                                ? Colors.transparent
                                : TerminalTokens.panel,
                          ),
                          child: kcal[i] == 0
                              ? const Center(
                                  child: Text('—',
                                      style: TextStyle(
                                          fontFamily: 'monospace',
                                          color: TerminalTokens.dim)))
                              : Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    height: (kcal[i] / 2200 * 64)
                                        .clamp(8, 64)
                                        .toDouble(),
                                    color: TerminalTokens.cyan,
                                  ),
                                ),
                        ),
                        Text(days[i],
                            style: const TextStyle(
                                fontFamily: 'monospace',
                                color: TerminalTokens.dim,
                                fontSize: 11)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FastingWaterEmptyPanel extends StatelessWidget {
  const _FastingWaterEmptyPanel();
  @override
  Widget build(BuildContext context) {
    return const TermPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('AYUNO · AGUA — vacíos esta semana',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
          Text('Ayuno: 0h 0m prom. · Agua: 0 ml prom.',
              style: TextStyle(
                  fontFamily: 'monospace', color: TerminalTokens.text)),
          Text('Gráficas L–D vacías · ejes 24–0 y 1000–0',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 11)),
        ],
      ),
    );
  }
}

class _ProteinFiberPanel extends StatelessWidget {
  const _ProteinFiberPanel();
  @override
  Widget build(BuildContext context) {
    return const TermPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PROTEÍNAS · FIBRA',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
          Text('74 g prom. diario · 33 g por comida',
              style: TextStyle(
                  fontFamily: 'monospace', color: TerminalTokens.text)),
          Text('Proteína demasiado baja — añade carnes magras o lácteos.',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
          SizedBox(height: 8),
          Text('16 g fibra diario · 6 g por comida',
              style: TextStyle(
                  fontFamily: 'monospace', color: TerminalTokens.text)),
          Text('Fibra baja — suma verduras o legumbres.',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
        ],
      ),
    );
  }
}

class _DiversityPanel extends StatefulWidget {
  const _DiversityPanel();
  @override
  State<_DiversityPanel> createState() => _DiversityPanelState();
}

class _DiversityPanelState extends State<_DiversityPanel> {
  bool _loading = false;
  bool _open = false;

  void _openWeek(String name) {
    setState(() {
      _loading = true;
      _open = true;
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    const top = ['tortilla', 'huevo frito', 'tomates roma', 'yogur'];
    return TermPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('DIVERSIDAD ALIMENTARIA',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
          const Text('52 ingredientes −23 vs pasada',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.text,
                  fontSize: 18)),
          for (var i = 0; i < top.length; i++)
            GestureDetector(
              onTap: () => _openWeek(top[i]),
              child: Text('${i + 1} ${top[i]}',
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                      fontSize: 12)),
            ),
          if (_open)
            Text(_loading ? 'cargando semana… (skeleton)' : '2 registros demo',
                style: const TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.dim,
                    fontSize: 12)),
        ],
      ),
    );
  }
}

class _WeightPanel extends StatelessWidget {
  const _WeightPanel();
  @override
  Widget build(BuildContext context) {
    return const TermPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PESO',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
          Text('79,5 kg Actual · = 0 kg progreso',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.text,
                  fontSize: 16)),
          Text('Un solo punto rojo en D ~80 · eje 77–83',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12)),
        ],
      ),
    );
  }
}
