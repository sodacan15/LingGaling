import 'package:flutter/material.dart';

import '../controllers/settings_controller.dart';
import '../models/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/about_text.dart';
import '../widgets/segmented_pill.dart';

/// Appearance, text size, motion, automaton view and about
/// (design bible, Settings).
class SettingsScreen extends StatelessWidget {
  final SettingsController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final settings = controller.settings;
          final textTheme = Theme.of(context).textTheme;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Settings', style: textTheme.titleLarge),
                    const SizedBox(height: 20),
                    _Label('Appearance'),
                    const SizedBox(height: 8),
                    SegmentedPill<ThemeMode>(
                      options: const <(ThemeMode, String)>[
                        (ThemeMode.system, 'System'),
                        (ThemeMode.light, 'Light'),
                        (ThemeMode.dark, 'Dark'),
                      ],
                      selected: settings.themeMode,
                      onChanged: controller.setThemeMode,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        Expanded(child: _Label('Text size')),
                        Text(
                          '${(settings.textScale * 100).round()}%',
                          style: textTheme.labelLarge,
                        ),
                      ],
                    ),
                    Slider(
                      value: settings.textScale,
                      min: 1,
                      max: 2,
                      divisions: 4,
                      label: '${(settings.textScale * 100).round()}%',
                      onChanged: controller.setTextScale,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Reduce motion',
                            style: textTheme.bodyLarge,
                          ),
                        ),
                        Switch(
                          value: settings.reduceMotion,
                          onChanged: controller.setReduceMotion,
                        ),
                      ],
                    ),
                    Text(
                      'Follows the system setting. Turn it on to remove the '
                      'gentle animations.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    _Label('Automaton view'),
                    const SizedBox(height: 8),
                    SegmentedPill<TraceStyle>(
                      options: const <(TraceStyle, String)>[
                        (TraceStyle.standard, 'Standard'),
                        (TraceStyle.train, 'Train station'),
                      ],
                      selected: settings.traceStyle,
                      onChanged: controller.setTraceStyle,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        Expanded(child: _Label('Notebook')),
                        Switch(
                          value: settings.showNotebook,
                          onChanged: controller.setShowNotebook,
                        ),
                      ],
                    ),
                    Text(
                      'Show the recent inputs under the result.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 24),
                    Divider(color: colors.outline.withValues(alpha: 0.3)),
                    const SizedBox(height: 12),
                    Text(
                      'LingGaling v1.0 draft. Works offline. Not a diagnosis.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    const AboutText(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .labelLarge
          ?.copyWith(color: colors.textMuted),
    );
  }
}
