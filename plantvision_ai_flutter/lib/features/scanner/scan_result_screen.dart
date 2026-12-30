import 'package:flutter/foundation.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../../shared/widgets/offline_report_view.dart';
import '../journal/plant_journal_screen.dart';
import 'scanner_controller.dart';

/// Fully offline-first ScanResultScreen displaying the locally generated
/// Plant Disease Report powered by MobileNetV3-Small + ICAR/KVK knowledge base.
class ScanResultScreen extends ConsumerWidget {
  const ScanResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scannerControllerProvider);
    final controller = ref.read(scannerControllerProvider.notifier);
    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight + 12;

    final report = state.offlineReport;
    final footer = Row(
      children: [
        Expanded(
          child: GlassButton(
            label: 'View History',
            icon: Icons.history_rounded,
            variant: GlassButtonVariant.secondary,
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const PlantJournalScreen()),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GlassButton(
            label: 'Scan Another',
            icon: Icons.photo_camera_outlined,
            onPressed: () {
              controller.reset();
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        titleText: 'Diagnosis Report',
        actions: [
          IconButton(
            tooltip: 'Scan another plant',
            onPressed: () {
              controller.reset();
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.add_a_photo_outlined),
          ),
        ],
      ),
      body: BotanicalBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final vp = Responsive.classForWidth(constraints.maxWidth);
            final padH = Responsive.horizontalPadding(vp);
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
                  if (report == null && state.isBusy)
                    GlassCard(
                      child: Row(
                        children: [
                          const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppTheme.emerald,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              state.stageLabel.isEmpty
                                  ? 'Generating offline plant disease report...'
                                  : state.stageLabel,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (report == null)
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    kIsWeb
                                        ? Icons.phone_android_outlined
                                        : Icons.eco_outlined,
                                    color: kIsWeb
                                        ? AppTheme.error
                                        : AppTheme.emerald,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      kIsWeb
                                          ? 'On-Device ML Unavailable on Web'
                                          : 'No Diagnosis Report Yet',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                state.errorMessage ??
                                    (kIsWeb
                                        ? 'On-device ML diagnosis runs natively on Android devices.'
                                        : 'No offline plant disease report is available yet.'),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 16),
                              footer,
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    OfflineReportView(
                      report: report,
                      imageBytes: state.previewBytes,
                      qualityWarning: state.qualityReport?.warningMessage,
                      footerActions: footer,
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
