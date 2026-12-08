import 'package:flutter/material.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

import '../theme/app_theme.dart';

/// Draws the PDA trace as a metro map: a main line of stations, a branch line
/// for the stack while it is not empty, and a closed (dashed) line when the
/// route is rejected.
class TrainTrace extends StatelessWidget {
  final List<PdaTraceStep> steps;
  final int currentStep;
  final ValueChanged<int>? onStepSelected;

  const TrainTrace({
    super.key,
    required this.steps,
    this.currentStep = 0,
    this.onStepSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return Text(
        'No route to draw.',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final height = steps.length * _TrainMapPainter.gap + 190;

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapDown: onStepSelected == null
              ? null
              : (details) {
                  final index =
                      ((details.localPosition.dy - _TrainMapPainter.top) /
                              _TrainMapPainter.gap)
                          .round();
                  if (index >= 0 && index < steps.length) {
                    onStepSelected!(index);
                  }
                },
          child: SizedBox(
            height: height,
            width: constraints.maxWidth,
            child: CustomPaint(
              painter: _TrainMapPainter(
                steps: steps,
                current: currentStep.clamp(0, steps.length - 1),
                colors: colors,
                label: textTheme.bodySmall!.copyWith(
                  color: colors.text,
                  fontWeight: FontWeight.w600,
                ),
                caption: textTheme.labelSmall!.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TrainMapPainter extends CustomPainter {
  static const double top = 44;
  static const double gap = 58;

  final List<PdaTraceStep> steps;
  final int current;
  final AppColors colors;
  final TextStyle label;
  final TextStyle caption;

  _TrainMapPainter({
    required this.steps,
    required this.current,
    required this.colors,
    required this.label,
    required this.caption,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final mainX = 46.0;
    final stackX = size.width - 70;
    final accepted = steps.last.rule == 'R9';
    final start = const Offset(46, 16);

    final points = <Offset>[
      for (var i = 0; i < steps.length; i++)
        Offset(mainX + (i.isOdd ? 10 : 0), top + i * gap),
    ];
    final terminal = Offset(points.last.dx, points.last.dy + gap);

    final line = Paint()
      ..color = colors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Main route.
    final route = Path()..moveTo(start.dx, start.dy);
    for (final point in points) {
      route.lineTo(point.dx, point.dy);
    }
    if (accepted) route.lineTo(terminal.dx, terminal.dy);
    canvas.drawPath(route, line);

    // Start station.
    _station(canvas, start, colors.primary, interchange: true);
    _text(canvas, 'Input', Offset(start.dx + 14, start.dy - 7), caption);

    // Stack branch line.
    final branch = Paint()
      ..color = colors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final spur = Paint()
      ..color = colors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    Offset? lastBranch;
    var previousLength = 0;
    for (var i = 0; i < steps.length; i++) {
      final stack = steps[i].stack.where((symbol) => symbol != 'Z0').toList();
      final point = Offset(stackX, points[i].dy);
      if (stack.isNotEmpty) {
        if (lastBranch == null) {
          canvas.drawLine(points[i], point, spur);
        } else {
          canvas.drawLine(lastBranch, point, branch);
        }
        if (stack.length != previousLength) {
          _station(canvas, point, colors.accent, radius: 4.5);
          _textRight(
            canvas,
            '${stack.first} top',
            Offset(point.dx - 10, point.dy - 7),
            caption,
          );
        }
        lastBranch = point;
      } else if (lastBranch != null) {
        canvas.drawLine(lastBranch, points[i], spur);
        lastBranch = null;
      }
      previousLength = stack.length;
    }

    // Stations on the main line.
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      final clear = step.stack.length == 1; // only Z0
      _station(
        canvas,
        points[i],
        colors.primary,
        interchange: clear || step.rule == 'R9',
      );
      final word = step.word ?? '\u03b5';
      _text(canvas, word, Offset(points[i].dx + 16, points[i].dy - 19), label);
      _text(
        canvas,
        '${step.rule} ${step.description}',
        Offset(points[i].dx + 16, points[i].dy + 1),
        caption,
      );
    }

    // Current station and the train.
    final here = points[current];
    canvas.drawCircle(
      here,
      14,
      Paint()..color = colors.primary.withValues(alpha: 0.16),
    );
    _train(canvas, Offset(here.dx, here.dy - 18), colors.primary);

    // Terminal.
    if (accepted) {
      _station(canvas, terminal, colors.success, interchange: true);
      _text(
        canvas,
        'Accept',
        Offset(terminal.dx + 16, terminal.dy - 7),
        caption.copyWith(color: colors.success),
      );
    } else {
      _dashedLine(
        canvas,
        points.last,
        terminal,
        Paint()
          ..color = colors.error
          ..strokeWidth = 3,
      );
      _closedStation(canvas, terminal, colors.error);
      _text(
        canvas,
        'Rejected',
        Offset(terminal.dx + 16, terminal.dy - 7),
        caption.copyWith(color: colors.error),
      );
    }

    // Legend.
    final legendY = terminal.dy + 34;
    _legend(canvas, Offset(18, legendY), colors.primary, 'Input route');
    _legend(canvas, Offset(18, legendY + 20), colors.accent, 'Stack (waiting)');
    _legend(
      canvas,
      Offset(18, legendY + 40),
      accepted ? colors.success : colors.error,
      accepted ? 'Accepted route' : 'Closed line (rejected)',
    );
  }

  void _station(
    Canvas canvas,
    Offset at,
    Color color, {
    double radius = 6.5,
    bool interchange = false,
  }) {
    canvas.drawCircle(at, radius, Paint()..color = colors.surface);
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    if (interchange) {
      canvas.drawCircle(
        at,
        radius + 4,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  void _closedStation(Canvas canvas, Offset at, Color color) {
    final circle = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(at, 10, circle);
    canvas.drawLine(at + const Offset(-6, -6), at + const Offset(6, 6), circle);
    canvas.drawLine(at + const Offset(6, -6), at + const Offset(-6, 6), circle);
  }

  void _train(Canvas canvas, Offset at, Color color) {
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: at, width: 22, height: 13),
      const Radius.circular(4),
    );
    canvas.drawRRect(body, Paint()..color = color);
    final window = Paint()..color = colors.surface;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(at.dx - 7, at.dy - 4, 5, 4),
        const Radius.circular(1),
      ),
      window,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(at.dx + 2, at.dy - 4, 5, 4),
        const Radius.circular(1),
      ),
      window,
    );
    final wheel = Paint()..color = color;
    canvas.drawCircle(Offset(at.dx - 5, at.dy + 7), 2, wheel);
    canvas.drawCircle(Offset(at.dx + 5, at.dy + 7), 2, wheel);
  }

  void _text(Canvas canvas, String text, Offset at, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '...',
    )..layout(maxWidth: 260);
    painter.paint(canvas, at);
  }

  void _textRight(Canvas canvas, String text, Offset at, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: 90);
    painter.paint(canvas, Offset(at.dx - painter.width, at.dy));
  }

  void _legend(Canvas canvas, Offset at, Color color, String text) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(at, at + const Offset(22, 0), paint);
    _text(canvas, text, at + const Offset(30, -7), caption);
  }

  void _dashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {
    const dash = 6.0;
    const space = 4.0;
    final delta = to - from;
    final length = delta.distance;
    final direction = delta / length;
    var travelled = 0.0;
    while (travelled < length) {
      final end = (travelled + dash).clamp(0.0, length);
      canvas.drawLine(
        from + direction * travelled,
        from + direction * end,
        paint,
      );
      travelled += dash + space;
    }
  }

  @override
  bool shouldRepaint(covariant _TrainMapPainter old) =>
      old.current != current || old.steps != steps || old.colors != colors;
}
