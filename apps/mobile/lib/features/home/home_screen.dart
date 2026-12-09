import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/api_config.dart';
import '../../core/theme/terminal_tokens.dart';
import '../../core/widgets/term_widgets.dart';
import '../../l10n/app_strings.dart';
import '../goals/goals_screen.dart';
import '../log/log_queue.dart';
import '../log/log_sheet.dart';
import '../log/log_view.dart';
import '../log/plus_sheet.dart';
import '../log/workout_sheets.dart';
import '../challenges/challenges_screen.dart';
import '../stats/stats_screen.dart';

/// Daily HUD option B: statusline + HP blocks, no mascot/store.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;
  void setTab(int v) => setState(() => _tab = v);

  @override
  void initState() {
    super.initState();
    // Dev-sync: one silent round on open when an api is configured.
    // No api (default) or no network means local-only mode: the failure
    // stays silent by spec, the queue retries with backoff next time.
    if (ApiConfig.hasApi) {
      Future.microtask(() async {
        try {
          await ref
              .read(logQueueProvider.notifier)
              .syncWithApi(ApiConfig.baseUrl);
        } catch (_) {
          // Silent by spec: same id, retryCount + 1, UI untouched.
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bodies = [
      const _HudBody(),
      const ChallengesScreen(),
      const StatsScreen(),
      const GoalsScreen(embedded: true),
      const LogView(),
    ];
    return Scaffold(
      backgroundColor: TerminalTokens.bg,
      body: SafeArea(child: bodies[_tab.clamp(0, bodies.length - 1)]),
      bottomNavigationBar: SafeArea(
        top: false,
        child: TermCommandBar(
          index: _tab.clamp(0, 3),
          onTap: (i) {
            if (i == 99) {
              showModalBottomSheet(
                context: context,
                backgroundColor: TerminalTokens.panel,
                builder: (_) => PlusSheet(
                  onOpenLogView: () => setState(() => _tab = 4),
                ),
              );
              return;
            }
            setState(() => _tab = i);
          },
        ),
      ),
    );
  }
}

class _HudBody extends ConsumerWidget {
  const _HudBody();

  void _openHistory(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const HistoryScreen()));
  }

  void _openStreak(BuildContext context) {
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
                '> RACHA_S12_',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.cyan,
                ),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemCount: 28,
                itemBuilder: (_, i) => Container(
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    border: Border.fromBorderSide(TerminalTokens.borderSide),
                  ),
                  child: Text(
                    i < 20 ? '[#]' : '[ ]',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.lime,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Text(
                  AppStrings.understood,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.cyan,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openTodayStory(BuildContext context, WidgetRef ref) {
    final logs = ref.read(logQueueProvider).asData?.value ?? const [];
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: TerminalTokens.bg,
          appBar: AppBar(
            title: const Text(
              '7-13 dic',
              style: TextStyle(fontFamily: 'monospace'),
            ),
            backgroundColor: TerminalTokens.panel,
            leading: const BackButton(),
          ),
          body: ListView(
            padding: const EdgeInsets.all(10),
            children: [
              const TermPanel(
                child: Text(
                  '> HISTORIA_S11_ 7-13 dic',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.cyan,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              for (final l in logs)
                TermPanel(
                  child: Text(
                    '${formatTime(l.createdAt)} ${(l.content ?? l.photoPath ?? l.kind)} ${(l.kcal ?? 0)}kcal',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                      fontSize: 12,
                    ),
                  ),
                ),
              if (logs.isEmpty)
                const TermPanel(
                  child: Text(
                    AppStrings.emptyToday,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openGoals(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const GoalsScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(logQueueProvider);
    final rest = ref.watch(calRestProvider);
    final hp = ref.watch(hpProvider);
    final waterMl = ref.watch(waterMlProvider);
    final waterGoalMl = ref.watch(waterGoalMlProvider);
    final goal = ref.watch(goalKcalProvider);
    final weight = ref.watch(latestWeightProvider);
    final fasting = ref.watch(fastingActiveProvider);
    final waterPct = waterGoalMl <= 0
        ? 0
        : ((waterMl / waterGoalMl * 100).clamp(0, 100)).round();
    final blocks = (waterPct / 10).round().clamp(0, 10);
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        TermPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    label: 'HOY_HISTORIA',
                    excludeSemantics: true,
                    container: true,
                    button: true,
                    child: GestureDetector(
                      onTap: () => _openTodayStory(context, ref),
                      child: const Text(
                        '> FOOD-KCAL v0.1   [HOY]',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: TerminalTokens.dim,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _openGoals(context),
                    child: const Text(
                      '[engrane]',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.cyan,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => _openStreak(context),
                    child: const Text(
                      '> boot ok_  RACHA:67',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.text,
                      ),
                    ),
                  ),
                  HpBlocks(value: hp),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            final st = context.findAncestorStateOfType<_HomeScreenState>();
            st?.setTab(2);
          },
          child: const TermPanel(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '[!] RESUMEN_SEMANAL LISTO\nnov 30-dic 6',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                    ),
                  ),
                ),
                Text(
                  '--->',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.cyan,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        TermPanel(
          glow: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    label: 'CAL_RESTANTES',
                    excludeSemantics: true,
                    container: true,
                    button: true,
                    child: GestureDetector(
                      onTap: () => showDialog(
                        context: context,
                        builder: (_) => const _HealthDialog(),
                      ),
                      child: const Text(
                        'CAL_RESTANTES',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: TerminalTokens.dim,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    label: '[+LOG]',
                    excludeSemantics: true,
                    container: true,
                    button: true,
                    child: GestureDetector(
                      onTap: () => showModalBottomSheet(
                        context: context,
                        backgroundColor: TerminalTokens.panel,
                        builder: (_) => const LogSheet(),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: const BoxDecoration(
                          border: Border.fromBorderSide(
                            TerminalTokens.borderSide,
                          ),
                        ),
                        child: const Text(
                          '[+LOG]',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            color: TerminalTokens.cyan,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '$rest',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 40,
                  color: TerminalTokens.text,
                ),
              ),
              Text(
                'meta $goal - ingerido ${goal - rest}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 11,
                ),
              ),
              _MacroBars(),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const _BurnCard(),
        const SizedBox(height: 8),
        TermPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ULTIMOS_LOGS',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 12,
                ),
              ),
              queue.when(
                loading: () => const Text(
                  'loading_',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.dim,
                  ),
                ),
                error: (e, _) => Text(
                  'ERR $e',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.magenta,
                  ),
                ),
                data: (logs) {
                  if (logs.isEmpty) {
                    return const Text(
                      AppStrings.emptyToday,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.text,
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final l in logs.take(3))
                        Text(
                          '${formatTime(l.createdAt)} ${(l.content ?? l.photoPath ?? l.kind)} ... ${((l.kcal?.toString() ?? "pend"))} kcal',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            color: TerminalTokens.text,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  );
                },
              ),
              Semantics(
                label: '[VER_TODO]',
                excludeSemantics: true,
                container: true,
                button: true,
                child: GestureDetector(
                  onTap: () => _openHistory(context),
                  child: const Text(
                    AppStrings.seeAll,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.cyan,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TermPanel(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AGUA [${'#' * blocks}${'-' * (10 - blocks)}] $waterMl/$waterGoalMl ml',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.text,
                  fontSize: 12,
                ),
              ),
              GestureDetector(
                onTap: () => ref.read(logQueueProvider.notifier).addWater(250),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(
                    border: Border.fromBorderSide(TerminalTokens.borderSide),
                  ),
                  child: const Text(
                    '[+250]',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.cyan,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TermPanel(
          child: Text(
            'PESO ${weight == null ? '—' : '${weight.toStringAsFixed(1).replaceAll('.', ',')}kg'}  AYUNO ${fasting ? 'activo' : '—'}',
            style: const TextStyle(
              fontFamily: 'monospace',
              color: TerminalTokens.text,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _HealthDialog extends StatelessWidget {
  const _HealthDialog();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: TerminalTokens.panel,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '> CALC_DETALLE_',
              style: TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.cyan,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'meta 1738 - ingerido 144 = 1594 rest.',
              style: TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.text,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: const Text(
                AppStrings.understood,
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.cyan,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Burn card: Quemadas + meta 209 + excedente +N (spec daily-hud).
class _BurnCard extends ConsumerWidget {
  const _BurnCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final burned = ref.watch(burnedKcalProvider);
    final min = ref.watch(burnedMinProvider);
    final surplus = ref.watch(burnSurplusProvider);
    final state = burned == 0
        ? 'Sin entreno hoy'
        : (surplus > 0 ? '✓ Meta alcanzada: 209 kcal' : '✓ Registrado');
    return TermPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('QUEMADAS ',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.dim,
                      fontSize: 12)),
              Text('$burned',
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text)),
              const Spacer(),
              Text(surplus > 0 ? '+$surplus' : 'META 209 kcal',
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.lime,
                      fontSize: 11)),
            ],
          ),
          Text('Calorías quemadas: $burned · Entrenamientos ${min}m · $state',
              style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.text,
                  fontSize: 12)),
          GestureDetector(
            onTap: () => showModalBottomSheet(
              context: context,
              backgroundColor: TerminalTokens.panel,
              isScrollControlled: true,
              builder: (_) => const WorkoutSearchSheet(),
            ),
            child: const Text('[ENTRENO]',
                style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.cyan)),
          ),
        ],
      ),
    );
  }
}

/// Macro bars derived from today's queue (no fixed consumed values).
/// Goal totals default to S37 (156/65/130) until goals become structured.
class _MacroBars extends ConsumerWidget {
  const _MacroBars();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carbs = ref.watch(consumedCarbsProvider);
    final fat = ref.watch(consumedFatProvider);
    final protein = ref.watch(consumedProteinProvider);
    Text label(String name, int cur, int tot) => Text(
      '$name $cur/${tot}g',
      style: const TextStyle(
        fontFamily: 'monospace',
        color: TerminalTokens.dim,
        fontSize: 12,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TermBar(current: carbs, total: 156),
        label('CARB', carbs, 156),
        TermBar(current: fat, total: 65),
        label('GRASA', fat, 65),
        TermBar(current: protein, total: 130),
        label('PROT', protein, 130),
      ],
    );
  }
}

/// Full history sharing the same queue, with share action (S14).
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(logQueueProvider);
    return Scaffold(
      backgroundColor: TerminalTokens.bg,
      appBar: AppBar(
        title: const Text(
          'Historial',
          style: TextStyle(fontFamily: 'monospace'),
        ),
        backgroundColor: TerminalTokens.panel,
        actions: [
          IconButton(
            tooltip: 'Compartir',
            icon: const Text(
              '[share]',
              style: TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.cyan,
              ),
            ),
            onPressed: () {
              final logs = ref.read(logQueueProvider).asData?.value ?? const [];
              final body = logs
                  .map((l) => '${l.content ?? l.kind} ${(l.kcal ?? 0)}kcal')
                  .join('\n');
              showDialog(
                context: context,
                builder: (_) => Dialog(
                  backgroundColor: TerminalTokens.panel,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      body.isEmpty ? 'vacio_' : body,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.text,
                      ),
                    ),
                  ),
                ),
              );
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('shared_')));
            },
          ),
        ],
      ),
      body: queue.when(
        loading: () => const Center(child: Text('loading_')),
        error: (e, _) => Center(child: Text('ERR $e')),
        data: (logs) => ListView.builder(
          itemCount: logs.length,
          itemBuilder: (context, i) {
            final log = logs[i];
            return ListTile(
              title: Text(
                '${log.content ?? log.photoPath ?? log.kind} ${(log.kcal ?? 0)}kcal',
                style: const TextStyle(fontFamily: 'monospace'),
              ),
              subtitle: Text(
                formatTime(log.createdAt),
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            );
          },
        ),
      ),
    );
  }
}
