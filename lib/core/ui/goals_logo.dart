import 'package:flutter/material.dart';

/// Logo de Goals, igual al de goalssis.org (`favicon.svg`): círculo verde
/// azulado con una línea de tendencia ascendente.
class GoalsLogo extends StatelessWidget {
  const GoalsLogo({super.key, this.size = 64});

  final double size;

  static const circleColor = Color(0xFF1EA38C);
  static const lineColor = Color(0xFF0F172A);

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: const CustomPaint(painter: _LogoPainter()),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Coordenadas del SVG original (viewBox 64x64).
    final s = size.width / 64;
    canvas.drawCircle(
      Offset(32 * s, 32 * s),
      30 * s,
      Paint()..color = GoalsLogo.circleColor,
    );
    final path = Path()
      ..moveTo(14 * s, 42 * s)
      ..lineTo(24 * s, 30 * s)
      ..lineTo(32 * s, 36 * s)
      ..lineTo(46 * s, 18 * s);
    canvas.drawPath(
      path,
      Paint()
        ..color = GoalsLogo.lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
