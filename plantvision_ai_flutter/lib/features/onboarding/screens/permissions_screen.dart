// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/glass/glass.dart';
import '../models/crop_info.dart';
import '../onboarding_providers.dart';

/// Explains optional notifications and location permissions calmly.
/// Actual OS prompts are deferred until a feature genuinely needs them.
class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final isHindi = state.language == AppLanguage.hi;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onContinue,
                child: Text(isHindi ? 'अभी छोड़ें' : 'Skip'),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isHindi ? 'उपयोगी अनुमतियाँ' : 'Helpful permissions',
              style: textTheme.headlineMedium?.copyWith(
                color: AppTheme.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isHindi
                  ? 'दोनों वैकल्पिक हैं। सिस्टम अनुमति तभी माँगी जाएगी जब किसी फ़ीचर को उसकी ज़रूरत होगी।'
                  : 'Both are optional. Android permission prompts are requested only when a feature actually needs them.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppTheme.secondaryText,
              ),
            ),
            const SizedBox(height: 24),
            _PermissionTile(
              icon: Icons.notifications_outlined,
              title: isHindi ? 'सूचनाएँ (वैकल्पिक)' : 'Notifications',
              subtitle: isHindi
                  ? 'भविष्य में सिंचाई रिमाइंडर और स्कैन अपडेट पाने के लिए।'
                  : 'Used later for watering reminders and scan status updates.',
              value: state.preferences.notificationsEnabled,
              onChanged: (v) => controller.setPermissions(
                notificationsEnabled: v,
              ),
            ),
            const SizedBox(height: 12),
            _PermissionTile(
              icon: Icons.location_on_outlined,
              title: isHindi ? 'स्थान (वैकल्पिक)' : 'Location',
              subtitle: isHindi
                  ? 'जब लाइव मौसम और क्षेत्रीय रोग अलर्ट जुड़ेंगे तब उपयोग होगा।'
                  : 'Used when live local weather and regional disease alerts are connected.',
              value: state.preferences.locationEnabled,
              onChanged: (v) => controller.setPermissions(
                locationEnabled: v,
              ),
            ),
            const SizedBox(height: 18),
            GlassCard(
              opacity: 0.34,
              padding: const EdgeInsets.all(14),
              borderColor: AppTheme.mint.withValues(alpha: 0.22),
              showShadow: false,
              child: Row(
                children: [
                  const Icon(
                    Icons.privacy_tip_outlined,
                    size: 20,
                    color: AppTheme.mint,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isHindi
                          ? 'कैमरा अनुमति केवल तब माँगी जाती है जब आप "स्कैन करें" दबाते हैं।'
                          : 'Camera access is requested only when you tap Scan a Plant.',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppTheme.mint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            GlassButton(
              onPressed: onContinue,
              expand: true,
              icon: Icons.arrow_forward_rounded,
              label: isHindi ? 'आगे बढ़ें' : 'Continue',
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      opacity: value ? 0.56 : 0.40,
      borderColor: value
          ? AppTheme.emerald.withValues(alpha: 0.45)
          : AppTheme.mint.withValues(alpha: 0.16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value
                  ? AppTheme.emerald.withValues(alpha: 0.22)
                  : AppTheme.mint.withValues(alpha: 0.10),
              border: Border.all(
                color: value
                    ? AppTheme.emerald.withValues(alpha: 0.45)
                    : AppTheme.mint.withValues(alpha: 0.18),
              ),
            ),
            child: Icon(
              icon,
              color: value ? AppTheme.mint : AppTheme.secondaryText,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppTheme.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
