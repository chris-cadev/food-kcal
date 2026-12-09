import 'package:flutter/material.dart';
import '../theme/terminal_tokens.dart';

/// Squared panel with 1px border, radius 0 (spec terminal-theme).
class TermPanel extends StatelessWidget {
  final Widget child;
  final bool glow;
  final EdgeInsets padding;
  const TermPanel({
    super.key,
    required this.child,
    this.glow = false,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: TerminalTokens.panelDeco(glow: glow),
      padding: padding,
      child: child,
    );
  }
}

/// Block progress bar: [████--] n/m in mono.
class TermBar extends StatelessWidget {
  final int current;
  final int total;
  final Color fill;
  const TermBar({
    super.key,
    required this.current,
    required this.total,
    this.fill = TerminalTokens.cyan,
  });

  @override
  Widget build(BuildContext context) {
    final filled = total == 0 ? 0 : ((current / total) * 8).round().clamp(0, 8);
    final blocks = '█' * filled + '-' * (8 - filled);
    return Text(
      '[$blocks] $current/$total',
      style: TerminalTokens.mono.copyWith(color: fill, fontSize: 13),
    );
  }
}

/// HP with 6 squared blocks, no emojis. Accessible label HP n/6.
class HpBlocks extends StatelessWidget {
  final int value;
  const HpBlocks({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0, 6);
    return Semantics(
      label: 'HP $v/6',
      excludeSemantics: true,
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 6; i++)
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.only(right: 3),
              decoration: BoxDecoration(
                color: i < v ? TerminalTokens.cyan : Colors.transparent,
                border: Border.all(
                  color: i < v ? TerminalTokens.cyan : TerminalTokens.border,
                  width: 1,
                ),
              ),
            ),
          const SizedBox(width: 6),
          Text(
            'HP $v/6',
            style: TerminalTokens.mono.copyWith(
              color: TerminalTokens.text,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom command bar: [HOY][RETOS][STATS] [+].
class TermCommandBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const TermCommandBar({super.key, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const labels = ['HOY', 'RETOS', 'STATS', '_GOALS'];
    return Container(
      color: TerminalTokens.panel,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                label: '[${labels[i]}]',
                excludeSemantics: true,
                container: true,
                button: true,
                child: GestureDetector(
                  onTap: () => onTap(i),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: i == index
                          ? const Color(0xFF16202A)
                          : Colors.transparent,
                      border: Border.all(
                        color: i == index
                            ? TerminalTokens.cyan
                            : TerminalTokens.border,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '[${labels[i]}]',
                      textAlign: TextAlign.center,
                      style: TerminalTokens.mono.copyWith(
                        color: i == index
                            ? TerminalTokens.cyan
                            : TerminalTokens.dim,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          GestureDetector(
            onTap: () => onTap(99),
            child: Semantics(
              label: '[+]',
              excludeSemantics: true,
              container: true,
              button: true,
              child: Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  color: TerminalTokens.cyan,
                  boxShadow: [
                    BoxShadow(color: Color(0x5500F0FF), blurRadius: 8),
                  ],
                ),
                child: const Text(
                  '[+]',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
