import 'package:flutter/material.dart';

import '../controllers/settings_controller.dart';
import '../models/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/linggaling_logo.dart';
import '../widgets/segmented_pill.dart';

/// Appearance, text size, motion and about (design bible, Settings).
class SettingsScreen extends StatelessWidget {
  final SettingsController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final settings = controller.settings;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _SettingsCard(
                      title: 'Appearance',
                      child: SegmentedPill<ThemeMode>(
                        options: const <(ThemeMode, String)>[
                          (ThemeMode.system, 'System'),
                          (ThemeMode.light, 'Light'),
                          (ThemeMode.dark, 'Dark'),
                        ],
                        selected: settings.themeMode,
                        onChanged: controller.setThemeMode,
                      ),
                    ),
                    _SettingsCard(
                      title: 'Text size',
                      child: SegmentedPill<int>(
                        options: const <(int, String)>[
                          (100, '100%'),
                          (125, '125%'),
                          (150, '150%'),
                          (200, '200%'),
                        ],
                        selected: (settings.textScale * 100).round(),
                        onChanged: (value) =>
                            controller.setTextScale(value / 100),
                      ),
                    ),
                    _SettingsCard(
                      title: 'Automaton view',
                      child: SegmentedPill<TraceStyle>(
                        options: const <(TraceStyle, String)>[
                          (TraceStyle.standard, 'Standard'),
                          (TraceStyle.train, 'Train station'),
                        ],
                        selected: settings.traceStyle,
                        onChanged: controller.setTraceStyle,
                      ),
                    ),
                    _SettingsCard(
                      title: 'Notebook',
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Show recent inputs',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                          Switch(
                            value: settings.showNotebook,
                            onChanged: controller.setShowNotebook,
                          ),
                        ],
                      ),
                    ),
                    _SettingsCard(
                      title: 'Reduce motion',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  'Reduce motion',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                              Switch(
                                value: settings.reduceMotion,
                                onChanged: controller.setReduceMotion,
                              ),
                            ],
                          ),
                          Text(
                            'Turn on to remove the gentle animations. The app '
                            'also follows the system setting.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const _AboutCard(),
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

class _SettingsCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SettingsCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: surfaceDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: surfaceDecoration(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LingGalingLogo(size: 48, onDark: dark),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'LingGaling v1.0 draft',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Works offline. Inputs stay on your device.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  'Not a diagnosis.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
