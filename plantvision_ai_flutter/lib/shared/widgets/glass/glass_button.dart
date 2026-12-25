// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

enum GlassButtonVariant { primary, secondary, danger }

/// Accessible (min 50dp) vibrant emerald or crisp ivory button with tactile
/// pressed-state scale animation.
class GlassButton extends StatefulWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = GlassButtonVariant.primary,
    this.expand = false,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GlassButtonVariant variant;
  final bool expand;
  final bool isLoading;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final radius = BorderRadius.circular(AppTheme.buttonRadius);

    Color fg;
    BoxDecoration decoration;

    switch (widget.variant) {
      case GlassButtonVariant.primary:
        fg = AppTheme.white;
        decoration = BoxDecoration(
          borderRadius: radius,
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF338754), AppTheme.primaryGreen],
                )
              : null,
          color: enabled ? null : AppTheme.cardBorder,
          border: Border.all(
            color: enabled
                ? AppTheme.white.withValues(alpha: 0.28)
                : AppTheme.cardBorder,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        );
      case GlassButtonVariant.secondary:
        fg = enabled ? AppTheme.darkForestText : AppTheme.secondaryText;
        decoration = BoxDecoration(
          borderRadius: radius,
          color: enabled
              ? AppTheme.mainCard
              : AppTheme.secondarySurface.withValues(alpha: 0.6),
          border: Border.all(
            color: enabled
                ? AppTheme.primaryGreen.withValues(alpha: 0.35)
                : AppTheme.cardBorder,
            width: 1.2,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppTheme.darkForestText.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        );
      case GlassButtonVariant.danger:
        fg = enabled ? AppTheme.error : AppTheme.secondaryText;
        decoration = BoxDecoration(
          borderRadius: radius,
          color: AppTheme.error.withValues(alpha: enabled ? 0.10 : 0.05),
          border: Border.all(
            color: AppTheme.error.withValues(alpha: enabled ? 0.42 : 0.20),
          ),
        );
    }

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          ),
          const SizedBox(width: 10),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 19, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: enabled ? fg : fg.withValues(alpha: 0.65),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    return AnimatedScale(
      scale: (_pressed && enabled) ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        width: widget.expand ? double.infinity : null,
        decoration: decoration,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: enabled ? widget.onPressed : null,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
