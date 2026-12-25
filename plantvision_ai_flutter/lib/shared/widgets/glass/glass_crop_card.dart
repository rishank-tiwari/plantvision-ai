// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'glass_card.dart';

/// Vibrant V2 botanical crop card with layered tinted media header,
/// coordinated status indicator, and optional [imageAsset] photography slot.
class GlassCropCard extends StatelessWidget {
  const GlassCropCard({
    super.key,
    required this.name,
    required this.icon,
    required this.tint,
    required this.isMlSupported,
    required this.onTap,
    this.isSelected = false,
    this.subtitle,
    this.compact = false,
    this.showSelectionCheck = false,
    this.imageAsset,
  });

  final String name;
  final IconData icon;
  final Color tint;
  final bool isMlSupported;
  final VoidCallback onTap;
  final bool isSelected;
  final String? subtitle;
  final bool compact;
  final bool showSelectionCheck;
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final badgeBg = isMlSupported
        ? AppTheme.highlight
        : AppTheme.secondarySurface;
    final badgeFg = isMlSupported
        ? AppTheme.darkForestText
        : AppTheme.secondaryText;

    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      borderRadius: 20,
      opacity: 0.96,
      tintColor: isSelected ? const Color(0xFFECF4E4) : AppTheme.mainCard,
      borderColor: isSelected ? AppTheme.primaryGreen : AppTheme.cardBorder,
      borderWidth: isSelected ? 2.0 : 1.1,
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(19),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageAsset != null)
                    Image.asset(
                      imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              tint.withValues(alpha: 0.24),
                              tint.withValues(alpha: 0.08),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            icon,
                            size: compact ? 22 : 24,
                            color: tint,
                          ),
                        ),
                      ),
                    )
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            tint.withValues(alpha: 0.24),
                            tint.withValues(alpha: 0.08),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: compact ? 44 : 48,
                          height: compact ? 44 : 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.mainCard.withValues(alpha: 0.92),
                            border: Border.all(
                              color: tint.withValues(alpha: 0.45),
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: tint.withValues(alpha: 0.20),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            icon,
                            size: compact ? 22 : 24,
                            color: tint,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isMlSupported
                              ? AppTheme.primaryGreen.withValues(alpha: 0.25)
                              : AppTheme.cardBorder,
                        ),
                      ),
                      child: Text(
                        isMlSupported ? 'ML' : 'Info',
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: badgeFg,
                        ),
                      ),
                    ),
                  ),
                  if (showSelectionCheck && isSelected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.white,
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: compact ? 7 : 8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: compact ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppTheme.darkForestText,
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 12 : 11.5,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isMlSupported
                              ? AppTheme.brightLeafGreen
                              : AppTheme.secondaryAccent,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            color: AppTheme.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
