import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The LingGaling mark: a heart-shaped leaf for healing with a pulse line
/// for signal and speech (design bible, Logo).
///
/// [progress] from 0 to 1 draws the leaf first and then the pulse, for the
/// launch motion. With reduce motion, pass 1.
class LingGalingLogo extends StatelessWidget {
  final double size;

  /// Forces the "on dark" variant (leaf in text color, pulse in peach).
  final bool onDark;
  final double progress;

  const LingGalingLogo({
    super.key,
    this.size = 40,
    this.onDark = false,
    this.progress = 1,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final dark = onDark || Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      size: Size.square(size),
      painter: _LogoPainter(
        leaf: onDark ? const Color(0xFFEEF0FF) : colors.text,
        pulse: dark ? const Color(0xFFFEC9B7) : colors.primary,
        progress: progress.clamp(0.0, 1.0),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  static const Color _peach = Color(0xFFFEC9B7);

  final Color leaf;
  final Color pulse;
  final double progress;

  const _LogoPainter({
    required this.leaf,
    required this.pulse,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024);

    final leafProgress = (progress / 0.6).clamp(0.0, 1.0);
    final pulseProgress = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);

    final leafPen = Paint()
      ..color = leaf
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leafPath = Path()
      ..moveTo(512, 170)
      ..cubicTo(380, 200, 240, 360, 230, 540)
      ..cubicTo(220, 720, 350, 800, 470, 790)
      ..cubicTo(500, 787, 508, 770, 512, 740)
      ..cubicTo(516, 770, 524, 787, 554, 790)
      ..cubicTo(674, 800, 804, 720, 794, 540)
      ..cubicTo(784, 360, 644, 200, 512, 170);
    _drawPartial(canvas, leafPath, leafPen, leafProgress);

    final stem = Path()
      ..moveTo(512, 740)
      ..lineTo(512, 905);
    _drawPartial(
        canvas, stem, leafPen, ((leafProgress - 0.7) / 0.3).clamp(0.0, 1.0));

    final pulsePen = Paint()
      ..color = pulse
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pulsePath = Path()
      ..moveTo(280, 555)
      ..lineTo(400, 555)
      ..lineTo(420, 555)
      ..lineTo(435, 480)
      ..lineTo(450, 555)
      ..lineTo(470, 555)
      ..lineTo(485, 375)
      ..lineTo(505, 640)
      ..lineTo(525, 470)
      ..lineTo(540, 555)
      ..lineTo(555, 555)
      ..lineTo(568, 510)
      ..lineTo(580, 555)
      ..lineTo(595, 555)
      ..lineTo(605, 528)
      ..lineTo(615, 555)
      ..lineTo(744, 555);
    _drawPartial(canvas, pulsePath, pulsePen, pulseProgress);

    if (pulseProgress > 0.95) {
      final dot = Paint()..color = pulse;
      canvas.drawCircle(const Offset(280, 555), 17, dot);
      canvas.drawCircle(const Offset(744, 555), 17, dot);
    }

    canvas.restore();
  }

  static void _drawPartial(Canvas canvas, Path path, Paint paint, double t) {
    if (t <= 0) return;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * t), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) =>
      old.progress != progress || old.leaf != leaf || old.pulse != pulse;
}
