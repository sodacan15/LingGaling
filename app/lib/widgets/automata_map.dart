import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

import '../theme/app_theme.dart';

/// A pan-and-zoom map of the whole automaton: every concept as a station with
/// its class, term and surface forms, the unknown-word state, and the PDA
/// states. Drag to pan, scroll or pinch to zoom, like a map app.
class AutomataMap extends StatefulWidget {
  final Lexicon lexicon;

  const AutomataMap({super.key, required this.lexicon});

  @override
  State<AutomataMap> createState() => _AutomataMapState();
}

class _AutomataMapState extends State<AutomataMap> {
  final TransformationController _transform = TransformationController();
  var _centered = false;
  Size _mapSize = Size.zero;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _recenter(Size viewport) {
    if (_mapSize == Size.zero) return;
    final scale = math.min(
      1.0,
      math.min(
          viewport.width / _mapSize.width, viewport.height / _mapSize.height),
    );
    final dx = (viewport.width - _mapSize.width * scale) / 2;
    final dy = (viewport.height - _mapSize.height * scale) / 2;
    _transform.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Group the surface forms by concept, in seed order.
    final formsByConcept = <String, List<String>>{};
    final concepts = <String, Concept>{};
    for (final entry in widget.lexicon.conceptByForm.entries) {
      final concept = entry.value;
      concepts[concept.conceptId] = concept;
      formsByConcept
          .putIfAbsent(concept.conceptId, () => <String>[])
          .add(entry.key);
    }

    final layout = _MapLayout(concepts.length);

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        _mapSize = layout.size;
        if (!_centered) {
          _centered = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _recenter(viewport);
          });
        }
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: _transform,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(600),
                minScale: 0.15,
                maxScale: 3.5,
                child: SizedBox.fromSize(
                  size: layout.size,
                  child: CustomPaint(
                    painter: _AutomataMapPainter(
                      layout: layout,
                      concepts: concepts.values.toList(),
                      formsByConcept: formsByConcept,
                      colors: colors,
                      labelStyle: textTheme.bodySmall!.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      captionStyle: textTheme.labelSmall!.copyWith(
                        color: colors.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 16,
              child: _Legend(colors: colors),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.small(
                tooltip: 'Recenter',
                backgroundColor: colors.surface,
                foregroundColor: colors.text,
                onPressed: () => _recenter(viewport),
                child: const Icon(Icons.center_focus_strong),
              ),
            ),
            if (!reduceMotion)
              Positioned(
                left: 16,
                top: 16,
                child: _Hint(
                  text: 'Drag to pan, scroll to zoom. Tap Recenter to fit.',
                  colors: colors,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Hint extends StatelessWidget {
  final String text;
  final AppColors colors;

  const _Hint({required this.text, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.outline.withValues(alpha: 0.4)),
      ),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}

class _Legend extends StatelessWidget {
  final AppColors colors;

  const _Legend({required this.colors});

  static const List<(String, String)> _classes = <(String, String)>[
    ('b', 'body part'),
    ('p', 'predicate'),
    ('s', 'symptom'),
    ('mn', 'negation'),
    ('ms', 'severe'),
    ('ml', 'mild'),
    ('f', 'function'),
    ('c', 'and'),
    ('x', 'but'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outline.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('Token classes', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: <Widget>[
              for (final item in _classes)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: classColor(item.$1, colors),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${item.$1} ${item.$2}',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(fontSize: 10),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One stable color per token class.
Color classColor(String tokenClass, AppColors colors) => switch (tokenClass) {
      'b' => colors.primary,
      'p' => colors.accent,
      's' => colors.success,
      'mn' => colors.warning,
      'ms' => colors.error,
      'ml' => const Color(0xFFD9A441),
      'f' => colors.textMuted,
      'c' => const Color(0xFF4B9E8F),
      'x' => colors.outline,
      _ => colors.outline,
    };

/// Positions every station for a given number of concepts.
class _MapLayout {
  static const double stationWidth = 224;
  static const double stationHeight = 84;
  static const double gapX = 24;
  static const double gapY = 20;
  static const int columns = 5;
  static const double gridX = 360;
  static const double gridY = 70;
  static const double spineX = 300;
  static const double startX = 60;

  final int count;

  _MapLayout(this.count);

  int get rows => (count / columns).ceil();

  double get gridWidth => columns * stationWidth + (columns - 1) * gapX;
  double get gridHeight => rows * stationHeight + (rows - 1) * gapY;
  double get pdaY => gridY + gridHeight + 90;
  Size get size => Size(
        gridX + gridWidth + 70,
        pdaY + 300,
      );

  Rect station(int index) {
    final column = index % columns;
    final row = index ~/ columns;
    return Rect.fromLTWH(
      gridX + column * (stationWidth + gapX),
      gridY + row * (stationHeight + gapY),
      stationWidth,
      stationHeight,
    );
  }

  Offset stationAnchor(int index) {
    final rect = station(index);
    return Offset(rect.left, rect.center.dy);
  }

  double get startCenterY => gridY + gridHeight / 2;
}

class _AutomataMapPainter extends CustomPainter {
  final _MapLayout layout;
  final List<Concept> concepts;
  final Map<String, List<String>> formsByConcept;
  final AppColors colors;
  final TextStyle labelStyle;
  final TextStyle captionStyle;

  _AutomataMapPainter({
    required this.layout,
    required this.concepts,
    required this.formsByConcept,
    required this.colors,
    required this.labelStyle,
    required this.captionStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final startRect = Rect.fromLTWH(
      _MapLayout.startX,
      layout.startCenterY - 40,
      180,
      80,
    );
    final startAnchor = Offset(startRect.right, startRect.center.dy);

    // Trunk from q0 to the spine.
    final trunk = Paint()
      ..color = colors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      startAnchor,
      Offset(_MapLayout.spineX, startAnchor.dy),
      trunk,
    );
    canvas.drawLine(
      Offset(_MapLayout.spineX, layout.station(0).center.dy),
      Offset(_MapLayout.spineX, layout.station(concepts.length - 1).center.dy),
      trunk,
    );

    // Branch per station, colored by class.
    for (var i = 0; i < concepts.length; i++) {
      final concept = concepts[i];
      final anchor = layout.stationAnchor(i);
      final branch = Paint()
        ..color = classColor(concept.tokenClass, colors)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(_MapLayout.spineX, anchor.dy)
        ..lineTo(anchor.dx, anchor.dy);
      canvas.drawPath(path, branch);
      canvas.drawCircle(
        Offset(_MapLayout.spineX, anchor.dy),
        3.5,
        Paint()..color = classColor(concept.tokenClass, colors),
      );
    }

    // Unknown-word state, reached from q0.
    final bottomRect = Rect.fromLTWH(
      _MapLayout.startX,
      startRect.bottom + 80,
      180,
      70,
    );
    _dashedLine(
      canvas,
      Offset(startRect.center.dx, startRect.bottom),
      Offset(bottomRect.center.dx, bottomRect.top),
      Paint()
        ..color = colors.error
        ..strokeWidth = 2,
    );
    _station(
      canvas,
      bottomRect,
      title: 'q\u22a5',
      subtitle: 'unknown word',
      footer: 'NOT RECOGNIZED',
      tone: colors.error,
      dashed: true,
    );
    _text(
      canvas,
      '* (any word not in the lexicon)',
      Offset(bottomRect.left, bottomRect.bottom + 6),
      captionStyle,
      maxWidth: 260,
    );

    // Start station.
    _station(
      canvas,
      startRect,
      title: 'q0',
      subtitle: 'start state',
      footer: 'one output per word',
      tone: colors.primary,
      interchange: true,
    );
    _text(
      canvas,
      'Moore DFA \u00b7 every state shares these transitions',
      Offset(startRect.left, startRect.top - 22),
      captionStyle,
      maxWidth: 320,
    );

    // Concept stations.
    for (var i = 0; i < concepts.length; i++) {
      final concept = concepts[i];
      final forms = formsByConcept[concept.conceptId] ?? const <String>[];
      final shown = forms.take(3).join(', ');
      final more = forms.length > 3 ? ' +${forms.length - 3}' : '';
      _station(
        canvas,
        layout.station(i),
        title: concept.conceptId,
        subtitle: concept.term,
        footer: '${concept.tokenClass} \u00b7 $shown$more',
        tone: classColor(concept.tokenClass, colors),
      );
    }

    // PDA strip.
    _paintPda(canvas);
  }

  void _paintPda(Canvas canvas) {
    final y = layout.pdaY;
    final centerX = layout.size.width / 2;
    final states = <(String, String)>[
      ('q0', 'READ'),
      ('q1', 'CLOSE'),
      ('q2', 'ACCEPT'),
    ];
    const radius = 36.0;
    const spread = 230.0;
    final startX = centerX - spread;

    _text(
      canvas,
      'Pushdown automaton (phrase structure)',
      Offset(centerX - 130, y - 56),
      labelStyle.copyWith(fontSize: 14),
      maxWidth: 360,
    );

    final line = Paint()
      ..color = colors.accent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < states.length; i++) {
      final x = startX + i * spread;
      final center = Offset(x, y);
      if (i > 0) {
        canvas.drawLine(
          Offset(x - spread + radius, y),
          Offset(x - radius - 6, y),
          line,
        );
        _arrowHead(canvas, Offset(x - radius - 2, y), colors.accent);
      }
      canvas.drawCircle(center, radius, Paint()..color = colors.surface);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = colors.accent
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );
      if (i == states.length - 1) {
        canvas.drawCircle(
          center,
          radius - 5,
          Paint()
            ..color = colors.accent
            ..strokeWidth = 1.5
            ..style = PaintingStyle.stroke,
        );
      }
      _textCentered(canvas, states[i].$1, center + const Offset(0, -12),
          labelStyle.copyWith(fontSize: 13));
      _textCentered(
          canvas, states[i].$2, center + const Offset(0, 6), captionStyle);
    }

    // Return edge q1 -> q0.
    final q0 = Offset(startX, y);
    final q1 = Offset(startX + spread, y);
    canvas.drawPath(
      Path()
        ..moveTo(q1.dx, q1.dy + radius)
        ..cubicTo(q1.dx, y + 110, q0.dx, y + 110, q0.dx, q0.dy + radius),
      line,
    );
    _arrowHead(canvas, Offset(q0.dx, q0.dy + radius + 2), colors.accent,
        up: true);

    _textCentered(canvas, 'R4 b \u00b7 R5 s',
        Offset(startX + spread / 2, y - 16), captionStyle);
    _textCentered(canvas, 'R7 c \u00b7 R8 x',
        Offset(startX + spread / 2, y + 120), captionStyle);
    _textCentered(canvas, 'R9 \u03b5', Offset(startX + 1.5 * spread, y - 16),
        captionStyle);
    _textCentered(canvas, 'R1 m \u00b7 R2 p \u00b7 R3 f \u00b7 R6 m',
        Offset(startX, y - 56), captionStyle);
  }

  void _station(
    Canvas canvas,
    Rect rect, {
    required String title,
    required String subtitle,
    required String footer,
    required Color tone,
    bool interchange = false,
    bool dashed = false,
  }) {
    final fill = Paint()..color = colors.surface;
    final border = Paint()
      ..color = tone
      ..style = PaintingStyle.stroke
      ..strokeWidth = interchange ? 3 : 1.6;
    final body = RRect.fromRectAndRadius(rect, const Radius.circular(16));
    canvas.drawRRect(body, fill);
    if (dashed) {
      _dashedRRect(canvas, rect, border);
    } else {
      canvas.drawRRect(body, border);
    }
    if (interchange) {
      canvas.drawCircle(
        Offset(rect.left + 18, rect.top + 18),
        6,
        Paint()
          ..color = tone
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      canvas.drawCircle(
        Offset(rect.left + 18, rect.top + 18),
        2.5,
        Paint()..color = tone,
      );
    }

    final left = rect.left + (interchange ? 34 : 14);
    _text(
      canvas,
      title,
      Offset(left, rect.top + 12),
      labelStyle.copyWith(color: tone, fontSize: 12.5),
      maxWidth: rect.width - (left - rect.left) - 12,
    );
    _text(
      canvas,
      subtitle,
      Offset(left, rect.top + 32),
      captionStyle.copyWith(color: colors.text, fontSize: 11),
      maxWidth: rect.width - (left - rect.left) - 12,
    );
    _text(
      canvas,
      footer,
      Offset(left, rect.top + 52),
      captionStyle.copyWith(fontSize: 9.8),
      maxWidth: rect.width - (left - rect.left) - 12,
    );
  }

  void _dashedRRect(Canvas canvas, Rect rect, Paint paint) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)));
    for (final metric in path.computeMetrics()) {
      var start = 0.0;
      while (start < metric.length) {
        final end = math.min(start + 6, metric.length);
        canvas.drawPath(metric.extractPath(start, end), paint);
        start += 10;
      }
    }
  }

  void _dashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {
    final delta = to - from;
    final length = delta.distance;
    if (length == 0) return;
    final direction = delta / length;
    var travelled = 0.0;
    while (travelled < length) {
      final end = math.min(travelled + 5, length);
      canvas.drawLine(
          from + direction * travelled, from + direction * end, paint);
      travelled += 9;
    }
  }

  void _arrowHead(Canvas canvas, Offset tip, Color color, {bool up = false}) {
    final path = Path();
    if (up) {
      path
        ..moveTo(tip.dx, tip.dy - 8)
        ..lineTo(tip.dx - 5, tip.dy)
        ..lineTo(tip.dx + 5, tip.dy);
    } else {
      path
        ..moveTo(tip.dx + 8, tip.dy)
        ..lineTo(tip.dx, tip.dy - 5)
        ..lineTo(tip.dx, tip.dy + 5);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at,
    TextStyle style, {
    required double maxWidth,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '\u2026',
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, at);
  }

  void _textCentered(
      Canvas canvas, String text, Offset center, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(
        canvas, center - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _AutomataMapPainter old) =>
      old.concepts != concepts || old.colors != colors;
}
