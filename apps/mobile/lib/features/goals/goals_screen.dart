import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/terminal_tokens.dart';
import '../../core/widgets/term_widgets.dart';
import '../../l10n/app_strings.dart';
import '../log/log_queue.dart';

/// Local goals editor with SharedPreferences persistence.
/// Recalcular plan stays blocked in v0.x physical.
class GoalsScreen extends ConsumerStatefulWidget {
  final bool embedded;
  const GoalsScreen({super.key, this.embedded = false});
  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  final _cal = TextEditingController(text: '1738');
  final _macros = TextEditingController(text: '156/65/130');
  final _steps = TextEditingController(text: '10000');
  final _weight = TextEditingController(text: '79,5');
  bool _fast = true;
  String _fastMode = 'Ligero';
  double _water = 67;
  String? _err;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _cal.text = (p.getInt('goal_cal') ?? 1738).toString();
      _macros.text = p.getString('goal_macros') ?? '156/65/130';
      _steps.text = (p.getInt('goal_steps') ?? 10000).toString();
      _fast = p.getBool('goal_fast') ?? true;
      _fastMode = p.getString('goal_fast_mode') ?? 'Ligero';
      _water = p.getDouble('goal_water') ?? 67;
      _loaded = true;
    });
    ref.read(goalKcalProvider.notifier).value =
        int.tryParse(_cal.text) ?? 1738;
    ref.read(waterGoalPctProvider.notifier).value = _water;
  }

  @override
  void dispose() {
    _cal.dispose();
    _macros.dispose();
    _steps.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final v = int.tryParse(_cal.text.trim());
    if (v == null || v < 800 || v > 6000) {
      setState(() => _err = AppStrings.outOfRange);
      return;
    }
    final steps = int.tryParse(_steps.text.trim());
    if (steps == null || steps < 1000 || steps > 50000) {
      setState(() => _err = AppStrings.outOfRange);
      return;
    }
    final p = await SharedPreferences.getInstance();
    await p.setInt('goal_cal', v);
    await p.setString('goal_macros', _macros.text.trim());
    await p.setInt('goal_steps', int.tryParse(_steps.text.trim()) ?? 10000);
    await p.setBool('goal_fast', _fast);
    await p.setString('goal_fast_mode', _fastMode);
    await p.setDouble('goal_water', _water);
    ref.read(goalKcalProvider.notifier).value = v;
    if (!mounted) return;
    setState(() => _err = null);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('saved_')));
  }

  Future<void> _saveWater() async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('goal_water', _water);
    ref.read(waterGoalPctProvider.notifier).value = _water;
    if (!mounted) return;
    final done = _water >= 100;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(done ? 'agua 100% guardada_' : 'saved_')));
  }

  Future<void> _saveWeight() async {
    final raw = _weight.text.trim().replaceAll(',', '.');
    final v = double.tryParse(raw);
    if (v == null || v <= 0 || v > 500) {
      setState(() => _err = AppStrings.outOfRange);
      return;
    }
    await ref.read(logQueueProvider.notifier).addWeight(v);
    if (!mounted) return;
    setState(() => _err = null);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('saved_')));
  }

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      padding: const EdgeInsets.all(10),
      children: [
        const TermPanel(
          child: Text('> GOALS_',
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.text)),
        ),
        const SizedBox(height: 8),
        TermPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('CAL [EditText 1738] + Guardar/Actualizar',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.dim,
                      fontSize: 12)),
              TextField(
                  controller: _cal,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: const InputDecoration(
                      border: InputBorder.none, hintText: '1738')),
              TextField(
                  controller: _macros,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: const InputDecoration(
                      border: InputBorder.none, hintText: 'macros')),
              TextField(
                  controller: _steps,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: const InputDecoration(
                      border: InputBorder.none, hintText: '10000')),
              if (_err != null)
                Text(_err!,
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.magenta)),
              Row(
                children: [
                  GestureDetector(
                    onTap: _save,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: const BoxDecoration(
                          color: TerminalTokens.cyan),
                      child: const Text('[Guardar]',
                          style: TextStyle(
                              fontFamily: 'monospace',
                              color: Colors.black)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _save,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: const BoxDecoration(
                          border: Border.fromBorderSide(
                              TerminalTokens.borderSide)),
                      child: const Text('[Actualizar]',
                          style: TextStyle(
                              fontFamily: 'monospace',
                              color: TerminalTokens.cyan)),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('AYUNO Switch + modo',
                      style: TextStyle(
                          fontFamily: 'monospace',
                          color: TerminalTokens.text,
                          fontSize: 12)),
                  Switch(
                      value: _fast,
                      onChanged: (v) => setState(() => _fast = v)),
                ],
              ),
              Row(
                children: [
                  for (final m in ['Ligero', 'Clásico'])
                    GestureDetector(
                      onTap: () => setState(() => _fastMode = m),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            border: const Border.fromBorderSide(
                                TerminalTokens.borderSide),
                            color: _fastMode == m
                                ? TerminalTokens.cyan
                                : null),
                        child: Text('[$m]',
                            style: TextStyle(
                                fontFamily: 'monospace',
                                color: _fastMode == m
                                    ? Colors.black
                                    : TerminalTokens.text)),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AGUA SeekBar ${_water.round()}% + Guardar',
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                      fontSize: 12)),
              Slider(
                  value: _water,
                  min: 0,
                  max: 100,
                  onChanged: (v) => setState(() => _water = v)),
              GestureDetector(
                onTap: _saveWater,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                      color: TerminalTokens.cyan),
                  child: const Text('[Guardar agua]',
                      style: TextStyle(
                          fontFamily: 'monospace',
                          color: Colors.black)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                  controller: _weight,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'PESO picker 79,5kg')),
              GestureDetector(
                onTap: _saveWeight,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                      border: Border.fromBorderSide(
                          TerminalTokens.borderSide)),
                  child: const Text('[Guardar peso]',
                      style: TextStyle(
                          fontFamily: 'monospace',
                          color: TerminalTokens.cyan)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const TermPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quemadas 209 (solo lectura)',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.dim,
                      fontSize: 12)),
              Text('Modo inteligente ON_ (solo lectura)',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.dim,
                      fontSize: 12)),
              SizedBox(height: 6),
              Text('[Recalcular plan] NO_DISPONIBLE_EN_v0.x_',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.magenta)),
            ],
          ),
        ),
      ],
    );
    // Goals can be pushed standalone (gear) or embedded in tabs.
    if (!_loaded) {
      return Scaffold(
          backgroundColor: TerminalTokens.bg, body: SafeArea(child: body));
    }
    if (widget.embedded) {
      return SafeArea(child: body);
    }
    // If we can pop, show an app bar with back; otherwise plain (tab use).
    return Scaffold(
      backgroundColor: TerminalTokens.bg,
      appBar: AppBar(
          title: const Text('Goals',
              style: TextStyle(fontFamily: 'monospace')),
          backgroundColor: TerminalTokens.panel,
          leading: const BackButton()),
      body: SafeArea(child: body),
    );
  }
}
