import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/terminal_tokens.dart';
import 'log_queue.dart';

/// Workout rates (demo constants from HTML replica).
const workoutRates = {'futbol': 9.83, 'caminata': 5.03};

/// Workout search S105.
class WorkoutSearchSheet extends ConsumerStatefulWidget {
  const WorkoutSearchSheet({super.key});
  @override
  ConsumerState<WorkoutSearchSheet> createState() =>
      _WorkoutSearchSheetState();
}

class _WorkoutSearchSheetState extends ConsumerState<WorkoutSearchSheet> {
  final _q = TextEditingController(text: 'Fútbol');
  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  List<Map<String, Object>> _results() {
    final q = _q.text.trim().toLowerCase();
    if (q.contains('futbol') || q.contains('fútbol')) {
      return [
        {'name': 'Fútbol / Fútbol', 'meta': '30 min · 295 kcal', 'rate': 9.83, 'min': 30},
      ];
    }
    if (q.isEmpty) {
      return [
        {'name': 'Fútbol / Fútbol', 'meta': '30 min · 295 kcal', 'rate': 9.83, 'min': 30},
        {'name': 'Caminata rápida', 'meta': '15 min · 76 kcal', 'rate': 5.03, 'min': 15},
      ];
    }
    if (q.contains('caminata larga')) return [];
    if (q.contains('caminata')) {
      return [
        {'name': 'Caminata casual', 'meta': '15 min · 75 kcal', 'rate': 5.03, 'min': 15},
        {'name': 'Caminata rápida', 'meta': '15 min · 76 kcal', 'rate': 5.03, 'min': 15},
        {'name': 'Caminata intensa', 'meta': '20 min · 101 kcal', 'rate': 5.03, 'min': 20},
      ];
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final res = _results();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Buscar entrenamiento',
                style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.text)),
            TextField(
              controller: _q,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontFamily: 'monospace'),
              decoration: const InputDecoration(
                  hintText: 'Buscar entrenamiento… ej Fútbol',
                  hintStyle: TextStyle(fontFamily: 'monospace')),
            ),
            const SizedBox(height: 8),
            for (final r in res)
              ListTile(
                dense: true,
                title: Text(r['name'] as String,
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.text)),
                subtitle: Text(r['meta'] as String,
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.dim,
                        fontSize: 12)),
                onTap: () {
                  Navigator.of(context).pop();
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: TerminalTokens.panel,
                    isScrollControlled: true,
                    builder: (_) => WorkoutDetailSheet(
                      name: r['name'] as String,
                      rate: r['rate'] as double,
                      minutes: r['min'] as int,
                    ),
                  );
                },
              ),
            if (res.isEmpty) ...[
              const Text('Sin resultados para esa búsqueda.',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.dim)),
              const SizedBox(height: 8),
              const Text('✨ ANALIZAR ENTRENAMIENTO CON IA',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.cyan)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Workout detail S106 + time S110 simplified.
class WorkoutDetailSheet extends ConsumerStatefulWidget {
  final String name;
  final double rate;
  final int minutes;
  const WorkoutDetailSheet(
      {super.key,
      required this.name,
      required this.rate,
      required this.minutes});

  @override
  ConsumerState<WorkoutDetailSheet> createState() =>
      _WorkoutDetailSheetState();
}

class _WorkoutDetailSheetState extends ConsumerState<WorkoutDetailSheet> {
  late int _min;
  final _custom = TextEditingController();
  String? _err;

  @override
  void initState() {
    super.initState();
    _min = widget.minutes;
  }

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kcal = (_min * widget.rate).round();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.name,
                style: const TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.text)),
            Text('🔥 $kcal kcal · ${widget.rate} kcal / min',
                style: const TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.dim)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final m in [15, 30, 60])
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _min = m),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          border: const Border.fromBorderSide(
                              TerminalTokens.borderSide),
                          color: _min == m ? TerminalTokens.panel : null,
                        ),
                        child: Text('${m} min',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontFamily: 'monospace',
                                color: _min == m
                                    ? TerminalTokens.cyan
                                    : TerminalTokens.dim)),
                      ),
                    ),
                  ),
              ],
            ),
            TextField(
              controller: _custom,
              keyboardType: TextInputType.number,
              onChanged: (v) {
                final n = int.tryParse(v.trim());
                if (n == null || n <= 0) {
                  setState(() => _err = 'USA UN NÚMERO > 0');
                } else {
                  setState(() {
                    _err = null;
                    _min = n;
                  });
                }
              },
              style: const TextStyle(fontFamily: 'monospace'),
              decoration: const InputDecoration(
                  hintText: 'Min personalizado (>0)',
                  hintStyle: TextStyle(fontFamily: 'monospace')),
            ),
            if (_err != null)
              Text(_err!,
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.magenta)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _err != null
                  ? null
                  : () async {
                      await ref
                          .read(logQueueProvider.notifier)
                          .addWorkout('${widget.name} $_min min',
                              burned: kcal);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    '$kcal kcal quemadas / registrado_')));
                      }
                    },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                color: TerminalTokens.cyan,
                child: const Text('✓ REGISTRAR ENTRENAMIENTO',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'monospace', color: Colors.black)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
