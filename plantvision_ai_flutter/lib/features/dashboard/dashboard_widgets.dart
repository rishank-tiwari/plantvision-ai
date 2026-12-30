import 'dart:io';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/offline_disease_report_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../scanner/offline_scan_history_store.dart';
import '../scanner/scan_history_provider.dart';

/// Prominent rich-emerald Scan a Plant hero card with tactile pressed-state
/// scale animation. Clearly serves as the primary visual focus.
class ScanPlantHeroCard extends StatefulWidget {
  const ScanPlantHeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onTap;

  @override
  State<ScanPlantHeroCard> createState() => _ScanPlantHeroCardState();
}

class _ScanPlantHeroCardState extends State<ScanPlantHeroCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(26);

    return AnimatedScale(
      scale: _pressed ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF338754),
              AppTheme.primaryGreen,
              AppTheme.darkForestText,
            ],
            stops: [0.0, 0.52, 1.0],
          ),
          border: Border.all(
            color: AppTheme.highlight.withValues(alpha: 0.38),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryGreen.withValues(alpha: 0.32),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              // Subtle sunlit highlight glow top-right
              Positioned(
                top: -42,
                right: -36,
                child: IgnorePointer(
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppTheme.highlight.withValues(alpha: 0.34),
                          AppTheme.highlight.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: radius,
                  onTap: widget.onTap,
                  onTapDown: (_) => setState(() => _pressed = true),
                  onTapUp: (_) => setState(() => _pressed = false),
                  onTapCancel: () => setState(() => _pressed = false),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                color: AppTheme.white.withValues(alpha: 0.18),
                                border: Border.all(
                                  color: AppTheme.white.withValues(alpha: 0.34),
                                ),
                              ),
                              child: const Icon(
                                Icons.photo_camera_rounded,
                                color: AppTheme.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    style: textTheme.headlineSmall?.copyWith(
                                      color: AppTheme.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    widget.subtitle,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppTheme.primarySurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.darkForestText.withValues(
                                  alpha: 0.18,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.document_scanner_rounded,
                                size: 19,
                                color: AppTheme.primaryGreen,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.ctaLabel,
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppTheme.darkForestText,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays real offline scan statistics only — never fabricates health scores.
class HealthOverviewCard extends StatelessWidget {
  const HealthOverviewCard({
    super.key,
    required this.historyAsync,
    required this.isHindi,
    this.onRetry,
  });

  final AsyncValue<List<OfflineScanRecord>> historyAsync;
  final bool isHindi;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return historyAsync.when(
      loading: () => const GlassCard(
        child: SizedBox(
          height: 56,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: AppTheme.primaryGreen,
            ),
          ),
        ),
      ),
      error: (_, _) => GlassCard(
        child: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppTheme.error,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isHindi
                    ? 'ऑफ़लाइन स्वास्थ्य आँकड़े लोड नहीं हो सके।'
                    : 'Could not load offline scan stats.',
                style: textTheme.bodySmall,
              ),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text(isHindi ? 'पुनः प्रयास' : 'Retry'),
              ),
          ],
        ),
      ),
      data: (records) {
        if (records.isEmpty) {
          return GlassCard(
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: AppTheme.highlight.withValues(alpha: 0.6),
                  ),
                  child: const Icon(
                    Icons.eco_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isHindi
                        ? 'अभी कोई ऑफ़लाइन स्कैन नहीं है। पहला स्कैन करने पर यहाँ वास्तविक आँकड़े दिखेंगे।'
                        : 'No offline scans recorded yet. Stats appear automatically after your first scan.',
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          );
        }

        final totalCount = records.length;
        final healthyCount = records.where((r) => r.isHealthy).length;
        final uncertainCount = records.where((r) => r.isUncertain).length;
        final attentionCount = records
            .where(
              (r) =>
                  r.report.reportState == OfflineReportState.confident &&
                  !r.isHealthy,
            )
            .length;
        return GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            children: [
              _StatCell(
                value: '$totalCount',
                label: isHindi ? 'कुल स्कैन' : 'Scans',
                color: AppTheme.darkForestText,
                dotColor: AppTheme.primaryGreen,
              ),
              _VerticalDivider(),
              _StatCell(
                value: '$healthyCount',
                label: isHindi ? 'स्वस्थ' : 'Healthy',
                color: AppTheme.primaryGreen,
                dotColor: AppTheme.brightLeafGreen,
              ),
              _VerticalDivider(),
              _StatCell(
                value: '$attentionCount',
                label: isHindi ? 'ध्यान दें' : 'Attention',
                color: AppTheme.warning,
                dotColor: AppTheme.secondaryAccent,
              ),
              _VerticalDivider(),
              _StatCell(
                value: '$uncertainCount',
                label: isHindi ? 'अनिश्चित' : 'Uncertain',
                color: AppTheme.secondaryText,
                dotColor: AppTheme.highlight,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: AppTheme.cardBorder,
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.value,
    required this.label,
    required this.color,
    required this.dotColor,
  });

  final String value;
  final String label;
  final Color color;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppTheme.secondaryText,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class QuickActionTile extends StatelessWidget {
  const QuickActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tint.withValues(alpha: 0.24),
                  tint.withValues(alpha: 0.12),
                ],
              ),
              border: Border.all(color: tint.withValues(alpha: 0.35)),
            ),
            child: Icon(icon, size: 21, color: tint),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    color: AppTheme.darkForestText,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppTheme.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Recent persisted local offline scans section (zero network calls).
