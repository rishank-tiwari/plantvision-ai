// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Vibrant warm ivory & sunlit botanical backdrop with subtle foliage
/// silhouettes and natural lighting depth. GPU-cheap (no BackdropFilter here).
class BotanicalBackground extends StatelessWidget {
  const BotanicalBackground({
    super.key,
    required this.child,
    this.showBotanicalLines = true,
  });

  final Widget child;
  final bool showBotanicalLines;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFAF8EE),
            AppTheme.background,
            Color(0xFFE4EBDA),
          ],
          stops: [0.0, 0.48, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.highlight.withValues(alpha: 0.55),
                      AppTheme.highlight.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.brightLeafGreen.withValues(alpha: 0.24),
                      AppTheme.brightLeafGreen.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 120,
            left: -120,
            child: IgnorePointer(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.secondaryAccent.withValues(alpha: 0.14),
                      AppTheme.secondaryAccent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (showBotanicalLines)
            const Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _BotanicalFoliagePainter(),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _BotanicalFoliagePainter extends CustomPainter {
  const _BotanicalFoliagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final fillSoft = Paint()
      ..color = AppTheme.brightLeafGreen.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    final fillWarm = Paint()
      ..color = AppTheme.highlight.withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;

    final vein = Paint()
      ..color = AppTheme.primaryGreen.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    final leaf1 = Path()
      ..moveTo(size.width * 0.78, -10)
      ..quadraticBezierTo(
        size.width * 1.06,
        size.height * 0.06,
        size.width * 0.96,
        size.height * 0.20,
      )
      ..quadraticBezierTo(
        size.width * 0.70,
        size.height * 0.16,
        size.width * 0.78,
        -10,
      )
      ..close();
    canvas.drawPath(leaf1, fillWarm);
    canvas.drawPath(leaf1, vein);
    canvas.drawLine(
      Offset(size.width * 0.80, -4),
      Offset(size.width * 0.93, size.height * 0.17),
      vein,
    );

    final leaf2 = Path()
      ..moveTo(-14, size.height * 0.44)
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.36,
        size.width * 0.22,
        size.height * 0.50,
      )
      ..quadraticBezierTo(
        size.width * 0.06,
        size.height * 0.56,
        -14,
        size.height * 0.44,
      )
      ..close();
    canvas.drawPath(leaf2, fillSoft);
    canvas.drawPath(leaf2, vein);

    final leaf3 = Path()
      ..moveTo(size.width * 0.72, size.height * 0.98)
      ..quadraticBezierTo(
        size.width * 0.94,
        size.height * 0.80,
        size.width * 1.08,
        size.height * 0.92,
      )
      ..quadraticBezierTo(
        size.width * 0.96,
        size.height * 1.06,
        size.width * 0.72,
        size.height * 0.98,
      )
      ..close();
    canvas.drawPath(leaf3, fillSoft);
    canvas.drawPath(leaf3, vein);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
