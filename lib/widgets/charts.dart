import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Small line chart with a dotted red threshold line (no extra packages).
/// If [forecastFrom] is set, the line after that point is drawn dashed.
class SgLineChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double? threshold;
  final int? forecastFrom;
  final double height;

  const SgLineChart({
    super.key,
    required this.values,
    required this.labels,
    this.threshold,
    this.forecastFrom,
    this.height = 120,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _LineChartPainter(values, labels, threshold, forecastFrom),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final double? threshold;
  final int? forecastFrom;

  _LineChartPainter(this.values, this.labels, this.threshold, this.forecastFrom);

  void _text(Canvas c, String s, Offset o, {bool rightAlign = false, bool center = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s, style: const TextStyle(fontSize: 10, color: Color(0xFF8A968E))),
      textDirection: TextDirection.ltr,
    )..layout();
    var dx = o.dx;
    if (rightAlign) dx -= tp.width;
    if (center) dx -= tp.width / 2;
    tp.paint(c, Offset(dx, o.dy - tp.height / 2));
  }

  void _dashed(Canvas canvas, Path path, Paint paint, {double dash = 5, double gap = 4}) {
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, min(d + dash, m.length)), paint);
        d += dash + gap;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    const left = 26.0, right = 6.0, top = 6.0, bottom = 20.0;
    final plot = Rect.fromLTRB(left, top, size.width - right, size.height - bottom);

    var minY = values.reduce(min);
    var maxY = values.reduce(max);
    if (threshold != null) {
      minY = min(minY, threshold!);
      maxY = max(maxY, threshold!);
    }
    final pad = (maxY - minY) * 0.15 + 1;
    minY -= pad;
    maxY += pad;

    double xOf(int i) => plot.left + plot.width * i / (values.length - 1);
    double yOf(double v) => plot.bottom - plot.height * (v - minY) / (maxY - minY);

    // grid + y labels
    final grid = Paint()
      ..color = const Color(0xFFE6ECE8)
      ..strokeWidth = 1;
    for (int k = 0; k < 3; k++) {
      final v = minY + (maxY - minY) * k / 2;
      final y = yOf(v);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _text(canvas, v.toStringAsFixed(0), Offset(plot.left - 4, y), rightAlign: true);
    }

    // x labels
    for (int i = 0; i < labels.length && i < values.length; i++) {
      if (labels[i].isEmpty) continue;
      _text(canvas, labels[i], Offset(xOf(i), size.height - 8), center: true);
    }

    // threshold
    if (threshold != null) {
      final p = Path()
        ..moveTo(plot.left, yOf(threshold!))
        ..lineTo(plot.right, yOf(threshold!));
      _dashed(
          canvas,
          p,
          Paint()
            ..color = SgColors.tomato
            ..strokeWidth = 1.4
            ..style = PaintingStyle.stroke,
          dash: 3,
          gap: 3);
    }

    final linePaint = Paint()
      ..color = SgColors.dark
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    final cut = forecastFrom == null ? values.length - 1 : forecastFrom!.clamp(0, values.length - 1).toInt();
    final solid = Path()..moveTo(xOf(0), yOf(values[0]));
    for (int i = 1; i <= cut; i++) {
      solid.lineTo(xOf(i), yOf(values[i]));
    }
    canvas.drawPath(solid, linePaint);

    if (forecastFrom != null && cut < values.length - 1) {
      final dashed = Path()..moveTo(xOf(cut), yOf(values[cut]));
      for (int i = cut + 1; i < values.length; i++) {
        dashed.lineTo(xOf(i), yOf(values[i]));
      }
      _dashed(
          canvas,
          dashed,
          Paint()
            ..color = SgColors.orange
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke);
      canvas.drawCircle(Offset(xOf(cut), yOf(values[cut])), 4, Paint()..color = SgColors.dark);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter old) =>
      old.values != values || old.threshold != threshold;
}
