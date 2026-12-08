import 'package:flutter/material.dart';

/// User preferences from the design bible's Settings screen.
class AppSettings {
  final ThemeMode themeMode;
  final double textScale;
  final bool reduceMotion;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.textScale = 1,
    this.reduceMotion = false,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? textScale,
    bool? reduceMotion,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        textScale: textScale ?? this.textScale,
        reduceMotion: reduceMotion ?? this.reduceMotion,
      );
}
