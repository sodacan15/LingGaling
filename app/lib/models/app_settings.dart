import 'package:flutter/material.dart';

/// How the automaton trace is drawn in the How it works tab.
enum TraceStyle { standard, train }

/// User preferences from the design bible's Settings screen.
class AppSettings {
  final ThemeMode themeMode;
  final double textScale;
  final bool reduceMotion;
  final TraceStyle traceStyle;
  final bool showNotebook;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.textScale = 1,
    this.reduceMotion = false,
    this.traceStyle = TraceStyle.standard,
    this.showNotebook = true,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? textScale,
    bool? reduceMotion,
    TraceStyle? traceStyle,
    bool? showNotebook,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        textScale: textScale ?? this.textScale,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        traceStyle: traceStyle ?? this.traceStyle,
        showNotebook: showNotebook ?? this.showNotebook,
      );
}
