// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/layout/responsive.dart';

/// Shared responsive container for all PlantVision AI onboarding steps.
///
/// Reuses [Responsive] breakpoints (`< 600` mobile, `600–1023` tablet,
/// `>= 1024` desktop) so none of the onboarding steps stretch edge-to-edge on
/// wide desktop browsers while keeping mobile layouts untouched.
class OnboardingResponsiveFrame extends StatelessWidget {
  const OnboardingResponsiveFrame({
    super.key,
    required this.child,
    this.maxWidth = defaultMaxWidth,
    this.horizontalPadding,
  });

  /// Standard maximum width for single-column onboarding steps (Steps 1, 2, 3, 5).
  static const double defaultMaxWidth = 760;

  /// Wider maximum width for multi-column crop grid selection (Step 4).
  static const double wideMaxWidth = 960;

  final Widget child;
  final double maxWidth;
  final double? horizontalPadding;

  static double paddingForViewport(ViewportClass vp) {
    switch (vp) {
      case ViewportClass.mobile:
        return 20;
      case ViewportClass.tablet:
        return 28;
      case ViewportClass.desktop:
        return 32;
    }
  }

  /// Responsive column count for Step 4 (`CropSelectionScreen`).
  ///
  /// - Mobile (`< 600px`): 2 columns (touch-friendly)
  /// - Tablet (`600–1023px`): 3 columns
  /// - Desktop (`>= 1024px`): 4 columns (`1024–1199px`) or 5 columns (`>= 1200px`)
  static int cropColumnsForViewport(double viewportWidth) {
    if (viewportWidth >= 1200) return 5;
    if (viewportWidth >= Responsive.desktopBreakpoint) return 4;
    if (viewportWidth >= Responsive.tabletBreakpoint) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final vp = Responsive.classForWidth(constraints.maxWidth);
        final padH = horizontalPadding ?? paddingForViewport(vp);
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: padH),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Vertically scrollable single-column onboarding layout that anchors the
/// primary bottom action cleanly when viewport height allows, and scrolls
/// gracefully without overflow on short laptop screens (`1366×768`).
class OnboardingStepScaffold extends StatelessWidget {
  const OnboardingStepScaffold({
    super.key,
    required this.bodyChildren,
    required this.footer,
    this.maxWidth = OnboardingResponsiveFrame.defaultMaxWidth,
    this.topAction,
    this.topSpacing = 12,
  });

  final List<Widget> bodyChildren;
  final Widget footer;
  final double maxWidth;
  final Widget? topAction;
  final double topSpacing;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: OnboardingResponsiveFrame(
        maxWidth: maxWidth,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = Responsive.of(context) == ViewportClass.desktop;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                0,
                isDesktop ? 24 : topSpacing,
                0,
                24,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      (constraints.maxHeight -
                              (isDesktop ? 48 : topSpacing + 24))
                          .clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: isDesktop
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (topAction != null) ...[
                          topAction!,
                          const SizedBox(height: 8),
                        ],
                        ...bodyChildren,
                      ],
                    ),
                    SizedBox(height: isDesktop ? 28 : 24),
                    footer,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
