import 'package:flutter/material.dart';

/// A dependency-free area chart for the "what if you kept it" projection.
class SparkChart extends StatelessWidget {
  const SparkChart({
    super.key,
    required this.data,
    required this.color,
    this.height = 96,
  });

  final List<double> data;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _SparkPainter(data, color)),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.data, this.color);

  final List<double> data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2 || size.width <= 0 || size.height <= 0) return;

    var min = data.first;
    var max = data.first;
    for (final value in data) {
      if (value < min) min = value;
      if (value > max) max = value;
    }
    final range = (max - min).abs() < 1e-6 ? 1.0 : max - min;
    const padTop = 10.0;
    const padBottom = 6.0;
    final usable = size.height - padTop - padBottom;

    final points = <Offset>[];
    for (var i = 0; i < data.length; i++) {
      final x = size.width * (i / (data.length - 1));
      final norm = (data[i] - min) / range;
      final y = padTop + usable * (1 - norm);
      points.add(Offset(x, y));
    }

    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      line.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    final fill = Path.from(line)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color.withValues(alpha: 0.28),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // End marker
    final end = points.last;
    canvas.drawCircle(
      end,
      5.5,
      Paint()..color = color.withValues(alpha: 0.22),
    );
    canvas.drawCircle(end, 2.6, Paint()..color = color);

    // Baseline
    final baseline = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      baseline,
    );
  }

  @override
  bool shouldRepaint(covariant _SparkPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.data.length != data.length ||
        (oldDelegate.data.isNotEmpty &&
            data.isNotEmpty &&
            oldDelegate.data.last != data.last);
  }
}
