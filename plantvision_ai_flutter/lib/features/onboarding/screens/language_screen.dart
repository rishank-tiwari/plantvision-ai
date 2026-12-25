// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/glass/glass.dart';
import '../../../shared/widgets/plantvision_logo.dart';
import '../models/crop_info.dart';
import '../onboarding_providers.dart';

/// Language selection step (English & Hindi initially).
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final selected = ref.watch(onboardingControllerProvider).language;
    final controller = ref.read(onboardingControllerProvider.notifier);
    final isHindi = selected == AppLanguage.hi;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: PlantVisionLogo(size: 56),
            ),
            const SizedBox(height: 24),
            Text(
              isHindi ? 'अपनी भाषा चुनें' : 'Choose your language',
              style: textTheme.headlineMedium?.copyWith(
                color: AppTheme.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isHindi
                  ? 'आप इसे बाद में प्रोफ़ाइल से कभी भी बदल सकते हैं।'
                  : 'You can change this anytime in your profile settings.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryText,
              ),
            ),
            const SizedBox(height: 28),
            for (final lang in AppLanguage.values) ...[
              _LanguageCard(
                language: lang,
                isSelected: selected == lang,
                onTap: () => controller.setLanguage(lang),
              ),
              const SizedBox(height: 14),
            ],
            const Spacer(),
            GlassButton(
              label: isHindi ? 'आगे बढ़ें' : 'Continue',
              icon: Icons.arrow_forward_rounded,
              expand: true,
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      borderRadius: 22,
      opacity: isSelected ? 0.68 : 0.40,
      tintColor: isSelected ? const Color(0xFFDDE3D1) : AppTheme.glassSurface,
      borderColor: isSelected
          ? AppTheme.emerald
          : AppTheme.mint.withValues(alpha: 0.18),
      borderWidth: isSelected ? 1.8 : 1.0,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? AppTheme.emerald
                  : AppTheme.mint.withValues(alpha: 0.14),
              border: Border.all(
                color: isSelected
                    ? AppTheme.mint.withValues(alpha: 0.5)
                    : AppTheme.mint.withValues(alpha: 0.22),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              language == AppLanguage.hi ? 'अ' : 'A',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isSelected ? AppTheme.white : AppTheme.darkForestGreen,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  language.nativeName,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  language.englishName,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isSelected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: isSelected
                ? AppTheme.emerald
                : AppTheme.mint.withValues(alpha: 0.35),
          ),
        ],
      ),
    );
  }
}
