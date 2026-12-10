import 'dart:math';

import 'package:flutter/material.dart';

/// Simple drawn decorations that imitate the Figma illustrations
/// (grass, fence, daisy, greenhouse, tomato, sun). No image files needed.

class GrassPainter extends CustomPainter {
  const GrassPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const colors = [Color(0xFF1F7A3A), Color(0xFF2E9A4B), Color(0xFF45B864)];
    final count = (size.width / 14).ceil() + 2;
    for (int layer = 0; layer < 3; layer++) {
      final paint = Paint()..color = colors[layer];
      for (int i = 0; i < count; i++) {
        final x = i * 14.0 + layer * 5 - 8;
        final h = size.height * (0.45 + 0.55 * (((i * 7 + layer * 3) % 5) / 4));
        final lean = (((i + layer) % 3) - 1) * 6.0;
        final path = Path()
          ..moveTo(x, size.height)
          ..quadraticBezierTo(
              x + 3 + lean * 0.3, size.height - h * 0.6, x + 7 + lean, size.height - h)
          ..quadraticBezierTo(x + 10, size.height - h * 0.5, x + 14, size.height)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HillPainter extends CustomPainter {
  const HillPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.3, 0, size.width * 0.6, size.height * 0.35)
      ..quadraticBezierTo(size.width * 0.85, size.height * 0.6, size.width, size.height * 0.2)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF6DB57B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FencePainter extends CustomPainter {
  const FencePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final wood = Paint()..color = const Color(0xFFC9A26B);
    final edge = Paint()
      ..color = const Color(0xFF8A6A3B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const w = 34.0;
    const gap = 6.0;
    final top = size.height * 0.15;
    for (double x = 0; x < size.width; x += w + gap) {
      final p = Path()
        ..moveTo(x, size.height)
        ..lineTo(x, top + 10)
        ..lineTo(x + w / 2, top)
        ..lineTo(x + w, top + 10)
        ..lineTo(x + w, size.height)
        ..close();
      canvas.drawPath(p, wood);
      canvas.drawPath(p, edge);
    }
    for (final y in [size.height * 0.45, size.height * 0.75]) {
      final r = Rect.fromLTWH(0, y, size.width, size.height * 0.12);
      canvas.drawRect(r, wood);
      canvas.drawRect(r, edge);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DaisyPainter extends CustomPainter {
  const DaisyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.width / 2;
    final stem = Paint()
      ..color = const Color(0xFF2E9A4B)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx, cy), Offset(cx, size.height), stem);
    final leaf = Path()
      ..moveTo(cx, size.height * 0.8)
      ..quadraticBezierTo(cx + 40, size.height * 0.6, cx + 52, size.height * 0.78)
      ..quadraticBezierTo(cx + 20, size.height * 0.9, cx, size.height * 0.8)
      ..close();
    canvas.drawPath(leaf, Paint()..color = const Color(0xFF2E9A4B));
    final petal = Paint()..color = Colors.white;
    final petalEdge = Paint()
      ..color = const Color(0xFFD9E6DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = size.width * 0.46;
    for (int i = 0; i < 12; i++) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(i * 2 * pi / 12);
      final rect = Rect.fromCenter(center: Offset(0, -r * 0.62), width: r * 0.36, height: r * 0.8);
      canvas.drawOval(rect, petal);
      canvas.drawOval(rect, petalEdge);
      canvas.restore();
    }
    canvas.drawCircle(Offset(cx, cy), r * 0.3, Paint()..color = const Color(0xFFF7C548));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Small greenhouse with tomato plants (login, main status card).
class GreenhousePainter extends CustomPainter {
  final int shelves;
  const GreenhousePainter({this.shelves = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final frame = Paint()
      ..color = const Color(0xFF2F7D4A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final glass = Paint()..color = const Color(0xFFD3EEF6);
    final soilH = h * 0.1;
    final body = Path()
      ..moveTo(w * 0.04, h - soilH)
      ..lineTo(w * 0.04, h * 0.38)
      ..lineTo(w * 0.3, h * 0.06)
      ..lineTo(w * 0.7, h * 0.06)
      ..lineTo(w * 0.96, h * 0.38)
      ..lineTo(w * 0.96, h - soilH)
      ..close();
    canvas.drawPath(body, glass);
    final thin = Paint()
      ..color = const Color(0x552F7D4A)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    for (int i = 1; i < 6; i++) {
      final x = w * 0.04 + (w * 0.92) * i / 6;
      canvas.drawLine(Offset(x, h * 0.1), Offset(x, h - soilH), thin);
    }
    canvas.drawLine(Offset(w * 0.04, h * 0.38), Offset(w * 0.96, h * 0.38), thin);
    canvas.drawPath(body, frame);

    // soil strip
    canvas.drawRect(Rect.fromLTWH(0, h - soilH, w, soilH), Paint()..color = const Color(0xFF6A4630));

    // plants with tomatoes
    final stem = Paint()
      ..color = const Color(0xFF2E9A4B)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final red = Paint()..color = const Color(0xFFE8412C);
    final green = Paint()..color = const Color(0xFF2E9A4B);
    for (int s = 0; s < shelves; s++) {
      final baseY = h - soilH - s * (h * 0.27);
      for (int i = 0; i < 4; i++) {
        final x = w * (0.2 + i * 0.2);
        final top = baseY - h * 0.2;
        canvas.drawLine(Offset(x, baseY), Offset(x, top), stem);
        canvas.drawOval(Rect.fromCenter(center: Offset(x - 5, top + 5), width: 10, height: 6), green);
        canvas.drawOval(Rect.fromCenter(center: Offset(x + 5, top + 11), width: 10, height: 6), green);
        canvas.drawCircle(Offset(x - 3, baseY - h * 0.05), 3.5, red);
        canvas.drawCircle(Offset(x + 4, baseY - h * 0.09), 3.5, red);
      }
      if (s > 0) {
        canvas.drawRect(
            Rect.fromLTWH(w * 0.08, baseY, w * 0.84, h * 0.03), Paint()..color = const Color(0xFF6A4630));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TomatoPainter extends CustomPainter {
  const TomatoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.58;
    final r = size.width * 0.42;
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: r * 2.1, height: r * 1.8),
        Paint()..color = const Color(0xFFE8412C));
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx - r * 0.45, cy - r * 0.3), width: r * 0.5, height: r * 0.3),
        Paint()..color = const Color(0x66FFFFFF));
    final leaf = Paint()..color = const Color(0xFF2E9A4B);
    for (int i = 0; i < 5; i++) {
      canvas.save();
      canvas.translate(cx, cy - r * 0.85);
      canvas.rotate(-pi / 2 + (i - 2) * 0.7);
      canvas.drawOval(Rect.fromLTWH(0, -size.width * 0.05, size.width * 0.3, size.width * 0.1), leaf);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SunPainter extends CustomPainter {
  const SunPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.28;
    final ray = Paint()
      ..color = const Color(0xFFF7C548)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final a = i * 2 * pi / 12;
      canvas.drawLine(c + Offset(cos(a), sin(a)) * (r * 1.3), c + Offset(cos(a), sin(a)) * (r * 1.7), ray);
    }
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFF7C548));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
