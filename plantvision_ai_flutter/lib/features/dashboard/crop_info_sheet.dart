// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../onboarding/models/crop_info.dart';
import '../onboarding/screens/crop_selection_screen.dart';
import '../scanner/scanner_screen.dart';

/// Displays verified model-support status and growing guidance for a crop.
Future<void> showCropInfoSheet(
  BuildContext context, {
  required CropInfo crop,
  required AppLanguage language,
}) {
  final isHindi = language == AppLanguage.hi;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 680),
    builder: (sheetContext) {
      final textTheme = Theme.of(sheetContext).textTheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.secondarySurface,
                      border: Border.all(
                        color: AppTheme.cardBorder,
                        width: 1.2,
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
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          crop.displayName(language),
                          style: textTheme.headlineSmall?.copyWith(
                            color: AppTheme.primaryText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: crop.isMlSupported
                                ? AppTheme.emerald.withValues(alpha: 0.18)
                                : AppTheme.glassSurface.withValues(alpha: 0.65),
                            border: Border.all(
                              color: crop.isMlSupported
                                  ? AppTheme.emerald.withValues(alpha: 0.45)
                                  : AppTheme.mint.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                crop.isMlSupported
                                    ? Icons.memory_rounded
                                    : Icons.menu_book_outlined,
                                size: 14,
                                color: crop.isMlSupported
                                    ? AppTheme.mint
                                    : AppTheme.secondaryText,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  crop.isMlSupported
                                      ? (isHindi
                                            ? 'ML समर्थित (${crop.modelClasses.length} क्लास)'
                                            : 'ML Supported (${crop.modelClasses.length} classes)')
                                      : (isHindi
                                            ? 'केवल जानकारी'
                                            : 'Informational only'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: crop.isMlSupported
                                        ? AppTheme.mint
                                        : AppTheme.secondaryText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GlassCard(
                showShadow: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isHindi ? 'देखभाल सुझाव' : 'Growing Guidance',
                      style: textTheme.titleSmall?.copyWith(
                        color: AppTheme.mint,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      crop.growingTip(language),
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
              if (crop.isMlSupported && crop.modelClasses.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  isHindi
                      ? 'मॉडल द्वारा समर्थित स्थितियाँ'
                      : 'On-device model classes',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final label in crop.modelClasses)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          label
                              .replaceFirst(crop.modelClassPrefix, '')
                              .replaceAll('_', ' ')
                              .trim(),
                          style: textTheme.labelSmall,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              GlassButton(
                expand: true,
                icon: Icons.photo_camera_outlined,
                label: isHindi ? 'इस फसल को स्कैन करें' : 'Scan a Plant',
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push<void>(
                    MaterialPageRoute(builder: (_) => const ScannerScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
