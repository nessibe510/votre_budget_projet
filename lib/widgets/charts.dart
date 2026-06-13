import 'dart:math';
import 'package:flutter/material.dart';

class DonutSegment {
  final double value;
  final Color color;
  DonutSegment(this.value, this.color);
}

class DonutChartPainter extends CustomPainter {
  final List<DonutSegment> segments;
  final double strokeWidth;
  final double progress; // 0..1 pour l'animation

  DonutChartPainter({
    required this.segments,
    this.strokeWidth = 22,
    this.progress = 1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) - strokeWidth) / 2;
    final total = segments.fold<double>(0, (s, e) => s + e.value);

    // fond
    final bg = Paint()
      ..color = const Color(0xFFEEF2F7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bg);

    if (total == 0) return;

    double start = -pi / 2;
    for (final seg in segments) {
      if (seg.value == 0) continue;
      final sweep = (seg.value / total) * 2 * pi * progress;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep - 0.04,
        false,
        paint,
      );
      start += (seg.value / total) * 2 * pi;
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter old) =>
      old.progress != progress || old.segments != segments;
}

class LineChartPainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final double progress;

  LineChartPainter({
    required this.data,
    required this.color,
    this.progress = 1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final maxVal = data.reduce(max);
    final range = maxVal == 0 ? 1 : maxVal;

    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height -
          (data[i] / range) * size.height * 0.85 -
          size.height * 0.08;
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    final fill = Path()
      ..moveTo(points.first.dx, size.height)
      ..lineTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
      fill.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);
    fill.lineTo(points.last.dx, points.last.dy);
    fill.lineTo(points.last.dx, size.height);
    fill.close();

    // clip pour l'animation horizontale
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withOpacity(0.28), color.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fill, fillPaint);

    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, line);
    canvas.restore();

    // dernier point
    if (progress > 0.95) {
      canvas.drawCircle(points.last, 5, Paint()..color = color);
      canvas.drawCircle(
          points.last, 5, Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(covariant LineChartPainter old) =>
      old.progress != progress || old.data != data;
}
