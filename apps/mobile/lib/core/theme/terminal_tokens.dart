import 'package:flutter/material.dart';

/// Terminal squared neon tokens (spec terminal-theme).
/// All panels radius 0, 1px borders, dark bg, mono for numbers.
class TerminalTokens {
  static const bg = Color(0xFF0A0E14);
  static const panel = Color(0xFF0E141B);
  static const border = Color(0xFF1E2A32);
  static const text = Color(0xFFE6EDF3);
  static const dim = Color(0xFFA9B6C2);
  static const cyan = Color(0xFF00F0FF);
  static const magenta = Color(0xFFFF003C);
  static const lime = Color(0xFF33FF66);
  static const amber = Color(0xFFFFB000);
  static const empty = Color(0xFF1E2A32);

  static const mono = TextStyle(fontFamily: 'monospace', letterSpacing: 0.5);
  static const borderSide = BorderSide(color: border, width: 1);

  static BoxDecoration panelDeco({bool glow = false}) => BoxDecoration(
        color: panel,
        border: Border.all(color: border, width: 1),
        boxShadow: glow
            ? [
                const BoxShadow(
                    color: Color(0x3300F0FF),
                    blurRadius: 8,
                    spreadRadius: 0)
              ]
            : null,
      );
}

/// Calculates HP blocks: 4 meals in target + water ok + kcal in range = 6.
/// Pure function for unit testing (spec daily-hud).
int calcHp(
    {required int mealsOnTarget,
    required bool waterOk,
    required bool kcalInRange}) {
  final m = mealsOnTarget.clamp(0, 4);
  return (m + (waterOk ? 1 : 0) + (kcalInRange ? 1 : 0)).clamp(0, 6);
}
