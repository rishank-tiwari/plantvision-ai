// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Bold V2 section header with botanical green accent bar and action pill.
class GlassSectionHeader extends StatelessWidget {
  const GlassSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.brightLeafGreen, AppTheme.primaryGreen],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              color: AppTheme.darkForestText,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (actionLabel != null)
          onAction != null
              ? InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onAction,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppTheme.highlight.withValues(alpha: 0.55),
                      border: Border.all(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Text(
                      actionLabel!,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppTheme.darkForestText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppTheme.secondarySurface,
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Text(
                    actionLabel!,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppTheme.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
      ],
    );
  }
}
