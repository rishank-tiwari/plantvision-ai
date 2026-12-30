import 'package:flutter/foundation.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/layout/responsive.dart';
import '../../core/services/offline_disease_report_service.dart';
import '../../core/services/plant_ml_service.dart';
import '../../core/theme/app_theme.dart';
import 'glass/glass.dart';

/// Shared offline-first Plant Disease Report renderer preserving PlantVision AI's
/// soft-green glassmorphism design system across mobile, tablet, and desktop.
///
/// - Desktop (`>= 1200px` viewport): balanced two-column dashboard with a
///   height-capped `BoxFit.contain` leaf preview on the left and diagnosis
///   summary + expandable sections on the right.
/// - Tablet (`600–1199px`): stacked layout with controlled image height so the
///   diagnosis summary appears near the top.
/// - Mobile (`< 600px`): compact stacked layout keeping all sections scrollable.
class OfflineReportView extends StatelessWidget {
  const OfflineReportView({
    super.key,
    required this.report,
    this.imageBytes,
    this.qualityWarning,
    this.footerActions,
  });

  final OfflineDiseaseReport report;
  final Uint8List? imageBytes;
  final String? qualityWarning;
  final Widget? footerActions;

  Color _statusColor() {
    switch (report.reportState) {
      case OfflineReportState.confident:
        return report.isHealthy ? AppTheme.emerald : AppTheme.warning;
      case OfflineReportState.lowConfidence:
      case OfflineReportState.ambiguous:
        return AppTheme.warning;
      case OfflineReportState.unsupported:
      case OfflineReportState.unavailable:
        return AppTheme.error;
    }
  }

  String _statusLabel() {
    switch (report.reportState) {
      case OfflineReportState.confident:
        return report.isHealthy ? 'Healthy Leaf' : 'Attention Needed';
      case OfflineReportState.lowConfidence:
        return 'Uncertain (Low Confidence)';
      case OfflineReportState.ambiguous:
        return 'Ambiguous Match';
      case OfflineReportState.unsupported:
        return 'Unsupported / Non-Leaf';
      case OfflineReportState.unavailable:
        return 'Unavailable';
    }
  }

  String _effectiveUncertaintyNote() {
    final existing = report.uncertaintyNote?.trim() ?? '';
    if (existing.isNotEmpty) {
      if (report.reportState == OfflineReportState.unavailable &&
          kIsWeb &&
          !existing.contains(
            'On-device ML diagnosis runs natively on Android devices.',
          )) {
        return '$existing On-device ML diagnosis runs natively on Android devices.';
      }
      return existing;
    }
    if (report.reportState == OfflineReportState.unavailable && kIsWeb) {
      return 'On-device ML diagnosis runs natively on Android devices.';
    }
    return '';
  }

