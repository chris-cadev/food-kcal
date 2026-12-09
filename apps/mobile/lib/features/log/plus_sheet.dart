import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/terminal_tokens.dart';
import '../../core/photo/photo_capture.dart';
import 'log_queue.dart';
import 'workout_sheets.dart';

/// Plus sheet S104: FOTO / TEXTO / AGUA / PESO / ENTRENO.
class PlusSheet extends ConsumerWidget {
  final VoidCallback onOpenLogView;
  const PlusSheet({super.key, required this.onOpenLogView});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget btn(String label, VoidCallback onTap, {bool primary = false}) {
      return GestureDetector(
        onTap: onTap,
        child: Semantics(
          label: label,
          button: true,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: primary
                ? const BoxDecoration(
                    color: TerminalTokens.cyan,
                    boxShadow: [
                      BoxShadow(color: Color(0x5500F0F0), blurRadius: 8)
                    ],
                  )
                : const BoxDecoration(
                    border:
                        Border.fromBorderSide(TerminalTokens.borderSide),
                  ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'monospace',
                color: primary ? Colors.black : TerminalTokens.text,
                fontWeight: primary ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '> NUEVO_REGISTRO_',
              style: TextStyle(
                  fontFamily: 'monospace', color: TerminalTokens.cyan),
            ),
            const SizedBox(height: 8),
            btn('[CAM] FOTO', () async {
              final path = await PhotoCapture.takePhoto();
              if (path == null) return;
              await ref
                  .read(logQueueProvider.notifier)
                  .addPhoto(path);
              if (context.mounted) Navigator.of(context).pop();
            }, primary: true),
            const SizedBox(height: 8),
            btn('[TXT] TEXTO', () {
              Navigator.of(context).pop();
              onOpenLogView();
            }),
            const SizedBox(height: 8),
            btn('AGUA', () {
              Navigator.of(context).pop();
              showModalBottomSheet(
                context: context,
                backgroundColor: TerminalTokens.panel,
                builder: (_) => const WaterSheet(),
              );
            }),
            const SizedBox(height: 8),
            btn('PESO', () {
              Navigator.of(context).pop();
              showModalBottomSheet(
                context: context,
                backgroundColor: TerminalTokens.panel,
                builder: (_) => const WeightSheet(),
              );
            }),
            const SizedBox(height: 8),
            btn('ENTRENO ›', () {
              Navigator.of(context).pop();
              showModalBottomSheet(
                context: context,
                backgroundColor: TerminalTokens.panel,
                isScrollControlled: true,
                builder: (_) => const WorkoutSearchSheet(),
              );
            }),
            const SizedBox(height: 8),
            btn('[CERRAR]', () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}

/// Water sheet S20: presets +250/+500.
class WaterSheet extends ConsumerWidget {
  const WaterSheet({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Log agua — sheet S20',
                style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.text)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final ml in [250, 500])
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        await ref
                            .read(logQueueProvider.notifier)
                            .addWater(ml);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        decoration: const BoxDecoration(
                          border: Border.fromBorderSide(
                              TerminalTokens.borderSide),
                        ),
                        child: Text(
                          '+$ml',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontFamily: 'monospace',
                              color: TerminalTokens.cyan),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: const Text('[CERRAR]',
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.cyan)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Weight sheet: kg input with comma support.
class WeightSheet extends ConsumerStatefulWidget {
  const WeightSheet({super.key});
  @override
  ConsumerState<WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends ConsumerState<WeightSheet> {
  final _ctrl = TextEditingController(text: '72,4');
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Log peso',
                style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.text)),
            const SizedBox(height: 8),
            TextField(
              controller: _ctrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontFamily: 'monospace'),
              decoration: const InputDecoration(
                  hintText: 'Ej 72,4',
                  hintStyle: TextStyle(fontFamily: 'monospace')),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final v = double.tryParse(
                        _ctrl.text.trim().replaceAll(',', '.')) ??
                    0;
                if (v <= 0) return;
                await ref.read(logQueueProvider.notifier).addWeight(v);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                color: TerminalTokens.cyan,
                child: const Text('[GUARDAR]',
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
