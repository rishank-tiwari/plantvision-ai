// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../../shared/widgets/plantvision_logo.dart';
import '../journal/plant_journal_screen.dart';
import '../journal/offline_scan_detail_page.dart';
import '../onboarding/models/crop_info.dart';
import '../onboarding/onboarding_providers.dart';
import '../onboarding/screens/crop_selection_screen.dart';
import '../scanner/offline_scan_history_store.dart';
import '../scanner/scanner_screen.dart';
import 'crop_info_sheet.dart';
import 'dashboard_widgets.dart';

/// Visual Polish V2 Dashboard: Vibrant Botanical Glassmorphism ("Your Crops" tab).
///
/// Strictly displays verified data only — never fabricates weather, health
/// scores, regional disease alerts, or scan history.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key, this.onOpenProfile});

  final VoidCallback? onOpenProfile;

  void _openScanner(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );
  }

  void _openJournal(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const PlantJournalScreen()),
    );
  }

  void _editCrops(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (routeContext) => CropSelectionScreen(
          isStandaloneEdit: true,
          onContinue: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context, bool isHindi) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isHindi ? 'सूचनाएँ' : 'Notifications',
                style: Theme.of(ctx).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              GlassCard(
                showShadow: false,
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_paused_outlined,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isHindi
                            ? 'अभी कोई लाइव रोग अलर्ट या सूचना फ़ीड जुड़ी नहीं है।'
                            : 'No live notifications or regional alert feeds are connected yet.',
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReferenceSheet(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.62,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, scrollController) => SafeArea(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              Text(title, style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 14),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  void _openQuickAction(BuildContext context, String action, AppLanguage lang) {
    final isHindi = lang == AppLanguage.hi;
    switch (action) {
      case 'library':
        _showReferenceSheet(
          context,
          title: isHindi ? 'फसल लाइब्रेरी' : 'Crop Library',
          children: [
            for (final crop in CropCatalog.mlSupportedCrops) ...[
              GlassCard(
                showShadow: false,
                padding: const EdgeInsets.all(14),
                onTap: () {
                  Navigator.of(context).pop();
                  showCropInfoSheet(context, crop: crop, language: lang);
                },
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.secondarySurface,
                        border: Border.all(
                          color: AppTheme.cardBorder,
                          width: 1,
                        ),
                      ),
                      child: ClipOval(
                        child: CropPhotoImage(
                          imageAsset: crop.imageAsset,
                          fallbackIcon: crop.icon,
                          fallbackTint: crop.tint,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            crop.displayName(lang),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            '${crop.modelClasses.length} ML classes supported',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.primaryGreen,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      case 'pests':
        _showReferenceSheet(
          context,
          title: isHindi ? 'कीट और रोग' : 'Pests & Diseases',
          children: [
            for (final guide in CropCatalog.pestDiseaseGuides) ...[
              GlassCard(
                showShadow: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          guide.icon,
                          color: AppTheme.secondaryAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${guide.title} • ${guide.cropName}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      guide.symptoms,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      guide.prevention,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      case 'tips':
        _showReferenceSheet(
          context,
          title: isHindi ? 'खेती के सुझाव' : 'Cultivation Tips',
          children: [
            for (final tip in CropCatalog.cultivationTips) ...[
              GlassCard(
                showShadow: false,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(tip.icon, color: AppTheme.brightLeafGreen, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip.title(lang),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tip.body(lang),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      case 'alerts':
        _showReferenceSheet(
          context,
          title: isHindi ? 'रोग अलर्ट' : 'Disease Alerts',
          children: [
            GlassCard(
              showShadow: false,
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_paused_outlined,
                    color: AppTheme.secondaryText,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isHindi
                          ? 'जब क्षेत्रीय रोग डेटा सेवा जुड़ेगी तब वास्तविक अलर्ट दिखेंगे। अभी कोई अनुमानित अलर्ट नहीं दिखाया जाता।'
                          : 'No live regional disease alert feed is connected yet. Verified alerts will appear here without fabricating warnings.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(onboardingControllerProvider);
    final lang = state.language;
    final isHindi = lang == AppLanguage.hi;
    final selectedCrops = state.selectedCrops;
    final historyAsync = ref.watch(offlineScanHistoryProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppTheme.primaryGreen,
          backgroundColor: AppTheme.mainCard,
          onRefresh: () async {
            ref.invalidate(offlineScanHistoryProvider);
            await ref.read(offlineScanHistoryProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 114),
            children: [
              // 1. Header: vibrant logo, crisp greeting, notifications, profile
              Row(
                children: [
                  const PlantVisionLogo(size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHindi
                              ? 'नमस्ते • PlantVision AI'
                              : 'PlantVision AI',
                          style: textTheme.titleLarge?.copyWith(
                            color: AppTheme.darkForestText,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          state.farmingProfile != null
                              ? state.farmingProfile!.title(lang)
                              : (isHindi
                                    ? 'आपका स्मार्ट फ़सल साथी'
                                    : 'Smart crop care companion'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isHindi ? 'सूचनाएँ' : 'Notifications',
                    onPressed: () => _showNotificationsSheet(context, isHindi),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.mainCard,
                      foregroundColor: AppTheme.darkForestText,
                      side: const BorderSide(color: AppTheme.cardBorder),
                    ),
                    icon: const Icon(Icons.notifications_outlined, size: 20),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onOpenProfile,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.brightLeafGreen,
                            AppTheme.primaryGreen,
                          ],
                        ),
                        border: Border.all(
                          color: AppTheme.white.withValues(alpha: 0.8),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryGreen.withValues(
                              alpha: 0.24,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        size: 21,
                        color: AppTheme.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Prominent Scan a Plant hero (primary visual focus)
              ScanPlantHeroCard(
                title: isHindi ? 'पौधा स्कैन करें' : 'Scan a Plant',
                subtitle: isHindi
                    ? 'ऑफ़लाइन ऑन-डिवाइस पौधा रोग निदान और रिपोर्ट'
                    : 'Offline on-device AI diagnosis & report',
                ctaLabel: isHindi ? 'कैमरा स्कैनर खोलें' : 'Open AI Scanner',
                onTap: () => _openScanner(context),
              ),
              const SizedBox(height: 18),

              // 3. Weather card (rich illustration, honest unavailable state)
              GlassWeatherCard(
                title: isHindi ? 'मौसम और स्थान' : 'Weather & Location',
                subtitle: isHindi
                    ? 'लाइव मौसम सेवा अभी जुड़ी नहीं है। कोई अनुमानित तापमान नहीं।'
                    : 'Live weather API not connected yet. No simulated forecast.',
                statusLabel: isHindi ? 'सेटअप' : 'Not set',
              ),
              const SizedBox(height: 20),

              // 4. Plant Health Overview (real scan stats ONLY)
              GlassSectionHeader(
                title: isHindi
                    ? 'पौधा स्वास्थ्य सारांश'
                    : 'Plant Health Overview',
                actionLabel: isHindi ? 'जर्नल' : 'Journal',
                onAction: () => _openJournal(context),
              ),
              const SizedBox(height: 10),
              HealthOverviewCard(
                historyAsync: historyAsync,
                isHindi: isHindi,
                onRetry: () => ref.invalidate(offlineScanHistoryProvider),
              ),
              const SizedBox(height: 22),

              // 5. My Crops (rich taller horizontal cards)
              GlassSectionHeader(
                title: isHindi ? 'मेरी फसलें' : 'My Crops',
                actionLabel: isHindi ? 'बदलें' : 'Edit',
                onAction: () => _editCrops(context),
              ),
              const SizedBox(height: 10),
              if (selectedCrops.isEmpty)
                GlassCard(
                  onTap: () => _editCrops(context),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.add_circle_outline_rounded,
                        color: AppTheme.primaryGreen,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isHindi
                              ? 'अपने डैशबोर्ड के लिए फसलें जोड़ें।'
                              : 'Select crops to personalize your dashboard.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        isHindi ? 'जोड़ें' : 'Add',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  height: 132,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: selectedCrops.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      if (i == selectedCrops.length) {
                        return SizedBox(
                          width: 96,
                          child: GlassCard(
                            onTap: () => _editCrops(context),
                            padding: const EdgeInsets.all(10),
                            borderColor: AppTheme.brightLeafGreen.withValues(
                              alpha: 0.45,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppTheme.highlight.withValues(
                                      alpha: 0.72,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.add_rounded,
                                    color: AppTheme.primaryGreen,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isHindi ? 'जोड़ें' : 'Add Crop',
                                  textAlign: TextAlign.center,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppTheme.darkForestText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      final crop = selectedCrops[i];
                      return SizedBox(
                        width: 112,
                        child: GlassCropCard(
                          name: crop.displayName(lang),
                          icon: crop.icon,
                          tint: crop.tint,
                          imageAsset: crop.imageAsset,
                          isMlSupported: crop.isMlSupported,
                          compact: true,
                          subtitle: crop.isMlSupported ? 'ML Ready' : 'Info',
                          onTap: () => showCropInfoSheet(
                            context,
                            crop: crop,
                            language: lang,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 22),

              // 6. Quick Actions (2x2 vibrant glass grid)
              GlassSectionHeader(
                title: isHindi ? 'त्वरित विकल्प' : 'Quick Actions',
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: QuickActionTile(
                      icon: Icons.menu_book_outlined,
                      title: isHindi ? 'फसल लाइब्रेरी' : 'Crop Library',
                      subtitle: isHindi ? '14 ML फसलें' : '14 ML crops',
                      tint: AppTheme.primaryGreen,
                      onTap: () => _openQuickAction(context, 'library', lang),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: QuickActionTile(
                      icon: Icons.bug_report_outlined,
                      title: isHindi ? 'कीट और रोग' : 'Pests & Diseases',
                      subtitle: isHindi ? 'लक्षण गाइड' : 'Symptom guides',
                      tint: AppTheme.secondaryAccent,
                      onTap: () => _openQuickAction(context, 'pests', lang),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: QuickActionTile(
                      icon: Icons.spa_outlined,
                      title: isHindi ? 'खेती सुझाव' : 'Cultivation Tips',
                      subtitle: isHindi ? 'दैनिक देखभाल' : 'Care practices',
                      tint: AppTheme.brightLeafGreen,
                      onTap: () => _openQuickAction(context, 'tips', lang),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: QuickActionTile(
                      icon: Icons.notifications_paused_outlined,
                      title: isHindi ? 'रोग अलर्ट' : 'Disease Alerts',
                      subtitle: isHindi ? 'कोई फ़ीड नहीं' : 'No live feed',
                      tint: AppTheme.secondaryText,
                      onTap: () => _openQuickAction(context, 'alerts', lang),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // 7. Recent Scans (real local offline records ONLY)
              GlassSectionHeader(
                title: isHindi ? 'हाल के स्कैन' : 'Recent Scans',
                actionLabel: isHindi ? 'सभी देखें' : 'View all',
                onAction: () => _openJournal(context),
              ),
              const SizedBox(height: 10),
              RecentScansSection(
                historyAsync: historyAsync,
                isHindi: isHindi,
                onOpenScanner: () => _openScanner(context),
                onRetry: () => ref.invalidate(offlineScanHistoryProvider),
                onOpenDetail: (rec) => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => OfflineScanDetailPage(record: rec),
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