  Widget _buildImageCard({required double maxHeight, double minHeight = 180}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppTheme.glassSurface.withValues(alpha: 0.48),
        border: Border.all(color: AppTheme.mint.withValues(alpha: 0.24)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkForestGreen.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: minHeight,
            maxHeight: maxHeight,
          ),
          child: SizedBox(
            width: double.infinity,
            child: imageBytes != null
                ? ColoredBox(
                    color: AppTheme.primarySurface.withValues(alpha: 0.65),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.memory(
                        imageBytes!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const _MissingImageTile(
                          label: 'Preview could not be rendered',
                        ),
                      ),
                    ),
                  )
                : const _MissingImageTile(label: 'No image preview attached'),
          ),
        ),
      ),
    );
  }

  Widget _buildBanners() {
    final uncertaintyNote = _effectiveUncertaintyNote();
    final showUncertainty =
        uncertaintyNote.isNotEmpty &&
        report.reportState != OfflineReportState.confident;
    final hasQuality =
        qualityWarning != null && qualityWarning!.trim().isNotEmpty;

    if (!hasQuality && !showUncertainty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasQuality)
          _StatusBanner(
            icon: Icons.wb_sunny_outlined,
            title: 'Image Quality Warning',
            message: qualityWarning!,
            color: AppTheme.warning,
          ),
        if (showUncertainty)
          _StatusBanner(
            icon: report.reportState == OfflineReportState.unavailable
                ? (kIsWeb
                      ? Icons.phone_android_outlined
                      : Icons.memory_outlined)
                : (report.reportState == OfflineReportState.unsupported
                      ? Icons.block_rounded
                      : Icons.help_outline_rounded),
            title: report.reportState == OfflineReportState.lowConfidence
                ? 'Uncertain Diagnosis — Retake Recommended'
                : (report.reportState == OfflineReportState.ambiguous
                      ? 'Ambiguous Prediction — Compare Top-3 Matches'
                      : (report.reportState == OfflineReportState.unsupported
                            ? 'Unsupported Image — No Diagnosis Issued'
                            : 'On-Device Diagnosis Unavailable')),
            message: uncertaintyNote,
            color:
                (report.reportState == OfflineReportState.unavailable ||
                    report.reportState == OfflineReportState.unsupported)
                ? AppTheme.error
                : AppTheme.warning,
          ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusColor = _statusColor();
    final confText = report.predictionConfidence != null
        ? '${(report.predictionConfidence! * 100).toStringAsFixed(1)}%'
        : 'N/A';

    return GlassCard(
      enableBlur: true,
      opacity: 0.50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.offline_bolt_outlined,
                color: AppTheme.emerald,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Plant Disease Report — On-Device AI',
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _BadgeChip(label: _statusLabel(), color: statusColor),
              _BadgeChip(
                label:
                    report.reportState == OfflineReportState.unavailable &&
                        kIsWeb
                    ? 'Web Preview'
                    : 'Offline • Local',
                color: AppTheme.mint,
              ),
              if (report.predictionConfidence != null)
                _BadgeChip(
                  label: 'Confidence: $confText',
                  color: AppTheme.emerald,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            report.cropName,
            style: textTheme.labelLarge?.copyWith(color: AppTheme.mint),
          ),
          const SizedBox(height: 2),
          Text(report.diseaseName, style: textTheme.headlineSmall),
          if (report.reportState == OfflineReportState.lowConfidence) ...[
            const SizedBox(height: 8),
            Text(
              'A reliability or image-quality check flagged this scan. Treat the reference guidance below as informational only until confirmed with a clearer single-leaf photo or expert.',
              style: textTheme.bodySmall?.copyWith(color: AppTheme.warning),
            ),
          ],
          if (report.reportState == OfflineReportState.unavailable &&
              kIsWeb) ...[
            const SizedBox(height: 8),
            Text(
              'On-device ML diagnosis runs natively on Android devices.',
              style: textTheme.bodySmall?.copyWith(color: AppTheme.error),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'Model: ${report.modelName} • ${report.modelVersion}  |  KB: ${report.knowledgeBaseVersion}',
            style: textTheme.labelSmall,
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionsCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart_rounded, color: AppTheme.emerald),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Top-3 Model Predictions (38-Class)',
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < report.topPredictions.length; i++) ...[
            _PredictionBar(
              label: PlantMLService.formatLabel(report.topPredictions[i].label),
              confidence: report.topPredictions[i].confidence,
              highlighted:
                  i == 0 && report.reportState == OfflineReportState.confident,
            ),
            if (i < report.topPredictions.length - 1)
              const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          Text(
            'Note: Confidence is relative model probability across 38 classes — not diagnostic certainty or disease severity.',
            style: textTheme.labelSmall?.copyWith(
              color: AppTheme.secondaryText.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSectionCards(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return [
      if (report.diseaseOverview.isNotEmpty)
        _ReportSectionCard(
          icon: Icons.info_outline_rounded,
          title: 'Disease Overview',
          initiallyExpanded: true,
          child: Text(report.diseaseOverview, style: textTheme.bodyMedium),
        ),
      if (report.symptoms.isNotEmpty)
        _ReportSectionCard(
          icon: Icons.visibility_outlined,
          title: 'Common Symptoms',
          initiallyExpanded: true,
          child: _BulletList(items: report.symptoms),
        ),
      if (report.possibleCauses.isNotEmpty ||
          report.pathogenInformation.isNotEmpty)
        _ReportSectionCard(
          icon: Icons.biotech_outlined,
          title: 'Causes & Pathogen Information',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (report.pathogenInformation.isNotEmpty) ...[
                Text(
                  report.pathogenInformation,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.mint,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (report.possibleCauses.isNotEmpty)
                _BulletList(items: report.possibleCauses),
            ],
          ),
        ),
      if (report.favorableConditions.isNotEmpty ||
          report.spreadInformation.isNotEmpty)
        _ReportSectionCard(
          icon: Icons.cloud_outlined,
          title: 'Favorable Conditions & Spread',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (report.favorableConditions.isNotEmpty) ...[
                Text(
                  'Conditions',
                  style: textTheme.labelLarge?.copyWith(color: AppTheme.mint),
                ),
                const SizedBox(height: 4),
                Text(report.favorableConditions, style: textTheme.bodySmall),
                const SizedBox(height: 10),
              ],
              if (report.spreadInformation.isNotEmpty) ...[
                Text(
                  'How It Spreads',
                  style: textTheme.labelLarge?.copyWith(color: AppTheme.mint),
                ),
                const SizedBox(height: 4),
                Text(report.spreadInformation, style: textTheme.bodySmall),
              ],
            ],
          ),
        ),
      if (report.managementRecommendations.isNotEmpty)
        _ReportSectionCard(
          icon: Icons.medical_services_outlined,
          title: 'Management Recommendations',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (report.immediateManagement.isNotEmpty) ...[
                Text(
                  'Immediate Actions',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppTheme.emerald,
                  ),
                ),
                const SizedBox(height: 6),
                _BulletList(items: report.immediateManagement),
              ],
              if (report.longTermManagement.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Long-Term Management',
                  style: textTheme.labelLarge?.copyWith(color: AppTheme.mint),
                ),
                const SizedBox(height: 6),
                _BulletList(items: report.longTermManagement),
              ],
            ],
          ),
        ),
      if (report.prevention.isNotEmpty)
        _ReportSectionCard(
          icon: Icons.shield_outlined,
          title: 'Prevention',
          child: _BulletList(items: report.prevention),
        ),
      if (report.monitoringGuidance.isNotEmpty)
        _ReportSectionCard(
          icon: Icons.track_changes_outlined,
          title: 'Recovery & Monitoring',
          child: Text(report.monitoringGuidance, style: textTheme.bodyMedium),
        ),
      if (report.expertAdvice.isNotEmpty)
        _ReportSectionCard(
          icon: Icons.support_agent_outlined,
          title: 'When to Consult Experts',
          accentColor: AppTheme.warning,
          child: Text(report.expertAdvice, style: textTheme.bodyMedium),
        ),
      _ReportSectionCard(
        icon: Icons.menu_book_outlined,
        title: 'Sources & Diagnosis Limitations',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (report.sourceReferences.isNotEmpty) ...[
              Text(
                'Agricultural References',
                style: textTheme.labelLarge?.copyWith(color: AppTheme.mint),
              ),
              const SizedBox(height: 6),
              _BulletList(items: report.sourceReferences),
              const SizedBox(height: 12),
            ],
            Text(
              'Model Limitations',
              style: textTheme.labelLarge?.copyWith(color: AppTheme.warning),
            ),
            const SizedBox(height: 6),
            _BulletList(items: report.diagnosisLimitations),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportWidth = MediaQuery.sizeOf(context).width;
        final isDesktopTwoCol =
            viewportWidth >= Responsive.twoColumnReportBreakpoint &&
            constraints.maxWidth >= 960;
        final isTablet =
            !isDesktopTwoCol && viewportWidth >= Responsive.tabletBreakpoint;

        if (isDesktopTwoCol) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildImageCard(maxHeight: 440, minHeight: 240),
                    if (report.topPredictions.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _buildPredictionsCard(context),
                    ],
                    if (footerActions != null) ...[
                      const SizedBox(height: 14),
                      footerActions!,
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildBanners(),
                    _buildSummaryCard(context),
                    const SizedBox(height: 12),
                    ..._buildSectionCards(context),
                  ],
                ),
              ),
            ],
          );
        }

        final stackedImageMaxHeight = isTablet ? 320.0 : 280.0;
        final gap = isTablet ? 14.0 : 12.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (imageBytes != null) ...[
              _buildImageCard(
                maxHeight: stackedImageMaxHeight,
                minHeight: 160,
              ),
              SizedBox(height: gap),
            ],
            _buildBanners(),
            _buildSummaryCard(context),
            SizedBox(height: gap),
            if (report.topPredictions.isNotEmpty) ...[
              _buildPredictionsCard(context),
              SizedBox(height: gap),
            ],
            ..._buildSectionCards(context),
            if (footerActions != null) ...[
              const SizedBox(height: 8),
              footerActions!,
            ],
          ],
        );
      },
    );
  }
}

