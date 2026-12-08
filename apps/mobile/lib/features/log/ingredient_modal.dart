import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/terminal_tokens.dart';
import '../../l10n/app_strings.dart';
import 'log_queue.dart';

/// Ingredient modal in Spanish: unit, stepper, scaled macros, bookmark.
class IngredientModal extends ConsumerStatefulWidget {
  const IngredientModal({super.key, required this.name});

  final String name;

  @override
  ConsumerState<IngredientModal> createState() => _IngredientModalState();
}

class _IngredientModalState extends ConsumerState<IngredientModal> {
  String _unit = 'piezas';
  int _amount = 1;
  bool _saved = false;

  int get _kcal => 350 * _amount;
  int get _carbs => 30 * _amount;
  int get _fat => 12 * _amount;
  int get _protein => 25 * _amount;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                    child: Text(widget.name,
                        style: Theme.of(context).textTheme.titleLarge)),
                IconButton(
                  tooltip: 'Guardar en favoritas',
                  icon: Icon(
                      _saved ? Icons.bookmark : Icons.bookmark_border,
                      color: TerminalTokens.amber),
                  onPressed: () => setState(() => _saved = !_saved),
                ),
              ],
            ),
            Text('$_kcal kcal — C $_carbs / G $_fat / P $_protein'),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: 'piezas', label: Text(AppStrings.pieces)),
                ButtonSegment(
                    value: 'gramos', label: Text(AppStrings.grams)),
              ],
              selected: {_unit},
              onSelectionChanged: (s) => setState(() => _unit = s.first),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Text('[-]',
                      style: TextStyle(fontFamily: 'monospace')),
                  onPressed: () =>
                      setState(() => _amount = (_amount - 1).clamp(1, 99)),
                ),
                Text('$_amount'),
                IconButton(
                  icon: const Text('[+]',
                      style: TextStyle(fontFamily: 'monospace')),
                  onPressed: () =>
                      setState(() => _amount = (_amount + 1).clamp(1, 99)),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(logQueueProvider.notifier).addFood(
                      widget.name,
                      _unit,
                      _amount,
                      kcal: _kcal,
                      carbs: _carbs,
                      fat: _fat,
                      protein: _protein,
                    );
                if (context.mounted) {
                  Navigator.of(context)
                    ..pop()
                    ..pop();
                }
              },
              child: const Text(AppStrings.add),
            ),
          ],
        ),
      ),
    );
  }
}
