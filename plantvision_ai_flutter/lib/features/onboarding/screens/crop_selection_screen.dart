// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../models/crop_info.dart';
import '../onboarding_providers.dart';

/// Clean, offline-first photographic "Select your crops" screen.
///
/// Displays the 14 ML-supported crops (matching assets/ml/labels.txt) in a responsive 3-column grid
/// using locally bundled real photographs with circular borders, multi-select
/// state, and a fixed bottom Save button disabled until at least one crop is
/// selected.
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

    final content = ColoredBox(
      color: Colors.white,
      child: SafeArea(
        top: isStandaloneEdit,
        bottom: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Back button + "Select your crops"
            Padding(
              padding: EdgeInsets.fromLTRB(
                showBackButton ? 8 : 20,
                isStandaloneEdit ? 8 : 12,
                20,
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
                        color: Color(0xFF1E2922),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      isHindi ? 'अपनी फसलें चुनें' : 'Select your crops',
                      style: textTheme.headlineSmall?.copyWith(
                        color: const Color(0xFF1A241E),
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable section heading + 3-column circular crop grid
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const horizontalPadding = 20.0;
                  const crossAxisSpacing = 14.0;
                  const mainAxisSpacing = 20.0;
                  final cellWidth =
                      (constraints.maxWidth -
                          horizontalPadding * 2 -
                          crossAxisSpacing * 2) /
                      3;
                  // Reserve space for circular image + gap + up to 2 lines of text
                  final labelHeight = 42.0;
                  final cellHeight = cellWidth + 10.0 + labelHeight;
                  final aspectRatio = (cellWidth / cellHeight).clamp(0.65, 0.9);

                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                          child: Text(
                            isHindi ? 'ML समर्थित फसलें (${crops.length})' : 'ML-supported crops (${crops.length})',
                            style: textTheme.titleMedium?.copyWith(
                              color: const Color(0xFF2B352F),
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          horizontalPadding,
                          0,
                          horizontalPadding,
                          24,
                        ),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: mainAxisSpacing,
                                crossAxisSpacing: crossAxisSpacing,
                                childAspectRatio: aspectRatio,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final crop = crops[index];
                              return _CropCircleItem(
                                crop: crop,
                                label: crop.displayName(lang),
                                isSelected: selectedIds.contains(crop.id),
                                onTap: () => controller.toggleCrop(crop.id),
                              );
                            },
                            childCount: crops.length,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Fixed bottom Save button (disabled until >= 1 crop is selected)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE6EAE7), width: 1),
                ),
              ),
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
                          : const Color(0xFF707B74),
                      fontWeight: FontWeight.w600,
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
          ],
        ),
      ),
    );

    if (isStandaloneEdit) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: content,
      );
    }
    return content;
  }
}

class _CropCircleItem extends StatelessWidget {
  const _CropCircleItem({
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
    final borderColor = isSelected
        ? AppTheme.primaryGreen
        : const Color(0xFFD5DAD6);
    final borderWidth = isSelected ? 2.6 : 1.3;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppTheme.primaryGreen.withValues(alpha: 0.12),
        highlightColor: AppTheme.primaryGreen.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: borderColor,
                            width: borderWidth,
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
                    ),
                    if (isSelected)
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryGreen,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  height: 1.2,
                  color: isSelected
                      ? AppTheme.darkForestText
                      : const Color(0xFF2B352F),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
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
