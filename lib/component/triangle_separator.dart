import 'package:flutter/material.dart';

class TriangleSeparatorPainter extends CustomPainter {
  final bool isHorizontal;
  final Color color;

  TriangleSeparatorPainter({
    required this.isHorizontal,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    if (isHorizontal) {
      // Horizontal triangle separator (top and bottom points)
      final path = Path()
        ..moveTo(0, size.height)
        ..lineTo(size.width / 2, 0)
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, paint);
    } else {
      // Vertical triangle separator (left and right points)
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, size.height / 2)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TriangleSeparator extends StatelessWidget {
  final bool isHorizontal;
  final Color color;
  final double size;

  const TriangleSeparator({
    super.key,
    required this.isHorizontal,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: isHorizontal
          ? Size(double.infinity, size)
          : Size(size, double.infinity),
      painter: TriangleSeparatorPainter(
        isHorizontal: isHorizontal,
        color: color,
      ),
    );
  }
}
