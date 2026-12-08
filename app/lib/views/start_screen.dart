import 'package:flutter/material.dart';

import '../controllers/settings_controller.dart';
import '../controllers/translate_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/linggaling_logo.dart';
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
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) =>
            TranslateScreen(
              controller: widget.translate,
              settings: widget.settings,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(opacity: curve, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[colors.bg, colors.surface],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final topPadding = constraints.maxHeight > 700 ? 96.0 : 32.0;
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24, topPadding, 24, 32),
                      child: AnimatedBuilder(
                        animation: _launch,
                        builder: (context, _) {
                          final logoProgress = CurvedAnimation(
                            parent: _launch,
                            curve: const Interval(
                              0,
                              0.8,
                              curve: Curves.easeOutCubic,
                            ),
                          ).value;
                          final nameProgress = CurvedAnimation(
                            parent: _launch,
                            curve: const Interval(
                              0.5,
                              0.8,
                              curve: Curves.easeOutCubic,
                            ),
                          ).value;
                          final actionProgress = CurvedAnimation(
                            parent: _launch,
                            curve: const Interval(
                              0.7,
                              1,
                              curve: Curves.easeOutCubic,
                            ),
                          ).value;

                          final logo = LingGalingLogo(
                            size: 120,
                            progress: logoProgress,
                            onDark: dark,
                          );

                          return Column(
                            children: <Widget>[
                              Column(
                                children: <Widget>[
                                  reduceMotion
                                      ? logo
                                      : Hero(tag: 'app-logo', child: logo),
                                  const SizedBox(height: 16),
                                  Opacity(
                                    opacity: nameProgress,
                                    child: Column(
                                      children: <Widget>[
                                        Text(
                                          'LingGaling',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: 'SourceSerif4',
                                            fontSize: 40,
                                            height: 48 / 40,
                                            fontWeight: FontWeight.w600,
                                            color: colors.text,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Container(
                                          width: 120,
                                          height: 2,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: <Color>[
                                                Colors.transparent,
                                                colors.primary,
                                                Colors.transparent,
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Ilocano to medical terms',
                                          style: textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'v1.0 draft',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Opacity(
                                opacity: actionProgress,
                                child: Transform.translate(
                                  offset: Offset(0, 20 * (1 - actionProgress)),
                                  child: Column(
                                    children: <Widget>[
                                      SizedBox(
                                        width: double.infinity,
                                        height: 56,
                                        child: _StartButton(
                                          onPressed: _openTranslator,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Works offline. Inputs stay on your '
                                        'device.',
                                        textAlign: TextAlign.center,
                                        style: textTheme.bodySmall,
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
              );
            },
          ),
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
