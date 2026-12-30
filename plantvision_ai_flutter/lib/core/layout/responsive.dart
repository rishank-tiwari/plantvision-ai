// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Viewport breakpoint classification for PlantVision AI responsive layouts.
///
/// - Mobile: `< 600px` (preserves the verified Android phone experience)
/// - Tablet: `600px – 1023px` (centered expanded cards & multi-column grids)
/// - Desktop: `>= 1024px` (left sidebar navigation & 2-column dashboard)
enum ViewportClass { mobile, tablet, desktop }

/// Shared responsive layout helpers using exact breakpoint thresholds.
class Responsive {
  const Responsive._();

  static const double tabletBreakpoint = 600;
  static const double desktopBreakpoint = 1024;
  static const double twoColumnReportBreakpoint = 1200;
  static const double wideDesktopBreakpoint = 1440;

  static const double tabletMaxContentWidth = 920;
  static const double scannerMaxContentWidth = 1100;
  static const double desktopMaxContentWidth = 1280;
  static const double secondaryPageMaxWidth = 960;

  static ViewportClass classForWidth(double width) {
    if (width >= desktopBreakpoint) return ViewportClass.desktop;
    if (width >= tabletBreakpoint) return ViewportClass.tablet;
    return ViewportClass.mobile;
  }

  static ViewportClass of(BuildContext context) =>
      classForWidth(MediaQuery.sizeOf(context).width);

  static bool isMobile(BuildContext context) =>
      of(context) == ViewportClass.mobile;

  static bool isTablet(BuildContext context) =>
      of(context) == ViewportClass.tablet;

  static bool isDesktop(BuildContext context) =>
      of(context) == ViewportClass.desktop;

  static double horizontalPadding(ViewportClass vp) {
    switch (vp) {
      case ViewportClass.mobile:
        return 16;
      case ViewportClass.tablet:
        return 24;
      case ViewportClass.desktop:
        return 32;
    }
  }

  static double bottomPadding(ViewportClass vp) =>
      vp == ViewportClass.desktop ? 36 : 114;

  static int cropGridColumnsForWidth(double availableWidth) {
    if (availableWidth >= 820) return 5;
    if (availableWidth >= 640) return 4;
    if (availableWidth >= 460) return 3;
    return 2;
  }
}

/// Centers content inside a capped [ConstrainedBox] on tablet/desktop while
/// passing through directly on mobile viewports.
class ResponsiveContentFrame extends StatelessWidget {
  const ResponsiveContentFrame({
    super.key,
    required this.child,
    this.maxWidth = Responsive.desktopMaxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
