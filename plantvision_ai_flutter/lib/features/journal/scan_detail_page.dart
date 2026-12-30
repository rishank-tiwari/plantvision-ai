// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

import '../../client.dart';
import '../../core/layout/responsive.dart';
import '../../core/services/plant_ml_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../scanner/scan_history_provider.dart';

/// Displays a single persisted PostgreSQL scan record in Design 04 Glassmorphism.
class ScanDetailPage extends ConsumerStatefulWidget {
  const ScanDetailPage({super.key, required this.result});

  final ScanResultDto result;

  @override
  ConsumerState<ScanDetailPage> createState() => _ScanDetailPageState();
}

class _ScanDetailPageState extends ConsumerState<ScanDetailPage> {
  bool _deleting = false;

  Future<void> _confirmDelete() async {
    final scanId = widget.result.scan.id;
    if (scanId == null || _deleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.primarySurface,
        title: const Text('Delete scan?'),
        content: const Text(
          'This removes the scan record and stored photo permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: AppTheme.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await client.scanner.deleteScan(scanId);
      ref.invalidate(scanHistoryProvider);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete scan: $e')),
      );
    }
  }

  Widget _buildImageCard(ScanResultDto dto, double maxHeight) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppTheme.glassSurface.withValues(alpha: 0.48),
        border: Border.all(color: AppTheme.mint.withValues(alpha: 0.24)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 180, maxHeight: maxHeight),
          child: SizedBox(
            width: double.infinity,
            child: dto.imageUrl != null
                ? ColoredBox(
                    color: AppTheme.primarySurface.withValues(alpha: 0.65),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.network(
                        dto.imageUrl!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const _ImageFallback(),
                      ),
                    ),
                  )
                : const _ImageFallback(),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildDetails(BuildContext context, ScanResultDto dto) {
    final textTheme = Theme.of(context).textTheme;
    final scan = dto.scan;
    final statusColor = healthStatusColor(scan.healthStatus);

    return [
      GlassCard(
        enableBlur: true,
        opacity: 0.48,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayTitleForScan(dto),
                        style: textTheme.headlineSmall,
                      ),
                      if (scan.scientificName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          scan.scientificName!,
                          style: textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: AppTheme.mint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: statusColor.withValues(alpha: 0.18),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    formatHealthStatusLabel(scan.healthStatus),
                    style: textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              formatScanTimestamp(scan.createdAt),
              style: textTheme.labelSmall?.copyWith(
                color: AppTheme.secondaryText,
              ),
            ),
            if (scan.healthScore != null) ...[
              const SizedBox(height: 10),
              Text(
                'Health Score: ${scan.healthScore}/100',
                style: textTheme.titleSmall?.copyWith(
                  color: AppTheme.mint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
      if (dto.hasMlAiConflict && dto.conflictNote != null) ...[
        const SizedBox(height: 12),
        GlassCard(
          opacity: 0.35,
          tintColor: const Color(0xFFF6E1DD),
          borderColor: AppTheme.error.withValues(alpha: 0.5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.compare_arrows_rounded, color: AppTheme.error),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ML & AI Disagreement',
                      style: textTheme.titleSmall?.copyWith(
                        color: AppTheme.error,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(dto.conflictNote!, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 14),
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.memory_rounded, color: AppTheme.emerald),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'On-Device ML Result',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (dto.mlPredictions.isEmpty)
              Text(
                'Status: ${scan.mlStatus.name} — no on-device prediction stored.',
                style: textTheme.bodySmall,
              )
            else
              for (final pred in dto.mlPredictions) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        PlantMLService.formatLabel(pred.label),
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      '${(pred.confidence * 100).toStringAsFixed(1)}%',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppTheme.mint,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: pred.confidence.clamp(0.0, 1.0),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            if (scan.mlModelName != null)
              Text(
                'Model: ${scan.mlModelName} ${scan.mlModelVersion ?? ''}',
                style: textTheme.labelSmall,
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_outlined, color: AppTheme.mint),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    scan.aiModelName != null
                        ? 'Cloud Analysis Record (${scan.aiModelName})'
                        : 'Cloud Analysis Record',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (scan.aiSummary != null && scan.aiSummary!.isNotEmpty)
              Text(scan.aiSummary!, style: textTheme.bodyMedium)
            else
              Text(
                'AI status: ${scan.aiStatus.name}.',
                style: textTheme.bodySmall,
              ),
            if (dto.issues.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Observed Possibilities', style: textTheme.labelLarge),
              const SizedBox(height: 6),
              for (final issue in dto.issues)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: AppTheme.secondarySurface.withValues(alpha: 0.45),
                    border: Border.all(
                      color: AppTheme.mint.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${issue.name} • ${issue.severity} • ${(issue.confidence * 100).toStringAsFixed(0)}%',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppTheme.warning,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(issue.symptoms, style: textTheme.bodySmall),
                      const SizedBox(height: 3),
                      Text(
                        'Next step: ${issue.treatment}',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppTheme.mint,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            if (scan.careWatering != null ||
                scan.careLight != null ||
                scan.careSoil != null) ...[
              const SizedBox(height: 10),
              Text('Care Guidance', style: textTheme.labelLarge),
              const SizedBox(height: 6),
              if (scan.careWatering != null)
                _DetailCareLine('Watering', scan.careWatering!),
              if (scan.careLight != null)
                _DetailCareLine('Light', scan.careLight!),
              if (scan.careSoil != null)
                _DetailCareLine('Soil', scan.careSoil!),
              if (scan.careHumidity != null)
                _DetailCareLine('Humidity', scan.careHumidity!),
              if (scan.careToxicity != null)
                _DetailCareLine('Safety', scan.careToxicity!),
            ],
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final dto = widget.result;
    final scan = dto.scan;
    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight + 16;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        titleText: 'Scan Details',
        actions: [
          if (scan.id != null)
            IconButton(
              tooltip: 'Delete scan',
              onPressed: _deleting ? null : _confirmDelete,
              icon: _deleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.error,
                    ),
            ),
        ],
      ),
      body: BotanicalBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final vp = Responsive.classForWidth(constraints.maxWidth);
            final padH = Responsive.horizontalPadding(vp);
            final isDesktopTwoCol =
                MediaQuery.sizeOf(context).width >=
                    Responsive.twoColumnReportBreakpoint &&
                constraints.maxWidth >= 960;
            final maxW = vp == ViewportClass.desktop
                ? Responsive.desktopMaxContentWidth
                : (vp == ViewportClass.tablet
                      ? Responsive.tabletMaxContentWidth
                      : double.infinity);

            return ResponsiveContentFrame(
              maxWidth: maxW,
              child: ListView(
                padding: EdgeInsets.fromLTRB(padH, topInset, padH, 32),
                children: [
                  if (isDesktopTwoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _buildImageCard(dto, 440),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _buildDetails(context, dto),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _buildImageCard(
                      dto,
                      vp == ViewportClass.tablet ? 320 : 280,
                    ),
                    const SizedBox(height: 16),
                    ..._buildDetails(context, dto),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DetailCareLine extends StatelessWidget {
  const _DetailCareLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodySmall,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                color: AppTheme.mint,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.glassSurface.withValues(alpha: 0.55),
      alignment: Alignment.center,
      child: const Icon(
        Icons.eco_outlined,
        size: 52,
        color: AppTheme.mint,
      ),
    );
  }
}
