import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

/// Where the user's preferences are kept.
abstract class SettingsStore {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

/// Store for tests.
class InMemorySettingsStore implements SettingsStore {
  AppSettings settings = const AppSettings();

  @override
  Future<AppSettings> load() async => settings;

  @override
  Future<void> save(AppSettings settings) async {
    this.settings = settings;
  }
}

/// Persists the settings with shared_preferences.
class SharedPreferencesSettingsStore implements SettingsStore {
  static const String _theme = 'settings_theme_mode';
  static const String _textScale = 'settings_text_scale';
  static const String _reduceMotion = 'settings_reduce_motion';
  static const String _traceStyle = 'settings_trace_style';
  static const String _notebook = 'settings_show_notebook';

  @override
  Future<AppSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    final theme = switch (preferences.getString(_theme)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return AppSettings(
      themeMode: theme,
      textScale: preferences.getDouble(_textScale) ?? 1,
      reduceMotion: preferences.getBool(_reduceMotion) ?? false,
      traceStyle: preferences.getString(_traceStyle) == 'train'
          ? TraceStyle.train
          : TraceStyle.standard,
      showNotebook: preferences.getBool(_notebook) ?? true,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
        _theme,
        switch (settings.themeMode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        });
    await preferences.setDouble(_textScale, settings.textScale);
    await preferences.setBool(_reduceMotion, settings.reduceMotion);
    await preferences.setString(
      _traceStyle,
      settings.traceStyle == TraceStyle.train ? 'train' : 'standard',
    );
    await preferences.setBool(_notebook, settings.showNotebook);
  }
}
