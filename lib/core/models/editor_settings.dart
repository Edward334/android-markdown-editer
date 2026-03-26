import 'package:flutter/material.dart';

enum AppThemeMode {
  system('跟随系统', ThemeMode.system),
  light('浅色', ThemeMode.light),
  dark('深色', ThemeMode.dark);

  const AppThemeMode(this.label, this.materialMode);

  final String label;
  final ThemeMode materialMode;
}

class EditorSettings {
  const EditorSettings({
    this.fontSize = 16,
    this.lineHeight = 1.6,
    this.wrapText = true,
    this.themeMode = AppThemeMode.system,
  });

  final double fontSize;
  final double lineHeight;
  final bool wrapText;
  final AppThemeMode themeMode;

  EditorSettings copyWith({
    double? fontSize,
    double? lineHeight,
    bool? wrapText,
    AppThemeMode? themeMode,
  }) {
    return EditorSettings(
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      wrapText: wrapText ?? this.wrapText,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, Object> toJson() {
    return {
      'fontSize': fontSize,
      'lineHeight': lineHeight,
      'wrapText': wrapText,
      'themeMode': themeMode.name,
    };
  }

  factory EditorSettings.fromJson(Map<String, Object?> json) {
    return EditorSettings(
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 16,
      lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.6,
      wrapText: json['wrapText'] as bool? ?? true,
      themeMode: AppThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => AppThemeMode.system,
      ),
    );
  }
}