class _MissingImageTile extends StatelessWidget {
  const _MissingImageTile({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      color: AppTheme.primarySurface.withValues(alpha: 0.5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.eco_outlined,
            size: 46,
            color: AppTheme.mint.withValues(alpha: 0.75),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportSectionCard extends StatelessWidget {
  const _ReportSectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.accentColor = AppTheme.emerald,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final bool initiallyExpanded;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Icon(icon, color: accentColor, size: 22),
          iconColor: accentColor,
          collapsedIconColor: AppTheme.secondaryText,
          title: Text(title, style: textTheme.titleSmall),
          children: [Align(alignment: Alignment.centerLeft, child: child)],
        ),
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6, right: 8),
                  child: Icon(Icons.circle, size: 6, color: AppTheme.mint),
                ),
                Expanded(child: Text(item, style: textTheme.bodySmall)),
              ],
            ),
          ),
      ],
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      opacity: 0.28,
      tintColor: color,
      borderColor: color.withValues(alpha: 0.48),
      showShadow: false,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(color: color),
                ),
                const SizedBox(height: 2),
                Text(message, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PredictionBar extends StatelessWidget {
  const _PredictionBar({
    required this.label,
    required this.confidence,
    required this.highlighted,
  });

  final String label;
  final double confidence;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final pct = (confidence * 100).toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$pct%',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: highlighted ? AppTheme.emerald : AppTheme.secondaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: confidence.clamp(0.0, 1.0),
            minHeight: 8,
            color: highlighted ? AppTheme.emerald : AppTheme.mint,
            backgroundColor: AppTheme.mint.withValues(alpha: 0.14),
          ),
        ),
      ],
    );
  }
}
