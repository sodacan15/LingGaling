import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

import '../controllers/settings_controller.dart';
import '../controllers/translate_controller.dart';
import '../models/app_settings.dart';
import '../models/history_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/linggaling_logo.dart';
import '../widgets/pill_chip.dart';
import '../widgets/segmented_pill.dart';
import 'how_it_works_view.dart';

/// The single Flutter screen (design guide 11.2, styled from the design bible).
class TranslateScreen extends StatefulWidget {
  final TranslateController controller;
  final SettingsController? settings;

  const TranslateScreen({
    super.key,
    required this.controller,
    this.settings,
  });

  @override
  State<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends State<TranslateScreen> {
  final TextEditingController _input = TextEditingController();
  var _tab = 0; // 0 = Result, 1 = How it works

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _onTranslate() => widget.controller.translate(_input.text);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            const _Header(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _InputCard(
                          controller: _input,
                          onSubmitted: (_) => _onTranslate(),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 56,
                          child: FilledButton(
                            onPressed: _onTranslate,
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: colors.bg,
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: const Text('Translate'),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SegmentedPill<int>(
                          options: const <(int, String)>[
                            (0, 'Result'),
                            (1, 'How it works'),
                          ],
                          selected: _tab,
                          onChanged: (value) => setState(() => _tab = value),
                        ),
                        const SizedBox(height: 16),
                        AnimatedBuilder(
                          animation: widget.controller,
                          builder: (context, _) {
                            final trace = widget.controller.trace;
                            final Widget panel;
                            if (_tab == 0) {
                              panel = _ResultPanel(result: trace?.result);
                            } else if (trace == null) {
                              panel = const _PlaceholderCard(
                                text: 'Translate something first to see the '
                                    'steps.',
                              );
                            } else {
                              panel = HowItWorksView(
                                trace: trace,
                                trainMode:
                                    widget.settings?.settings.traceStyle ==
                                        TraceStyle.train,
                              );
                            }
                            final history = widget.controller.history;
                            final showNotebook =
                                widget.settings?.settings.showNotebook ?? true;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                panel,
                                if (history.isNotEmpty &&
                                    showNotebook) ...<Widget>[
                                  const SizedBox(height: 16),
                                  _RecentSection(
                                    entries: history,
                                    onSelected: (entry) {
                                      _input.text = entry.input;
                                      widget.controller.reuse(entry);
                                    },
                                    onClear: widget.controller.clearHistory,
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'For decision support only. Not a diagnosis.',
                          textAlign: TextAlign.center,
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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
              const LingGalingLogo(size: 44, onDark: true),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'LingGaling',
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Ilocano to medical terms',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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
      minLines: 2,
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
        contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(28)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: colors.outline.withValues(alpha: 0.6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  final TranslationResult? result;

  const _ResultPanel({this.result});

  @override
  Widget build(BuildContext context) {
    final result = this.result;
    if (result == null) {
      return const _PlaceholderCard(text: 'The result will appear here.');
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: surfaceDecoration(context),
      child: switch (result.status) {
        Status.accepted => _AcceptedBody(result: result),
        Status.notRecognized => _StatusBody(result: result),
        Status.error => _StatusBody(result: result),
      },
    );
  }
}

class _AcceptedBody extends StatelessWidget {
  final TranslationResult result;

  const _AcceptedBody({required this.result});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _StatusHeader(
                icon: Icons.check_circle_outline,
                color: colors.success,
                label: 'Translated',
              ),
            ),
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _resultText(result)));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied')),
                );
              },
              icon: const Icon(Icons.copy, size: 16),
              label: const Text('Copy as text'),
            ),
          ],
        ),
        for (final clause in result.clauses) ...<Widget>[
          const SizedBox(height: 20),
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
          const SizedBox(height: 6),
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

    return Column(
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

class _PlaceholderCard extends StatelessWidget {
  final String text;

  const _PlaceholderCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: surfaceDecoration(context),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: colors.textMuted),
      ),
    );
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
