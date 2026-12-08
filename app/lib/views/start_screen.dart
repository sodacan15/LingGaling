import 'package:flutter/material.dart';

import '../controllers/settings_controller.dart';
import '../controllers/translate_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/linggaling_logo.dart';
import 'settings_screen.dart';
import 'translate_screen.dart';

/// First screen: the mark, the name and a Start button (design bible).
class StartScreen extends StatefulWidget {
  final SettingsController settings;
  final TranslateController translate;

  const StartScreen({
    super.key,
    required this.settings,
    required this.translate,
  });

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _launch;

  @override
  void initState() {
    super.initState();
    _launch = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduce motion: instant change, no movement.
    if (MediaQuery.disableAnimationsOf(context) && _launch.value < 1) {
      _launch.value = 1;
    }
  }

  @override
  void dispose() {
    _launch.dispose();
    super.dispose();
  }

  void _openTranslator() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TranslateScreen(
          controller: widget.translate,
          settings: widget.settings,
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: widget.settings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  tooltip: 'Settings',
                  onPressed: _openSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: AnimatedBuilder(
                    animation: _launch,
                    builder: (context, _) {
                      final logo = CurvedAnimation(
                        parent: _launch,
                        curve:
                            const Interval(0, 0.65, curve: Curves.easeOutCubic),
                      ).value;
                      final name = CurvedAnimation(
                        parent: _launch,
                        curve: const Interval(0.55, 0.85,
                            curve: Curves.easeOutCubic),
                      ).value;
                      final action = CurvedAnimation(
                        parent: _launch,
                        curve:
                            const Interval(0.7, 1, curve: Curves.easeOutCubic),
                      ).value;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          LingGalingLogo(
                            size: 108,
                            progress: logo,
                            onDark: dark,
                          ),
                          const SizedBox(height: 28),
                          Opacity(
                            opacity: name,
                            child: Column(
                              children: <Widget>[
                                Text(
                                  'LingGaling',
                                  style: text.headlineMedium?.copyWith(
                                    fontFamily: 'SourceSerif4',
                                    fontWeight: FontWeight.w600,
                                    color: colors.text,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Ilocano to medical terms',
                                  style: text.bodyMedium?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text('v1.0 draft', style: text.bodySmall),
                              ],
                            ),
                          ),
                          const SizedBox(height: 44),
                          Opacity(
                            opacity: action,
                            child: Transform.translate(
                              offset: Offset(0, 16 * (1 - action)),
                              child: Column(
                                children: <Widget>[
                                  SizedBox(
                                    width: 300,
                                    height: 56,
                                    child: _StartButton(
                                        onPressed: _openTranslator),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Works offline. Inputs stay on your device.',
                                    textAlign: TextAlign.center,
                                    style: text.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _StartButton({required this.onPressed});

  @override
  State<_StartButton> createState() => _StartButtonState();
}

class _StartButtonState extends State<_StartButton> {
  var _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 100),
        child: FilledButton(
          onPressed: widget.onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.bg,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text('Start'),
        ),
      ),
    );
  }
}
