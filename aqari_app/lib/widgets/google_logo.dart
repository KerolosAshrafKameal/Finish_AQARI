import 'package:flutter/material.dart';

/// Official multi-color Google "G" vector logo rendered with CustomPainter.
class GoogleLogoIcon extends StatelessWidget {
  final double size;

  const GoogleLogoIcon({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, h / 2);
    final double radius = (w < h ? w : h) * 0.42;
    final double strokeWidth = (w < h ? w : h) * 0.18;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    const double pi = 3.1415926535897932;

    // Red top-left / top arc
    canvas.drawArc(rect, -0.82 * pi, 0.56 * pi, false, arcPaint(const Color(0xFFEA4335)));
    // Yellow bottom-left arc
    canvas.drawArc(rect, 0.72 * pi, 0.46 * pi, false, arcPaint(const Color(0xFFFBBC05)));
    // Green bottom arc
    canvas.drawArc(rect, 0.22 * pi, 0.50 * pi, false, arcPaint(const Color(0xFF34A853)));
    // Blue right-bottom arc
    canvas.drawArc(rect, -0.04 * pi, 0.28 * pi, false, arcPaint(const Color(0xFF4285F4)));

    // Blue horizontal crossbar of the "G"
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        w * 0.50,
        h * 0.41,
        w * 0.41,
        strokeWidth * 0.95,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
