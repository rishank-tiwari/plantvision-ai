// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/glass/glass.dart';
import '../models/crop_info.dart';
import '../onboarding_providers.dart';
import '../widgets/onboarding_responsive_frame.dart';

/// Responsive photographic "Select your crops" screen (Onboarding Step 4 &
/// standalone Edit Crops screen).
///
/// - Mobile (`< 600px`): 2 touch-friendly rounded cards per row.
/// - Tablet (`600–1023px`): 3 cards per row.
/// - Desktop (`>= 1024px`): 4–5 cards per row inside a centered `960px` frame.
class CropSelectionScreen extends ConsumerWidget {
  const CropSelectionScreen({
    super.key,
    required this.onContinue,
    this.isStandaloneEdit = false,
    this.showBackButton = true,
    this.onBack,
  });

  final VoidCallback onContinue;
  final bool isStandaloneEdit;
  final bool showBackButton;
  final VoidCallback? onBack;

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final lang = state.language;
    final isHindi = lang == AppLanguage.hi;
    final selectedIds = state.selectedCropIds.toSet();
    final crops = CropCatalog.mlSupportedCrops;
    final selectedSupportedCount = crops
        .where((c) => selectedIds.contains(c.id))
        .length;
    final canSave = selectedSupportedCount > 0;
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final vp = Responsive.classForWidth(viewportWidth);
    final columns = OnboardingResponsiveFrame.cropColumnsForViewport(
      viewportWidth,
    );

    final content = SafeArea(
      top: isStandaloneEdit,
      bottom: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header aligned with responsive frame
          OnboardingResponsiveFrame(
            maxWidth: OnboardingResponsiveFrame.wideMaxWidth,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                0,
                isStandaloneEdit ? 12 : 10,
                0,
                8,
              ),
              child: Row(
                children: [
                  if (showBackButton) ...[
                    IconButton(
                      tooltip: isHindi ? 'वापस' : 'Back',
                      onPressed: () => _handleBack(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppTheme.darkForestText,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHindi ? 'अपनी फसलें चुनें' : 'Select your crops',
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppTheme.darkForestText,
                            fontSize: vp == ViewportClass.mobile ? 24 : 28,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isHindi
                              ? 'ML समर्थित फसलें (${crops.length})'
                              : 'ML-supported crops (${crops.length})',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppTheme.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Scrollable responsive rounded-card crop grid
          Expanded(
            child: OnboardingResponsiveFrame(
              maxWidth: OnboardingResponsiveFrame.wideMaxWidth,
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 20),
                itemCount: crops.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: vp == ViewportClass.mobile ? 12 : 16,
                  mainAxisSpacing: vp == ViewportClass.mobile ? 12 : 16,
                  childAspectRatio: vp == ViewportClass.mobile ? 0.92 : 0.90,
                ),
                itemBuilder: (context, index) {
                  final crop = crops[index];
                  return _CropGridCard(
                    crop: crop,
                    label: crop.displayName(lang),
                    isSelected: selectedIds.contains(crop.id),
                    onTap: () => controller.toggleCrop(crop.id),
                  );
                },
              ),
            ),
          ),

          // Fixed bottom Save bar aligned with responsive frame (never covers cards)
          Container(
            decoration: BoxDecoration(
              color: AppTheme.mainCard.withValues(alpha: 0.96),
              border: Border(
                top: BorderSide(
                  color: AppTheme.cardBorder.withValues(alpha: 0.9),
                  width: 1,
                ),
              ),
            ),
            child: OnboardingResponsiveFrame(
              maxWidth: OnboardingResponsiveFrame.wideMaxWidth,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      canSave
                          ? (isHindi
                                ? '$selectedSupportedCount फसल चुनी गईं'
                                : '$selectedSupportedCount selected')
                          : (isHindi
                                ? 'कम से कम 1 फसल चुनें'
                                : 'Select at least 1 crop to continue'),
                      style: textTheme.labelSmall?.copyWith(
                        color: canSave
                            ? AppTheme.primaryGreen
                            : AppTheme.secondaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: canSave ? onContinue : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          disabledBackgroundColor: const Color(0xFFDDE2DE),
                          foregroundColor: Colors.white,
                          disabledForegroundColor: const Color(0xFF8C9690),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: Text(isHindi ? 'सहेजें' : 'Save'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (isStandaloneEdit) {
      return Scaffold(
        body: BotanicalBackground(child: content),
      );
    }
    return content;
  }
}

class _CropGridCard extends StatelessWidget {
  const _CropGridCard({
    required this.crop,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final CropInfo crop;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GlassCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        borderRadius: 18,
        opacity: isSelected ? 0.98 : 0.92,
        tintColor: isSelected ? const Color(0xFFECF4E4) : AppTheme.mainCard,
        borderColor: isSelected ? AppTheme.primaryGreen : AppTheme.cardBorder,
        borderWidth: isSelected ? 2.2 : 1.1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CropPhotoImage(
                      imageAsset: crop.imageAsset,
                      fallbackIcon: crop.icon,
                      fallbackTint: crop.tint,
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppTheme.highlight.withValues(alpha: 0.92),
                        ),
                        child: Text(
                          'ML',
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.darkForestText,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? AppTheme.primaryGreen
                              : AppTheme.white.withValues(alpha: 0.88),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.white
                                : AppTheme.cardBorder,
                            width: 1.8,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: AppTheme.white,
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  height: 1.2,
                  color: isSelected
                      ? AppTheme.darkForestText
                      : AppTheme.primaryText,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders a local bundled crop photograph with a graceful fallback icon when
/// the asset path is missing or fails to decode.
class CropPhotoImage extends StatelessWidget {
  const CropPhotoImage({
    super.key,
    required this.imageAsset,
    required this.fallbackIcon,
    required this.fallbackTint,
  });

  final String? imageAsset;
  final IconData fallbackIcon;
  final Color fallbackTint;

  Widget _fallback() {
    return ColoredBox(
      color: fallbackTint.withValues(alpha: 0.14),
      child: Center(
        child: Icon(
          fallbackIcon,
          color: fallbackTint,
          size: 32,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = imageAsset;
    if (path == null || path.isEmpty) {
      return _fallback();
    }
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _fallback(),
    );
  }
}
