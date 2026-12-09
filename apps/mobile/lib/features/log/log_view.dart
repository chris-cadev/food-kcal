import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/terminal_tokens.dart';
import '../../core/photo/photo_capture.dart';
import '../../core/voice/voice_mic.dart';
import '../../l10n/app_strings.dart';
import 'ingredient_modal.dart';
import 'log_queue.dart';

/// Register view: Foto / Texto tabs + queue (spec log-flows 2.2).
class LogView extends ConsumerStatefulWidget {
  const LogView({super.key});
  @override
  ConsumerState<LogView> createState() => _LogViewState();
}

class _LogViewState extends ConsumerState<LogView> {
  bool _foto = true;
  final _q = TextEditingController(text: 'morrón');
  final _quick = TextEditingController(text: 'Arroz con pollo 250g');
  bool _saved = false;

  @override
  void dispose() {
    _q.dispose();
    _quick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final queue = ref.watch(logQueueProvider);
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        const TermPanel2('LOG_CAPTURE — offline-first'),
        const SizedBox(height: 8),
        Row(
          children: [
            _tab('FOTO', _foto, () => setState(() => _foto = true)),
            _tab('TEXTO + MIC', !_foto, () => setState(() => _foto = false)),
          ],
        ),
        const SizedBox(height: 8),
        if (_foto)
          Column(
            children: [
              GestureDetector(
                onTap: () async {
                  final path = await PhotoCapture.pickGallery();
                  if (path != null && context.mounted) {
                    await ref
                        .read(logQueueProvider.notifier)
                        .addPhoto(path);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    border:
                        Border.fromBorderSide(TerminalTokens.borderSide),
                  ),
                  child: const Text('[CAM] GALERÍA → COLA',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'monospace',
                          color: TerminalTokens.cyan)),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final path = await PhotoCapture.takePhoto();
                  if (path != null && context.mounted) {
                    await ref
                        .read(logQueueProvider.notifier)
                        .addPhoto(path);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    border:
                        Border.fromBorderSide(TerminalTokens.borderSide),
                  ),
                  child: const Text('[CAM] FOTO → COLA',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'monospace',
                          color: TerminalTokens.cyan)),
                ),
              ),
            ],
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _q,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: const InputDecoration(
                      hintText: 'Buscar alimento… ej morrón',
                      hintStyle: TextStyle(fontFamily: 'monospace')),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  final t = await VoiceMic.transcribeOnce();
                  if (!context.mounted) return;
                  if (t == null || t.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(AppStrings.micUnavailable)));
                  } else {
                    setState(() => _quick.text = t);
                  }
                },
                child: const Text('[MIC]',
                    style: TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.cyan)),
              ),
            ],
          ),
          Row(
            children: [
              _tab('RECENTS', !_saved, () => setState(() => _saved = false)),
              _tab('SAVED', _saved, () => setState(() => _saved = true)),
            ],
          ),
          if (!_saved)
            for (final r in ['Morrón rojo 31kcal', 'Cebolla 4kcal'])
              ListTile(
                dense: true,
                title: Text(r,
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.text,
                        fontSize: 12)),
                trailing: const Text('[+]',
                    style: TextStyle(
                        fontFamily: 'monospace',
                        color: TerminalTokens.cyan)),
                onTap: () => showModalBottomSheet(
                  context: context,
                  backgroundColor: TerminalTokens.panel,
                  builder: (_) =>
                      IngredientModal(name: r.split(' ').first),
                ),
              )
          else
            const Text('SAVED vacío en v0 — guarda favoritos.',
                style: TextStyle(
                    fontFamily: 'monospace',
                    color: TerminalTokens.dim,
                    fontSize: 12)),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _quick,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: const InputDecoration(
                      hintText: 'Ej arroz con pollo 250g',
                      hintStyle: TextStyle(fontFamily: 'monospace')),
                ),
              ),
              GestureDetector(
                onTap: () {
                  final t = _quick.text.trim();
                  if (t.isEmpty) return;
                  ref.read(logQueueProvider.notifier).addText(t);
                  _quick.clear();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 8),
                  color: TerminalTokens.cyan,
                  child: const Text('[ADD]',
                      style: TextStyle(
                          fontFamily: 'monospace', color: Colors.black)),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        const Text('COLA — pending / enriched',
            style: TextStyle(
                fontFamily: 'monospace',
                color: TerminalTokens.dim,
                fontSize: 12)),
        queue.when(
          loading: () => const Text('loading_',
              style: TextStyle(fontFamily: 'monospace')),
          error: (e, _) => Text('ERR $e',
              style: const TextStyle(
                  fontFamily: 'monospace',
                  color: TerminalTokens.magenta)),
          data: (logs) => Column(
            children: [
              for (final l in logs)
                Text(
                  '${l.content ?? l.photoPath ?? l.kind} ${l.kcal ?? 0}kcal [${l.status}]',
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: TerminalTokens.text,
                      fontSize: 12),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tab(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
                color: active
                    ? TerminalTokens.cyan
                    : TerminalTokens.border),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontFamily: 'monospace',
                  color: active
                      ? TerminalTokens.cyan
                      : TerminalTokens.dim,
                  fontSize: 12)),
        ),
      ),
    );
  }
}

class TermPanel2 extends StatelessWidget {
  final String text;
  const TermPanel2(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: TerminalTokens.panel,
        border: Border.fromBorderSide(TerminalTokens.borderSide),
      ),
      child: Text(text,
          style: const TextStyle(
              fontFamily: 'monospace', color: TerminalTokens.cyan)),
    );
  }
}
