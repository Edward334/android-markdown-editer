import 'package:flutter/material.dart';

ThemeData buildAppTheme({
  required Brightness brightness,
  ColorScheme? dynamicScheme,
}) {
  final baseScheme =
      dynamicScheme ??
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF3F6F5C),
        brightness: brightness,
      );

  final theme = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: baseScheme,
    scaffoldBackgroundColor: baseScheme.surface,
  );

  return theme.copyWith(
    appBarTheme: theme.appBarTheme.copyWith(
      centerTitle: false,
      scrolledUnderElevation: 0,
      backgroundColor: baseScheme.surface,
      foregroundColor: baseScheme.onSurface,
    ),
    cardTheme: theme.cardTheme.copyWith(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: baseScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: baseScheme.surfaceContainerHighest.withValues(alpha: 0.45),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide(color: baseScheme.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 18,
      ),
    ),
    snackBarTheme: theme.snackBarTheme.copyWith(
      behavior: SnackBarBehavior.floating,
    ),
  );
}
