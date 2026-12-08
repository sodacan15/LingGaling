import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

import '../controllers/settings_controller.dart';
import '../controllers/translate_controller.dart';
import '../models/app_settings.dart';
import '../models/history_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/about_text.dart';
import '../widgets/linggaling_logo.dart';
import '../widgets/pill_chip.dart';
import '../widgets/segmented_pill.dart';
import 'automata_map_screen.dart';
import 'how_it_works_view.dart';
import 'settings_screen.dart';

/// The main screen: result, input and actions, plus a drawer and the
/// How it works mode (design bible, "Main result" and "How it works").
class TranslateScreen extends StatefulWidget {
  final TranslateController controller;
  final SettingsController? settings;

  const TranslateScreen({super.key, required this.controller, this.settings});

  @override
  State<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends State<TranslateScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  var _tab = 0; // 0 = Result, 1 = How it works

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _translate() => widget.controller.translate(_input.text);

  void _clear() {
    _input.clear();
    widget.controller.clear();
  }

  void _openSettings() {
    final settings = widget.settings;
    if (settings == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: settings),
      ),
    );
  }

  void _openAutomata() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AutomataMapScreen(lexicon: widget.controller.lexicon),
      ),
    );
  }

  void _openNotebook() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _openAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'LingGaling',
      applicationVersion: 'v1.0 draft',
      applicationIcon: LingGalingLogo(
        size: 40,
        onDark: Theme.of(context).brightness == Brightness.dark,
      ),
      children: <Widget>[
        const AboutText(),
        const SizedBox(height: 8),
        const Text(
          'Works offline. Inputs stay on your device. Not a diagnosis.',
        ),
      ],
    );
  }

  void _closeDrawer() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final appSettings = widget.settings?.settings;
    final trainMode = appSettings?.traceStyle == TraceStyle.train;
    final showNotebook = appSettings?.showNotebook ?? true;

    return Scaffold(
      drawer: _AppDrawer(
        onAutomata: () {
          _closeDrawer();
          _openAutomata();
        },
        onNotebook: () {
          _closeDrawer();
          _openNotebook();
        },
        onSettings: widget.settings == null
            ? null
            : () {
                _closeDrawer();
                _openSettings();
              },
        onAbout: () {
          _closeDrawer();
          _openAbout();
        },
        onBack: () => Navigator.of(context).popUntil((route) => route.isFirst),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            const _Header(),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(
                      children: <Widget>[
                        if (_tab == 1) ...<Widget>[
                          SegmentedPill<int>(
                            options: const <(int, String)>[
                              (0, 'Result'),
                              (1, 'How it works'),
                            ],
                            selected: _tab,
                            onChanged: (value) => setState(() => _tab = value),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Expanded(
                          child: AnimatedBuilder(
                            animation: widget.controller,
                            builder: (context, _) {
                              if (_tab == 0) {
                                return _ResultArea(
                                  controller: widget.controller,
                                  scrollController: _scroll,
                                  showNotebook: showNotebook,
                                  onSelect: (entry) {
                                    _input.text = entry.input;
                                    widget.controller.reuse(entry);
                                  },
                                );
                              }
                              final trace = widget.controller.trace;
                              if (trace == null) {
                                return Align(
                                  alignment: Alignment.topCenter,
                                  child: Text(
                                    'Translate something first to see the '
                                    'steps.',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                );
                              }
                              return SingleChildScrollView(
                                child: HowItWorksView(
                                  trace: trace,
                                  trainMode: trainMode,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        _InputCard(
                          controller: _input,
                          onSubmitted: (_) => _translate(),
                        ),
                        const SizedBox(height: 12),
                        _ActionRow(
                          onClear: _clear,
                          onHowItWorks: () => setState(() => _tab = 1),
                          onTranslate: _translate,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'For decision support only. Not a diagnosis.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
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

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final logo = const LingGalingLogo(size: 28, onDark: true);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[colors.headerStart, colors.headerEnd],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(
            children: <Widget>[
              Builder(
                builder: (context) => IconButton(
                  tooltip: 'Menu',
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(Icons.menu, color: Colors.white),
                ),
              ),
              reduceMotion ? logo : Hero(tag: 'app-logo', child: logo),
              const SizedBox(width: 8),
              const Text(
                'LingGaling',
                style: TextStyle(
                  fontSize: 20,
                  height: 28 / 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  final VoidCallback onAutomata;
  final VoidCallback onNotebook;
  final VoidCallback? onSettings;
  final VoidCallback onAbout;
  final VoidCallback onBack;

  const _AppDrawer({
    required this.onAutomata,
    required this.onNotebook,
    required this.onSettings,
    required this.onAbout,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Drawer(
      backgroundColor: colors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
              child: Row(
                children: <Widget>[
                  LingGalingLogo(
                    size: 26,
                    onDark: Theme.of(context).brightness == Brightness.dark,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'LingGaling',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    ),
                  ),
                ],
              ),
            ),
            _DrawerItem(
              icon: Icons.account_tree_outlined,
              label: 'Automata',
              onTap: onAutomata,
            ),
            _DrawerItem(
              icon: Icons.menu_book_outlined,
              label: 'Notebook',
              onTap: onNotebook,
            ),
            if (onSettings != null)
              _DrawerItem(
                icon: Icons.tune,
                label: 'Settings',
                onTap: onSettings!,
              ),
            _DrawerItem(
              icon: Icons.info_outline,
              label: 'About',
              onTap: onAbout,
            ),
            const Spacer(),
            _DrawerItem(icon: Icons.chevron_left, label: 'Back', onTap: onBack),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 20, color: colors.text),
              const SizedBox(width: 10),
              Text(label, style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultArea extends StatelessWidget {
  final TranslateController controller;
  final ScrollController scrollController;
  final bool showNotebook;
  final ValueChanged<HistoryEntry> onSelect;

  const _ResultArea({
    required this.controller,
    required this.scrollController,
    required this.showNotebook,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final history = controller.history;
        return SingleChildScrollView(
          controller: scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _ResultPanel(result: controller.trace?.result),
              if (showNotebook && history.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                _RecentSection(
                  entries: history,
                  onSelected: onSelect,
                  onClear: controller.clearHistory,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _InputCard extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  const _InputCard({required this.controller, required this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return TextField(
      controller: controller,
      minLines: 1,
      maxLines: 4,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.done,
      style: serifStyle(context, size: 20, weight: FontWeight.w400),
      cursorColor: colors.primary,
      decoration: InputDecoration(
        labelText: 'Ilocano text',
        labelStyle: Theme.of(context).textTheme.labelMedium,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(28)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: colors.outline, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onHowItWorks;
  final VoidCallback onTranslate;

  const _ActionRow({
    required this.onClear,
    required this.onHowItWorks,
    required this.onTranslate,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final outline = OutlinedButton.styleFrom(
      foregroundColor: colors.text,
      side: BorderSide(color: colors.outline, width: 1.5),
      shape: const StadiumBorder(),
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
    );

    return Row(
      children: <Widget>[
        Expanded(
          flex: 3,
          child: OutlinedButton(
            onPressed: onClear,
            style: outline,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.close, size: 16),
                SizedBox(width: 6),
                Text('Clear'),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: OutlinedButton(
            onPressed: onHowItWorks,
            style: outline,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.timeline, size: 16),
                SizedBox(width: 6),
                Flexible(child: Text('How it works')),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: FilledButton(
            onPressed: onTranslate,
            style: FilledButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.bg,
              shape: const StadiumBorder(),
              minimumSize: const Size(0, 52),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Translate'),
          ),
        ),
      ],
    );
  }
}

class _ResultPanel extends StatefulWidget {
  final TranslationResult? result;

  const _ResultPanel({this.result});

  @override
  State<_ResultPanel> createState() => _ResultPanelState();
}

class _ResultPanelState extends State<_ResultPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  var _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(covariant _ResultPanel old) {
    super.didUpdateWidget(old);
    if (old.result != widget.result &&
        widget.result != null &&
        !_reduceMotion) {
      _sweep.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  void _copy(BuildContext context, TranslationResult result) {
    Clipboard.setData(ClipboardData(text: _resultText(result)));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Copied')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final result = widget.result;

    final card = Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 20),
      decoration: surfaceDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Result',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              IconButton(
                tooltip: 'Copy result',
                onPressed: result == null ? null : () => _copy(context, result),
                icon: const Icon(Icons.copy, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 4),
          result == null
              ? Text(
                  'The result will appear here.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: colors.textMuted),
                )
              : switch (result.status) {
                  Status.accepted => _AcceptedBody(result: result),
                  Status.notRecognized => _StatusBody(result: result),
                  Status.error => _StatusBody(result: result),
                },
        ],
      ),
    );

    return AnimatedBuilder(
      animation: _sweep,
      builder: (context, child) {
        return Stack(
          children: <Widget>[
            child!,
            if (_sweep.isAnimating)
              Positioned.fill(
                child: IgnorePointer(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Align(
                      alignment: Alignment(_sweep.value * 2.6 - 1.3, 0),
                      child: FractionallySizedBox(
                        widthFactor: 0.3,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: <Color>[
                                colors.primary.withValues(alpha: 0),
                                colors.primary.withValues(alpha: 0.14),
                                colors.primary.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      child: card,
    );
  }
}

class _AcceptedBody extends StatelessWidget {
  final TranslationResult result;

  const _AcceptedBody({required this.result});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _StatusHeader(
            icon: Icons.check_circle_outline,
            color: colors.success,
            label: 'Translated',
          ),
          for (final clause in result.clauses) ...<Widget>[
            if (clause != result.clauses.first) ...<Widget>[
              const SizedBox(height: 16),
              Divider(color: colors.outline.withValues(alpha: 0.3)),
            ],
            const SizedBox(height: 16),
            Text(clause.term ?? 'TERM PENDING', style: serifStyle(context)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                if (clause.negated) const PillChip('Negated'),
                if (clause.severity == 'severe') const PillChip('Severe'),
                if (clause.severity == 'mild') const PillChip('Mild'),
                PillChip(_mappingLabel(clause.mappingType)),
              ],
            ),
            const SizedBox(height: 4),
            Text(clause.key, style: Theme.of(context).textTheme.bodySmall),
          ],
          if (result.ignoredWords.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              'Ignored: ${result.ignoredWords.join(', ')}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBody extends StatelessWidget {
  final TranslationResult result;

  const _StatusBody({required this.result});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isError = result.status == Status.error;
    final tone = isError ? colors.error : colors.warning;
    final recognized = result.recognizedTokens
        .where(
          (token) =>
              token.tokenClass != 'f' &&
              token.tokenClass != 'c' &&
              token.tokenClass != 'x',
        )
        .toList();

    final Widget message;
    if (result.reason == 'UNKNOWN_WORD' && result.failedWord != null) {
      message = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              Text('The word', style: Theme.of(context).textTheme.bodyMedium),
              PillChip(result.failedWord!, color: tone),
              Text(
                'is not in the lexicon.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Check the spelling or reword the phrase.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      );
    } else {
      message = Text(
        _messageFor(result),
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _StatusHeader(
            icon: isError ? Icons.error_outline : Icons.help_outline,
            color: tone,
            label: isError ? 'Error' : 'Not recognized',
          ),
          const SizedBox(height: 16),
          message,
          if (recognized.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              'Recognized: ${recognized.map((token) => '${token.word} (${token.term})').join(', ')}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          if (result.ignoredWords.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              'Ignored: ${result.ignoredWords.join(', ')}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _StatusHeader({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _RecentSection extends StatelessWidget {
  final List<HistoryEntry> entries;
  final ValueChanged<HistoryEntry> onSelected;
  final VoidCallback onClear;

  const _RecentSection({
    required this.entries,
    required this.onSelected,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: surfaceDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.history, size: 18, color: colors.textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Recent',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              TextButton(onPressed: onClear, child: const Text('Clear')),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final entry in entries)
                GestureDetector(
                  onTap: () => onSelected(entry),
                  child: PillChip(_short(entry.input)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _short(String text) {
    final compact = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return compact.length <= 38 ? compact : '${compact.substring(0, 37)}…';
  }
}

String _mappingLabel(String? mappingType) => switch (mappingType) {
      'exact' => 'Exact',
      'synonym' => 'Synonym',
      'broader' => 'Broader',
      _ => 'Mapping pending',
    };

String _messageFor(TranslationResult result) => switch (result.reason) {
      'EMPTY_INPUT' => 'Type an Ilocano symptom term or phrase first.',
      'INVALID_STRUCTURE' =>
        'The words do not form a valid symptom phrase. Check the order or '
            'reword the phrase.',
      'TERM_PENDING' => 'No medical term is defined for this combination yet.',
      'BLOCKED_IDIOM' =>
        'This phrase is a known idiom and is not treated as a symptom.',
      'NO_COMBINATION' => 'No medical term is defined for this combination.',
      _ => result.reason,
    };

String _resultText(TranslationResult result) => result.clauses.map((clause) {
      final term = clause.term ?? clause.key;
      final details = <String>[
        if (clause.negated) 'negated',
        if (clause.severity != null) clause.severity!,
        if (clause.mappingType != null) clause.mappingType!,
      ];
      return details.isEmpty ? term : '$term (${details.join(', ')})';
    }).join('\n');
