import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/services/offline_disease_report_service.dart';
import '../../core/services/plant_ml_service.dart';
import '../../core/theme/app_theme.dart';
import 'glass/glass.dart';

/// Shared offline-first Plant Disease Report renderer preserving PlantVision AI's
/// soft-green glassmorphism design system.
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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusColor = _statusColor();
    final confText = report.predictionConfidence != null
        ? '${(report.predictionConfidence! * 100).toStringAsFixed(1)}%'
        : 'N/A';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (imageBytes != null) ...[
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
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
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.memory(imageBytes!, fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (qualityWarning != null && qualityWarning!.trim().isNotEmpty)
          _StatusBanner(
            icon: Icons.wb_sunny_outlined,
            title: 'Image Quality Warning',
            message: qualityWarning!,
            color: AppTheme.warning,
          ),

        if (report.uncertaintyNote != null &&
            report.uncertaintyNote!.trim().isNotEmpty &&
            report.reportState != OfflineReportState.confident)
          _StatusBanner(
            icon: report.reportState == OfflineReportState.unavailable
                ? Icons.memory_outlined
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
            message: report.uncertaintyNote!,
            color: (report.reportState == OfflineReportState.unavailable ||
                    report.reportState == OfflineReportState.unsupported)
                ? AppTheme.error
                : AppTheme.warning,
          ),

        // Summary Header Card
        GlassCard(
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
                  _BadgeChip(
                    label: _statusLabel(),
                    color: statusColor,
                  ),
                  _BadgeChip(
                    label: 'Offline • Local',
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
              const SizedBox(height: 10),
              Text(
                'Model: ${report.modelName} • ${report.modelVersion}  |  KB: ${report.knowledgeBaseVersion}',
                style: textTheme.labelSmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Top-3 Predictions Card
        if (report.topPredictions.isNotEmpty) ...[
          GlassCard(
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
                    label: PlantMLService.formatLabel(
                      report.topPredictions[i].label,
                    ),
                    confidence: report.topPredictions[i].confidence,
                    highlighted:
                        i == 0 &&
                        report.reportState == OfflineReportState.confident,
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
          ),
          const SizedBox(height: 12),
        ],

        // Expandable Report Sections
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

        if (footerActions != null) ...[
          const SizedBox(height: 10),
          footerActions!,
        ],
      ],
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
