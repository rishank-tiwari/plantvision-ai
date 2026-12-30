// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../onboarding/models/crop_info.dart';
import '../onboarding/onboarding_providers.dart';

/// Design 04 Glassmorphism Community Hub.
///
/// Honest empty state: `CommunityEndpoint` is not yet implemented on the
/// Serverpod backend, so zero fabricated posts or users are displayed.
class CommunityPlaceholderScreen extends ConsumerWidget {
  const CommunityPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final vp = Responsive.of(context);
    final padH = Responsive.horizontalPadding(vp);
    final padB = Responsive.bottomPadding(vp);
    final isHindi =
        ref.watch(onboardingControllerProvider).language == AppLanguage.hi;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            padH,
            vp == ViewportClass.desktop ? 24 : 12,
            padH,
            padB,
          ),
          children: [
            ResponsiveContentFrame(
              maxWidth: Responsive.secondaryPageMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isHindi ? 'किसान समुदाय' : 'Community',
                              style: textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isHindi
                                  ? 'वास्तविक पौधों की तस्वीरें और अनुभव'
                                  : 'Grower feed • Field observations',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppTheme.mint,
                              ),
                            ),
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
                          color: AppTheme.glassSurface.withValues(alpha: 0.6),
                          border: Border.all(
                            color: AppTheme.mint.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          isHindi ? 'जल्द आ रहा है' : 'Backend pending',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppTheme.mint,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  GlassCard(
                    enableBlur: true,
                    opacity: 0.50,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.emerald.withValues(alpha: 0.18),
                            border: Border.all(
                              color: AppTheme.mint.withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Icon(
                            Icons.groups_outlined,
                            size: 36,
                            color: AppTheme.mint,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isHindi
                              ? 'समुदाय फ़ीड जल्द तैयार होगा'
                              : 'No community posts yet',
                          textAlign: TextAlign.center,
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isHindi
                              ? 'CommunityEndpoint अभी सर्वर पर उपलब्ध नहीं है। हम कोई नकली पोस्ट या सदस्य नहीं दिखाते।'
                              : 'The `community_post` database table exists, but the Serverpod `CommunityEndpoint` is not built yet. No fake members or sample posts are shown.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(height: 1.45),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  GlassSectionHeader(
                    title: isHindi ? 'आगामी सुविधाएँ' : 'Planned Capabilities',
                  ),
                  const SizedBox(height: 10),
                  _PlannedFeatureTile(
                    icon: Icons.add_photo_alternate_outlined,
                    title: isHindi
                        ? 'पौधा पोस्ट साझा करें'
                        : 'Create plant post',
                    subtitle: isHindi
                        ? 'वास्तविक स्कैन के साथ फोटो और कैप्शन जोड़ें।'
                        : 'Share real leaf photos, captions, and crop notes.',
                  ),
                  const SizedBox(height: 8),
                  _PlannedFeatureTile(
                    icon: Icons.favorite_border_rounded,
                    title: isHindi ? 'लाइक और टिप्पणियाँ' : 'Likes & comments',
                    subtitle: isHindi
                        ? 'अन्य किसानों के साथ रोग पहचान पर चर्चा करें।'
                        : 'Sign in to like, reply, and help fellow growers.',
                  ),
                  const SizedBox(height: 8),
                  _PlannedFeatureTile(
                    icon: Icons.visibility_outlined,
                    title: isHindi ? 'अतिथि ब्राउज़िंग' : 'Guest browsing',
                    subtitle: isHindi
                        ? 'लॉग इन किए बिना भी समुदाय पोस्ट देखें।'
                        : 'Public posts will remain browsable without signing in.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlannedFeatureTile extends StatelessWidget {
  const _PlannedFeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      showShadow: false,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppTheme.mint.withValues(alpha: 0.12),
            ),
            child: Icon(icon, color: AppTheme.mint, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                Text(subtitle, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
