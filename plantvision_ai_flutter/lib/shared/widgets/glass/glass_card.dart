import 'dart:ui';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Refined V2 frosted-ivory card: higher opacity, crisp visible border,
/// layered natural shadows, and restrained blur so text always pops.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = AppTheme.cardRadius,
    this.opacity = 0.92,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.1,
    this.enableBlur = false,
    this.blurSigma = 7.0,
    this.onTap,
    this.showShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double opacity;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;
  final bool enableBlur;
  final double blurSigma;
  final VoidCallback? onTap;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final baseTint = tintColor ?? AppTheme.mainCard;
    final effectiveBorder = borderColor ?? AppTheme.cardBorder;

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseTint.withValues(alpha: (opacity + 0.05).clamp(0.0, 0.98)),
            baseTint.withValues(alpha: (opacity - 0.05).clamp(0.0, 0.95)),
          ],
        ),
        border: Border.all(
          color: effectiveBorder,
          width: borderWidth,
        ),
      ),
      child: child,
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          splashColor: AppTheme.brightLeafGreen.withValues(alpha: 0.16),
          highlightColor: AppTheme.highlight.withValues(alpha: 0.18),
          onTap: onTap,
          child: content,
        ),
      );
    }

    if (enableBlur) {
      content = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: content,
        ),
      );
    } else {
      content = ClipRRect(
        borderRadius: radius,
        child: content,
      );
    }

    return Container(
      margin: margin,
      decoration: showShadow
          ? BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.darkForestText.withValues(alpha: 0.075),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
                BoxShadow(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            )
          : null,
      child: content,
    );
  }
}
