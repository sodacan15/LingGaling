import 'package:flutter/material.dart';

import '../data/settings_store.dart';
import '../models/app_settings.dart';

/// Holds the user's settings and persists every change.
class SettingsController extends ChangeNotifier {
  final SettingsStore store;

  AppSettings _settings;

  SettingsController(this.store, [this._settings = const AppSettings()]);

  AppSettings get settings => _settings;

  Future<void> load() async {
    _settings = await store.load();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) =>
      _update(_settings.copyWith(themeMode: mode));

  void setTextScale(double scale) =>
      _update(_settings.copyWith(textScale: scale));

  void setReduceMotion(bool reduce) =>
      _update(_settings.copyWith(reduceMotion: reduce));

  void setTraceStyle(TraceStyle style) =>
      _update(_settings.copyWith(traceStyle: style));

  void setShowNotebook(bool show) =>
      _update(_settings.copyWith(showNotebook: show));

  void _update(AppSettings settings) {
    _settings = settings;
    store.save(settings);
    notifyListeners();
  }
}
