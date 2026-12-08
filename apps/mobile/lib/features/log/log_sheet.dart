import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/terminal_tokens.dart';
import '../../l10n/app_strings.dart';
import 'ingredient_modal.dart';
import 'log_queue.dart';

/// Terminal add-sheet: 4 rows + 4 actions (spec log-flows S06/S15).
class LogSheet extends ConsumerStatefulWidget {
  const LogSheet({super.key});

  @override
  ConsumerState<LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends ConsumerState<LogSheet> {
  final _search = TextEditingController();
  final _describe = TextEditingController();
  final _amount = TextEditingController();
  int _tab = 0;
  bool _micDenied = false;
  List<String> _recents = [
    'morrón 9kcal',
    'cebolla 4kcal',
    'ensalada huevo 354kcal',
  ];

  @override
  void dispose() {
    _search.dispose();
    _describe.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    label: '> NUEVO_LOG_',
                    excludeSemantics: true,
                    container: true,
                    child: const Text(
                      '> NUEVO_LOG_',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.cyan,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Text(
                      AppStrings.close,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.cyan,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _row('Entrenamiento', '201 kcal restantes', '>', () async {
                await ref
                    .read(logQueueProvider.notifier)
                    .addWorkout('workout 30min');
                if (mounted) Navigator.of(context).pop();
              }),
              _row(
                'Peso',
                '79,5 kg',
                '>',
                () => _openSimple('PESO kg', 'peso'),
              ),
              _row('Agua', '0 ml', '>', () => _openSimple('AGUA ml', 'agua')),
              _row('Ayuno', 'Programado a las 17:45', '[INICIO]', () async {
                await ref
                    .read(logQueueProvider.notifier)
                    .startFasting('ayuno inicio');
                if (mounted) Navigator.of(context).pop();
              }),
              const Divider(color: TerminalTokens.border),
              Row(
                children: [
                  _action('Ingresar kcal', () => setState(() => _tab = 0)),
                  _action('Describir', () => setState(() => _tab = 1)),
                  _action('Buscar', () => setState(() => _tab = 2)),
                ],
              ),
              const SizedBox(height: 8),
              if (_tab == 0) _quickAdd(),
              if (_tab == 1) _describeBox(),
              if (_tab == 2) _searchBox(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Escanear alimento\n954 kcal restantes',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                      fontSize: 12,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _openScan(),
                    child: Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: TerminalTokens.text,
                      ),
                      child: const Text(
                        '(O)',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String t, String s, String btn, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.text,
                ),
              ),
              Text(
                s,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: const BoxDecoration(
                border: Border.fromBorderSide(TerminalTokens.borderSide),
              ),
              child: Text(
                btn,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.cyan,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(String l, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            border: Border.fromBorderSide(TerminalTokens.borderSide),
          ),
          child: Text(
            l,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'monospace',
              color: TerminalTokens.dim,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  Widget _quickAdd() {
    const quick = ['Huevo 640kcal', 'Galleta 144kcal', 'Morrón 9kcal'];
    return Column(
      children: [
        for (final q in quick)
          ListTile(
            dense: true,
            title: Text(
              q,
              style: const TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.text,
                fontSize: 12,
              ),
            ),
            trailing: const Text(
              '[+]',
              style: TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.cyan,
              ),
            ),
            onTap: () => showModalBottomSheet(
              context: context,
              backgroundColor: TerminalTokens.panel,
              builder: (_) => IngredientModal(name: q.split(' ').first),
            ),
          ),
      ],
    );
  }

  Widget _describeBox() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _describe,
            style: const TextStyle(fontFamily: 'monospace'),
            decoration: const InputDecoration(
              hintText: 'Describe tu comida_',
              hintStyle: TextStyle(fontFamily: 'monospace'),
            ),
          ),
        ),
        GestureDetector(
          onTap: () async {
            final t = _describe.text.trim();
            if (t.isEmpty) return;
            await ref.read(logQueueProvider.notifier).addText(t);
            if (mounted) Navigator.of(context).pop();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            color: TerminalTokens.cyan,
            child: const Text(
              '[Agregar]',
              style: TextStyle(fontFamily: 'monospace', color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchBox() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _search,
                style: const TextStyle(fontFamily: 'monospace'),
                decoration: const InputDecoration(
                  hintText: 'Buscar_ [mic]',
                  hintStyle: TextStyle(fontFamily: 'monospace'),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _micDenied = !_micDenied),
              child: Text(
                _micDenied ? AppStrings.micUnavailable : '[mic]',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.cyan,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '[Recientes][Guardadas]',
              style: TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.dim,
                fontSize: 11,
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _recents = []),
              child: const Text(
                AppStrings.deleteAll,
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        if (_recents.isEmpty)
          const Text(
            AppStrings.noRecents,
            style: TextStyle(
              fontFamily: 'monospace',
              color: TerminalTokens.dim,
              fontSize: 11,
            ),
          ),
        for (final r in _recents)
          ListTile(
            dense: true,
            title: Text(
              r,
              style: const TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.text,
                fontSize: 12,
              ),
            ),
            trailing: const Text(
              '[+]',
              style: TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.cyan,
              ),
            ),
            onTap: () => showModalBottomSheet(
              context: context,
              backgroundColor: TerminalTokens.panel,
              builder: (_) => IngredientModal(name: r.split(' ').first),
            ),
          ),
      ],
    );
  }

  void _openSimple(String title, String kind) {
    _amount.clear();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: TerminalTokens.panel,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '> $title cantidad_',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.cyan,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _amount,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontFamily: 'monospace'),
                decoration: const InputDecoration(
                  hintText: 'cantidad_',
                  hintStyle: TextStyle(fontFamily: 'monospace'),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final notifier = ref.read(logQueueProvider.notifier);
                  final v =
                      double.tryParse(
                        _amount.text.trim().replaceAll(',', '.'),
                      ) ??
                      0;
                  if (kind == 'agua') {
                    await notifier.addWater(v <= 0 ? 250 : v.round());
                  } else if (kind == 'peso') {
                    await notifier.addWeight(v <= 0 ? 79.5 : v);
                  } else if (kind == 'ayuno') {
                    await notifier.startFasting('ayuno inicio');
                  } else {
                    await notifier.addWorkout('$kind $v');
                  }
                  if (mounted) {
                    Navigator.of(context)
                      ..pop()
                      ..pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text(AppStrings.logSaved)),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  color: TerminalTokens.cyan,
                  child: const Text(
                    '[Guardar] log saved_',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openScan() {
    final textCtrl = TextEditingController();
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '> SCAN_ [flash] [gallery] (O)',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.cyan,
                      fontSize: 12,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Text(
                      AppStrings.close,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.cyan,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                '[preview mock sin camara real]',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.dim,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: textCtrl,
                style: const TextStyle(fontFamily: 'monospace'),
                decoration: const InputDecoration(
                  hintText: 'text_log: __________',
                  hintStyle: TextStyle(fontFamily: 'monospace'),
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () async {
                  final t = textCtrl.text.trim();
                  if (t.isEmpty) return;
                  await ref.read(logQueueProvider.notifier).addText(t);
                  if (context.mounted) {
                    Navigator.of(context)
                      ..pop()
                      ..pop();
                  }
                },
                child: const Text(
                  '[Guardar text_log]',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.cyan,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  setState(() => _tab = 0);
                },
                child: const Text(
                  'Mis comidas >',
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
}
