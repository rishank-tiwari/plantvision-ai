// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../onboarding/models/crop_info.dart';
import '../onboarding/onboarding_providers.dart';

/// Design 04 Glassmorphism Market section (strictly zero fake prices).
class MarketPlaceholderScreen extends ConsumerWidget {
  const MarketPlaceholderScreen({super.key});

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
                              isHindi ? 'कृषि बाज़ार' : 'Market',
                              style: textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isHindi
                                  ? 'मंडी भाव और कृषि उत्पाद'
                                  : 'Mandi prices & agri products',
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
                          color: AppTheme.warning.withValues(alpha: 0.16),
                          border: Border.all(
                            color: AppTheme.warning.withValues(alpha: 0.42),
                          ),
                        ),
                        child: Text(
                          isHindi ? 'जल्द आ रहा है' : 'Coming soon',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppTheme.warning,
                            fontWeight: FontWeight.w700,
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
                            Icons.storefront_outlined,
                            size: 36,
                            color: AppTheme.mint,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isHindi
                              ? 'सत्यापित बाज़ार डेटा जल्द उपलब्ध होगा'
                              : 'Verified market data coming soon',
                          textAlign: TextAlign.center,
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isHindi
                              ? 'हम कोई अनुमानित मंडी भाव या नकली उत्पाद मूल्य नहीं दिखाते। आधिकारिक डेटा फ़ीड जुड़ने पर लाइव भाव यहाँ दिखेंगे।'
                              : 'Live mandi rates and verified agricultural inputs are not connected yet. No fabricated prices are displayed.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(height: 1.45),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  GlassSectionHeader(
                    title: isHindi ? 'बाज़ार अनुभाग' : 'Upcoming Sections',
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MarketCategoryCard(
                          icon: Icons.currency_rupee_rounded,
                          title: isHindi ? 'मंडी भाव' : 'Mandi Prices',
                          subtitle: isHindi ? 'जल्द आ रहा है' : 'Coming soon',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MarketCategoryCard(
                          icon: Icons.local_shipping_outlined,
                          title: isHindi ? 'कृषि उत्पाद' : 'Agri Inputs',
                          subtitle: isHindi ? 'जल्द आ रहा है' : 'Coming soon',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MarketCategoryCard(
                          icon: Icons.show_chart_rounded,
                          title: isHindi ? 'मूल्य रुझान' : 'Price Trends',
                          subtitle: isHindi ? 'जल्द आ रहा है' : 'Coming soon',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MarketCategoryCard(
                          icon: Icons.search_rounded,
                          title: isHindi ? 'उत्पाद खोज' : 'Discovery',
                          subtitle: isHindi ? 'जल्द आ रहा है' : 'Coming soon',
                        ),
                      ),
                    ],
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

class _MarketCategoryCard extends StatelessWidget {
  const _MarketCategoryCard({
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.mint, size: 24),
          const SizedBox(height: 12),
          Text(title, style: textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: textTheme.labelSmall?.copyWith(
              color: AppTheme.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
