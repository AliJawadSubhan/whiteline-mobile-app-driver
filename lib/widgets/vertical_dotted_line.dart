import 'package:customerapp/utils/app_theme.dart';
import 'package:flutter/material.dart';

class VerticalDottedLine extends StatelessWidget {
  final double? height;
  final Color color;
  final bool showCenterDot;

  const VerticalDottedLine({
    super.key,
    this.height,
    this.color = const Color(0xFFE4F6FA),
    this.showCenterDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = CustomPaint(
      painter: _VerticalDottedPainter(
        color: color,
        showCenterDot: showCenterDot,
      ),
    );

    // If height is provided, behave exactly as before.
    if (height != null) {
      return SizedBox(height: height, width: 20, child: child);
    }

    // Otherwise fill the available height.
    return SizedBox(width: 20, child: SizedBox.expand(child: child));
  }
}

class _VerticalDottedPainter extends CustomPainter {
  final Color color;
  final bool showCenterDot;

  _VerticalDottedPainter({required this.color, required this.showCenterDot});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade500
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    const dashHeight = 2;
    const dashSpace = 2.3;

    final centerY = size.height / 2;
    final centerX = size.width / 2;

    double startY = 0;

    // Draw vertical dotted line
    while (startY < size.height) {
      canvas.drawLine(
        Offset(centerX, startY),
        Offset(centerX, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }

    // Draw center dot only if enabled
    if (showCenterDot) {
      canvas.drawCircle(
        Offset(centerX, centerY),
        3.5,
        Paint()..color = AppTheme.primary,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VerticalDottedPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.showCenterDot != showCenterDot;
  }
}
