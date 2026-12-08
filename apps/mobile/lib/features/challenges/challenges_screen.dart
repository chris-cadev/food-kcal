import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/terminal_tokens.dart';
import '../../core/widgets/term_widgets.dart';
import '../log/log_queue.dart';

/// Challenges without store/paywall, derived from real logs.
class ChallengesScreen extends ConsumerWidget {
  const ChallengesScreen({super.key});

  void _openBreakdown(BuildContext context, int pts, int done, int total) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: TerminalTokens.panel,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '> DESGLOSE_PTS_',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.cyan,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'total $pts pts — $done/$total retos',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.text,
                ),
              ),
              const Text(
                'sin paywall, sin tienda_',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(logQueueProvider).asData?.value ?? const [];
    final meals = logs.where((l) => (l.kcal ?? 0) > 0).length;
    final dailyDone = (meals >= 3 ? 1 : 0) + (meals >= 1 ? 1 : 0);
    final pts = dailyDone * 25 + (meals >= 3 ? 35 : 0);
    final firstDone = meals >= 1;
    final steadyCur = meals.clamp(0, 3);
    // Semanal deriva de los logs acumulados (la cola retiene historial
    // local): racha semanal 0..7 sin fijos.
    final weeklyCur = logs.where((l) => (l.kcal ?? 0) > 0).length.clamp(0, 7);
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        TermPanel(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Semantics(
                label: '> RETOS_',
                excludeSemantics: true,
                container: true,
                child: const Text(
                  '> RETOS_',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.text,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _openBreakdown(context, pts, dailyDone, 4),
                child: Text(
                  'PTS:$pts',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.amber,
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
                'DIARIO $dailyDone/4  11h restantes',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12,
                ),
              ),
              _Row(
                title: 'Balance calorico',
                sub: 'Alcanza el 90% de tu meta · $meals logs',
                cur: meals,
                tot: 3,
                pts: 35,
              ),
              _Row(
                title: 'Mantente constante',
                sub: 'Registra comidas 3 veces',
                cur: steadyCur,
                tot: 3,
                pts: 25,
              ),
              _Row(
                title: 'Come conscientemente',
                sub: '70pts en 3 comidas',
                cur: steadyCur,
                tot: 3,
                pts: 35,
              ),
              _Row(
                title: 'Empezar de nuevo',
                sub: 'Registra tu primera comida',
                cur: firstDone ? 1 : 0,
                tot: 1,
                pts: 20,
                done: firstDone,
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
                'SEMANAL $weeklyCur/7  6d restantes',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12,
                ),
              ),
              _Row(
                title: 'Mantén la racha',
                sub: '7 dias seguidos · $weeklyCur logs',
                cur: weeklyCur,
                tot: 7,
                pts: 100,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String title;
  final String sub;
  final int cur;
  final int tot;
  final int pts;
  final bool done;
  const _Row({
    required this.title,
    required this.sub,
    required this.cur,
    required this.tot,
    required this.pts,
    this.done = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = done || (tot > 0 && cur >= tot);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDialog(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: TerminalTokens.panel,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '> ${title}_',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.cyan,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sub,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$cur/$tot · +$pts pts${isDone ? ' · COMPLETE_' : ''}',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.dim,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                border: Border.fromBorderSide(TerminalTokens.borderSide),
              ),
              child: Text(
                isDone ? '[X]' : '[!]',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.cyan,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isDone ? '$title COMPLETE_' : title,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                    ),
                  ),
                  Text(
                    sub,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.dim,
                      fontSize: 11,
                    ),
                  ),
                  TermBar(current: cur, total: tot),
                ],
              ),
            ),
            Text(
              '+$pts',
              style: const TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
