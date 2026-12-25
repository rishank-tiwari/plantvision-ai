// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/glass/glass.dart';
import '../models/crop_info.dart';
import '../onboarding_providers.dart';

/// Final onboarding step: choose farming profile (Home garden, Plants in pots, Field farming).
class FarmingProfileScreen extends ConsumerWidget {
  const FarmingProfileScreen({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final lang = state.language;
    final isHindi = lang == AppLanguage.hi;
    final selected = state.farmingProfile;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Text(
              isHindi ? 'आप कहाँ खेती करते हैं?' : 'How do you grow?',
              style: textTheme.headlineMedium?.copyWith(
                color: AppTheme.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isHindi
                  ? 'इससे हमें आपके डैशबोर्ड पर बेहतर सुझाव दिखाने में मदद मिलती है।'
                  : 'This tailors your PlantVision AI dashboard experience.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryText,
              ),
            ),
            const SizedBox(height: 24),
            for (final profile in FarmingProfile.values) ...[
              GlassCard(
                onTap: () => controller.setFarmingProfile(profile),
                borderRadius: 22,
                padding: const EdgeInsets.all(18),
                opacity: selected == profile ? 0.68 : 0.40,
                tintColor: selected == profile
                    ? const Color(0xFFDDE3D1)
                    : AppTheme.glassSurface,
                borderColor: selected == profile
                    ? AppTheme.emerald
                    : AppTheme.mint.withValues(alpha: 0.18),
                borderWidth: selected == profile ? 1.8 : 1.0,
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected == profile
                            ? AppTheme.emerald
                            : AppTheme.mint.withValues(alpha: 0.14),
                        border: Border.all(
                          color: selected == profile
                              ? AppTheme.mint.withValues(alpha: 0.5)
                              : AppTheme.mint.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Icon(
                        profile.icon,
                        size: 26,
                        color: selected == profile
                            ? AppTheme.white
                            : AppTheme.mint,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.title(lang),
                            style: textTheme.titleMedium?.copyWith(
                              color: AppTheme.primaryText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            profile.subtitle(lang),
                            style: textTheme.bodySmall?.copyWith(
                              color: AppTheme.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected == profile
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected == profile
                          ? AppTheme.emerald
                          : AppTheme.mint.withValues(alpha: 0.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            const Spacer(),
            GlassButton(
              onPressed: selected == null ? null : onFinish,
              expand: true,
              icon: Icons.eco_outlined,
              label: isHindi ? 'डैशबोर्ड खोलें' : 'Go to Dashboard',
            ),
          ],
        ),
      ),
    );
  }
}