class RecentScansSection extends StatelessWidget {
  const RecentScansSection({
    super.key,
    required this.historyAsync,
    required this.isHindi,
    required this.onOpenScanner,
    required this.onOpenDetail,
    this.onRetry,
  });

  final AsyncValue<List<OfflineScanRecord>> historyAsync;
  final bool isHindi;
  final VoidCallback onOpenScanner;
  final ValueChanged<OfflineScanRecord> onOpenDetail;
  final VoidCallback? onRetry;

  Color _badgeColor(OfflineScanRecord record) {
    switch (record.report.reportState) {
      case OfflineReportState.confident:
        return record.isHealthy ? AppTheme.emerald : AppTheme.warning;
      case OfflineReportState.lowConfidence:
      case OfflineReportState.ambiguous:
        return AppTheme.warning;
      case OfflineReportState.unsupported:
      case OfflineReportState.unavailable:
        return AppTheme.error;
    }
  }

  String _badgeLabel(OfflineScanRecord record) {
    switch (record.report.reportState) {
      case OfflineReportState.confident:
        return record.isHealthy
            ? (isHindi ? 'स्वस्थ' : 'Healthy')
            : (isHindi ? 'ध्यान दें' : 'Attention');
      case OfflineReportState.lowConfidence:
        return isHindi ? 'कम विश्वास' : 'Low Conf.';
      case OfflineReportState.ambiguous:
        return isHindi ? 'अनिश्चित' : 'Ambiguous';
      case OfflineReportState.unsupported:
        return isHindi ? 'असमर्थित' : 'Unsupported';
      case OfflineReportState.unavailable:
        return isHindi ? 'अनुपलब्ध' : 'Unavailable';
    }
  }

  Widget _thumbnailPlaceholder() {
    return Container(
      color: AppTheme.secondarySurface,
      child: const Icon(
        Icons.eco_outlined,
        color: AppTheme.primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return historyAsync.when(
      loading: () => const GlassCard(
        child: SizedBox(
          height: 64,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: AppTheme.primaryGreen,
            ),
          ),
        ),
      ),
      error: (_, _) => GlassCard(
        child: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppTheme.error,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isHindi
                    ? 'हाल के ऑफ़लाइन स्कैन लोड नहीं हो सके।'
                    : 'Could not load recent offline scans.',
                style: textTheme.bodySmall,
              ),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text(isHindi ? 'पुनः प्रयास' : 'Retry'),
              ),
          ],
        ),
      ),
      data: (records) {
        if (records.isEmpty) {
          return GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: AppTheme.highlight.withValues(alpha: 0.65),
                      ),
                      child: const Icon(
                        Icons.history_outlined,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHindi ? 'अभी कोई स्कैन नहीं' : 'No scans yet',
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isHindi
                                ? 'पत्ती स्कैन करते ही ऑफ़लाइन रिपोर्ट यहाँ सहेजी जाएगी।'
                                : 'Scan a leaf to save your first offline diagnosis report here.',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GlassButton(
                  label: isHindi ? 'पौधा स्कैन करें' : 'Scan Plant',
                  icon: Icons.photo_camera_outlined,
                  expand: true,
                  onPressed: onOpenScanner,
                ),
              ],
            ),
          );
        }

        final recent = records.take(3).toList(growable: false);
        return Column(
          children: [
            for (final rec in recent) ...[
              Builder(
                builder: (_) {
                  final rep = rec.report;
                  final statusColor = _badgeColor(rec);
                  final confPct = rep.predictionConfidence != null
                      ? '${(rep.predictionConfidence! * 100).toStringAsFixed(1)}%'
                      : '—';
                  final imgPath = rec.localImagePath;
                  final hasFile =
                      !kIsWeb &&
                      imgPath != null &&
                      imgPath.isNotEmpty &&
                      File(imgPath).existsSync();

                  return GlassCard(
                    padding: const EdgeInsets.all(12),
                    onTap: () => onOpenDetail(rec),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 60,
                            height: 60,
                            child: hasFile
                                ? Image.file(
                                    File(imgPath),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        _thumbnailPlaceholder(),
                                  )
                                : _thumbnailPlaceholder(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rep.cropName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppTheme.primaryGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                rep.diseaseName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppTheme.darkForestText,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${formatScanTimestamp(rec.createdAt)} • $confPct',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppTheme.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: statusColor.withValues(alpha: 0.14),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.42),
                            ),
                          ),
                          child: Text(
                            _badgeLabel(rec),
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10.5,
                              color: statusColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}
