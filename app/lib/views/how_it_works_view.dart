import 'dart:async';

import 'package:flutter/material.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

import '../theme/app_theme.dart';
import '../widgets/pill_chip.dart';
import '../widgets/segmented_pill.dart';
import '../widgets/train_trace.dart';

/// Step-by-step explanation of the pipeline (design bible "How it works").
class HowItWorksView extends StatefulWidget {
  final TranslationTrace trace;

  /// Draws the PDA trace as a metro map instead of the plain token chips.
  final bool trainMode;

  const HowItWorksView({
    super.key,
    required this.trace,
    this.trainMode = false,
  });

  @override
  State<HowItWorksView> createState() => _HowItWorksViewState();
}

class _HowItWorksViewState extends State<HowItWorksView> {
  var _technical = false;
  var _step = 0;
  var _playing = false;
  Timer? _timer;

  List<PdaTraceStep> get _steps => widget.trace.pdaSteps;

  @override
  void didUpdateWidget(covariant HowItWorksView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trace != widget.trace) {
      _timer?.cancel();
      _timer = null;
      _playing = false;
      _step = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _goTo(int step) {
    if (_steps.isEmpty) return;
    setState(() => _step = step.clamp(0, _steps.length - 1));
  }

  void _togglePlay() {
    if (_playing) {
      _timer?.cancel();
      _timer = null;
      setState(() => _playing = false);
      return;
    }
    if (_steps.isEmpty) return;
    if (_step >= _steps.length - 1) _step = 0;
    setState(() => _playing = true);
    _timer = Timer.periodic(const Duration(milliseconds: 700), (timer) {
      if (!mounted) return;
      if (_step >= _steps.length - 1) {
        timer.cancel();
        _timer = null;
        setState(() => _playing = false);
      } else {
        setState(() => _step++);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final trace = widget.trace;
    final step = _steps.isEmpty
        ? null
        : _steps[_step.clamp(0, _steps.length - 1)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SegmentedPill<bool>(
          options: const <(bool, String)>[
            (false, 'Plain'),
            (true, 'Technical'),
          ],
          selected: _technical,
          onChanged: (value) => setState(() => _technical = value),
        ),
        const SizedBox(height: 16),
        _StageCard(
          index: 1,
          title: 'Normalizer',
          done: trace.normalizedWords.isNotEmpty,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final word in trace.normalizedWords) PillChip(word),
            ],
          ),
        ),
        _StageCard(
          index: 2,
          title: 'Words (DFA)',
          done: trace.tokens.isNotEmpty,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final token in trace.tokens)
                    PillChip(
                      '${token.word} ${token.tokenClass}',
                      emphasized: step?.word == token.word,
                    ),
                ],
              ),
              if (trace.ignoredWords.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'Ignored: ${trace.ignoredWords.join(', ')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        _StageCard(
          index: 3,
          title: 'Structure (PDA)',
          done: trace.pdaReason == null,
          trailing: _steps.isEmpty
              ? null
              : 'Step ${_step + 1} of ${_steps.length}',
          child: step == null
              ? Text(
                  'No structure steps for this input.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _RoundIconButton(
                          icon: Icons.chevron_left,
                          onPressed: _step > 0 ? () => _goTo(_step - 1) : null,
                        ),
                        const SizedBox(width: 12),
                        _RoundIconButton(
                          icon: _playing ? Icons.pause : Icons.play_arrow,
                          onPressed: _togglePlay,
                          filled: true,
                        ),
                        const SizedBox(width: 12),
                        _RoundIconButton(
                          icon: Icons.chevron_right,
                          onPressed: _step < _steps.length - 1
                              ? () => _goTo(_step + 1)
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (widget.trainMode) ...<Widget>[
                      TrainTrace(
                        steps: _steps,
                        currentStep: _step,
                        onStepSelected: _goTo,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_technical)
                      _TechnicalStep(step: step)
                    else
                      Text(
                        _plainStep(step),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
        ),
        _StageCard(
          index: 4,
          title: 'Lookup (Resolver)',
          done: trace.result.status == Status.accepted,
          child: trace.result.status == Status.accepted
              ? Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final clause in trace.result.clauses)
                      PillChip(
                        '${clause.term ?? 'TERM PENDING'} [${clause.key}]',
                        emphasized: true,
                      ),
                  ],
                )
              : Text(
                  'No resolved term: ${trace.result.reason}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
        ),
      ],
    );
  }
}

String _plainStep(PdaTraceStep step) {
  final word = step.word ?? 'this word';
  return switch (step.rule) {
    'R1' =>
      '"$word" is a modifier (negation or severity), so it waits on '
          'the stack.',
    'R2' => '"$word" is a symptom word; it waits for a body part.',
    'R3' => '"$word" is a function word and is skipped.',
    'R4' =>
      '"$word" is a body part: the pending predicate is popped and the '
          'phrase is composed.',
    'R5' => '"$word" is a symptom on its own.',
    'R6' => '"$word" is attached to the clause.',
    'R7' => '"and" starts a new clause.',
    'R8' => '"but" starts a new clause.',
    'R9' => 'End of input with an empty stack: the phrase is accepted.',
    _ => 'Rejected: ${step.description}.',
  };
}

class _TechnicalStep extends StatelessWidget {
  final PdaTraceStep step;

  const _TechnicalStep({required this.step});

  @override
  Widget build(BuildContext context) {
    final mono = monoStyle(context);
    final stack = step.stack;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _DetailRow(
          label: 'Token',
          child: Text(
            step.word == null ? 'ε' : '${step.word} (${step.tokenClass})',
            style: mono,
          ),
        ),
        _DetailRow(
          label: 'Rule',
          child: Text('${step.rule} ${step.description}', style: mono),
        ),
        _DetailRow(
          label: 'State',
          child: Text('${step.fromState} to ${step.toState}', style: mono),
        ),
        _DetailRow(
          label: 'Stack',
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (var i = 0; i < stack.length; i++)
                PillChip(
                  i == 0 && stack[i] != 'Z0' ? '${stack[i]} top' : stack[i],
                  emphasized: i == 0 && stack[i] != 'Z0',
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final Widget child;

  const _DetailRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: monoStyle(context)
                  .copyWith(color: AppColors.of(context).textMuted),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  final int index;
  final String title;
  final bool done;
  final String? trailing;
  final Widget? child;

  const _StageCard({
    required this.index,
    required this.title,
    required this.done,
    this.trailing,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                done ? Icons.check_circle_outline : Icons.circle_outlined,
                size: 20,
                color: done ? colors.success : colors.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$index $title',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              if (trailing != null)
                Text(trailing!, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          if (child != null) ...<Widget>[const SizedBox(height: 12), child!],
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;

  const _RoundIconButton({
    required this.icon,
    this.onPressed,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: filled ? colors.primary : colors.surfaceHigh,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(
            icon,
            size: 22,
            color: filled
                ? colors.bg
                : onPressed == null
                ? colors.textMuted.withValues(alpha: 0.4)
                : colors.text,
          ),
        ),
      ),
    );
  }
}
