import 'dart:io';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/offline_disease_report_service.dart';
import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../onboarding/models/crop_info.dart';
import '../onboarding/onboarding_providers.dart';
import '../scanner/offline_scan_history_store.dart';
import '../scanner/scan_history_provider.dart';
import '../scanner/scanner_screen.dart';
import 'offline_scan_detail_page.dart';

/// Offline-first Plant Journal backed by private local device storage.
/// Works 100% offline with zero sign-in, Serverpod, or Gemini dependency.
class PlantJournalScreen extends ConsumerWidget {
  const PlantJournalScreen({super.key});

  Future<void> _deleteRecord(
    BuildContext context,
    WidgetRef ref,
    OfflineScanRecord record,
    bool isHindi,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isHindi ? 'स्कैन हटाएँ?' : 'Delete saved scan?'),
        content: Text(
          isHindi
              ? 'यह स्थानीय रिपोर्ट और फ़ोटो इस डिवाइस से हटा दी जाएगी।'
              : 'This removes the local report and saved photo from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(isHindi ? 'रद्द करें' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              isHindi ? 'हटाएँ' : 'Delete',
              style: const TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await ref.read(offlineScanHistoryStoreProvider).deleteById(record.id);
    ref.invalidate(offlineScanHistoryProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final isHindi =
        ref.watch(onboardingControllerProvider).language == AppLanguage.hi;
    final offlineAsync = ref.watch(offlineScanHistoryProvider);
    final vp = Responsive.of(context);
    final padH = Responsive.horizontalPadding(vp);
    final padB = Responsive.bottomPadding(vp);
    final topPad = MediaQuery.paddingOf(context).top + kToolbarHeight + 14;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        titleText: isHindi ? 'ऑफ़लाइन जर्नल' : 'Plant Journal',
        actions: [
          IconButton(
            tooltip: isHindi ? 'रीफ़्रेश करें' : 'Refresh',
            onPressed: () => ref.invalidate(offlineScanHistoryProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: BotanicalBackground(
        child: offlineAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryGreen),
          ),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 40,
                        color: AppTheme.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isHindi
                            ? 'स्थानीय स्कैन इतिहास लोड नहीं हो सका।'
                            : 'Could not load offline scan history.',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      GlassButton(
                        label: isHindi ? 'पुनः प्रयास' : 'Retry',
                        icon: Icons.refresh_rounded,
                        onPressed: () =>
                            ref.invalidate(offlineScanHistoryProvider),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          data: (records) {
            if (records.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: GlassCard(
                      enableBlur: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.book_outlined,
                            size: 46,
                            color: AppTheme.primaryGreen,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isHindi
                                ? 'अभी कोई सहेजा गया स्कैन नहीं है'
                                : 'No saved offline scans yet',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isHindi
                                ? 'पत्ती स्कैन करते ही रिपोर्ट इंटरनेट के बिना यहाँ सहेज दी जाएगी।'
                                : 'Scan a plant leaf to save your diagnosis report locally on this device — no internet required.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 16),
                          GlassButton(
                            label: isHindi ? 'पौधा स्कैन करें' : 'Scan a Plant',
                            icon: Icons.photo_camera_outlined,
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => const ScannerScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            final healthyCount = records.where((r) => r.isHealthy).length;
            final uncertainCount = records.where((r) => r.isUncertain).length;
            final attentionCount = records
                .where(
                  (r) =>
                      r.report.reportState == OfflineReportState.confident &&
                      !r.isHealthy,
                )
                .length;

            return RefreshIndicator(
              color: AppTheme.primaryGreen,
              onRefresh: () async {
                ref.invalidate(offlineScanHistoryProvider);
                await ref.read(offlineScanHistoryProvider.future);
              },
              child: ListView(
                padding: EdgeInsets.fromLTRB(padH, topPad, padH, padB),
                children: [
                  ResponsiveContentFrame(
                    maxWidth: Responsive.secondaryPageMaxWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Offline Stats Header
                        GlassCard(
                          enableBlur: true,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _StatPill(
                                label: isHindi ? 'कुल' : 'Total',
                                value: '${records.length}',
                                color: AppTheme.emerald,
                              ),
                              _StatPill(
                                label: isHindi ? 'स्वस्थ' : 'Healthy',
                                value: '$healthyCount',
                                color: AppTheme.primaryGreen,
                              ),
                              _StatPill(
                                label: isHindi ? 'ध्यान दें' : 'Attention',
                                value: '$attentionCount',
                                color: AppTheme.warning,
                              ),
                              if (uncertainCount > 0)
                                _StatPill(
                                  label: isHindi ? 'अनिश्चित' : 'Uncertain',
                                  value: '$uncertainCount',
                                  color: AppTheme.secondaryText,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (final rec in records) ...[
                          _OfflineScanCard(
                            record: rec,
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) =>
                                    OfflineScanDetailPage(record: rec),
                              ),
                            ),
                            onDelete: () =>
                                _deleteRecord(context, ref, rec, isHindi),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _OfflineScanCard extends StatelessWidget {
  const _OfflineScanCard({
    required this.record,
    required this.onTap,
    required this.onDelete,
  });

  final OfflineScanRecord record;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  Color _badgeColor() {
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

  String _badgeLabel() {
    switch (record.report.reportState) {
      case OfflineReportState.confident:
        return record.isHealthy ? 'Healthy' : 'Attention';
      case OfflineReportState.lowConfidence:
        return 'Low Conf.';
      case OfflineReportState.ambiguous:
        return 'Ambiguous';
      case OfflineReportState.unsupported:
        return 'Unsupported';
      case OfflineReportState.unavailable:
        return 'Unavailable';
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rep = record.report;
    final color = _badgeColor();
    final confPct = rep.predictionConfidence != null
        ? '${(rep.predictionConfidence! * 100).toStringAsFixed(1)}%'
        : '—';
    final imgPath = record.localImagePath;
    final hasFile =
        !kIsWeb &&
        imgPath != null &&
        imgPath.isNotEmpty &&
        File(imgPath).existsSync();

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 66,
              height: 66,
              child: hasFile
                  ? Image.file(
                      File(imgPath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppTheme.highlight.withValues(alpha: 0.45),
                        child: const Icon(
                          Icons.eco_outlined,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    )
                  : Container(
                      color: AppTheme.highlight.withValues(alpha: 0.45),
                      child: const Icon(
                        Icons.eco_outlined,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rep.cropName,
                  style: textTheme.labelSmall?.copyWith(color: AppTheme.mint),
                ),
                Text(
                  rep.diseaseName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: color.withValues(alpha: 0.16),
                        border: Border.all(
                          color: color.withValues(alpha: 0.42),
                        ),
                      ),
                      child: Text(
                        _badgeLabel(),
                        style: textTheme.labelSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(confPct, style: textTheme.labelSmall),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  formatScanTimestamp(record.createdAt),
                  style: textTheme.labelSmall?.copyWith(
                    color: AppTheme.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete saved scan',
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: AppTheme.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
