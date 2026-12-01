import 'package:flutter/material.dart';

class AppTheme {
  static const verde = Color(0xFF006B2E);
  static const vermelho = Color(0xFFD71920);
  static const fundo = Color(0xFFF7F9F5);
  static const texto = Color(0xFF202B24);

  static ThemeData forBrightness(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(seedColor: verde, brightness: brightness).copyWith(
          primary: dark ? const Color(0xFF83DB9B) : verde,
          onPrimary: dark ? const Color(0xFF003916) : Colors.white,
          secondary: dark ? const Color(0xFFFFB3B0) : vermelho,
          onSecondary: dark ? const Color(0xFF680009) : Colors.white,
          secondaryContainer: dark
              ? const Color(0xFF82171D)
              : const Color(0xFFFFDAD8),
          onSecondaryContainer: dark
              ? const Color(0xFFFFDAD8)
              : const Color(0xFF680009),
          error: dark ? const Color(0xFFFFB3B0) : vermelho,
          onError: dark ? const Color(0xFF680009) : Colors.white,
          surface: dark ? const Color(0xFF121A15) : fundo,
          onSurface: dark ? const Color(0xFFE1E9E0) : texto,
          onSurfaceVariant: dark
              ? const Color(0xFFBCCABD)
              : const Color(0xFF4D5C51),
          surfaceContainerLow: dark ? const Color(0xFF1A231C) : Colors.white,
          surfaceContainer: dark
              ? const Color(0xFF202B24)
              : const Color(0xFFEEF3EB),
          surfaceContainerHigh: dark
              ? const Color(0xFF29352C)
              : const Color(0xFFE6EDE3),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(
            color: dark ? const Color(0xFFC4C4C4) : const Color(0xFF424242),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
