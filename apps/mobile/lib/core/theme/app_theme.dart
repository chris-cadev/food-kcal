import 'package:flutter/material.dart';

import 'terminal_tokens.dart';

/// Centralized theme following Material 3 Expressive.
class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: TerminalTokens.bg,
      colorScheme: const ColorScheme.dark(
        primary: TerminalTokens.cyan,
        surface: TerminalTokens.panel,
        onSurface: TerminalTokens.text,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: TerminalTokens.panel,
        foregroundColor: TerminalTokens.text,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: TerminalTokens.panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: TerminalTokens.panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(fontFamily: 'monospace'),
      ),
    );
  }
}
