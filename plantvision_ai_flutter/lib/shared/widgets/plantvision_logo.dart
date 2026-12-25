// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Original geometric leaf-and-lens logo mark for PlantVision AI.
class PlantVisionLogo extends StatelessWidget {
  const PlantVisionLogo({
    super.key,
    this.size = 64,
    this.showBadgeBackground = true,
  });

  final double size;
  final bool showBadgeBackground;

  @override
  Widget build(BuildContext context) {
    final mark = CustomPaint(
      size: Size.square(showBadgeBackground ? size * 0.62 : size),
      painter: const _LeafLensPainter(),
    );

    if (!showBadgeBackground) return mark;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.brightLeafGreen, AppTheme.primaryGreen],
        ),
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(
          color: AppTheme.white.withValues(alpha: 0.72),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withValues(alpha: 0.28),
            blurRadius: size * 0.30,
            offset: Offset(0, size * 0.10),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: mark,
    );
  }
}

class _LeafLensPainter extends CustomPainter {
  const _LeafLensPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final leafPaint = Paint()
      ..color = AppTheme.highlight
      ..style = PaintingStyle.fill;

    final leafPath = Path()
      ..moveTo(w * 0.18, h * 0.82)
      ..quadraticBezierTo(w * 0.08, h * 0.28, w * 0.78, h * 0.16)
      ..quadraticBezierTo(w * 0.88, h * 0.72, w * 0.26, h * 0.84)
      ..close();
    canvas.drawPath(leafPath, leafPaint);

    final veinPaint = Paint()
      ..color = AppTheme.darkForestText
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.072
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.24, h * 0.78),
      Offset(w * 0.64, h * 0.34),
      veinPaint,
    );

    final bracketPaint = Paint()
      ..color = AppTheme.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.072
      ..strokeCap = StrokeCap.round;
    final len = w * 0.20;

    canvas.drawLine(
      Offset(w * 0.05, h * 0.22),
      Offset(w * 0.05, h * 0.05),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(w * 0.05, h * 0.05),
      Offset(w * 0.05 + len, h * 0.05),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(w * 0.95, h * 0.78),
      Offset(w * 0.95, h * 0.95),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(w * 0.95, h * 0.95),
      Offset(w * 0.95 - len, h * 0.95),
      bracketPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
