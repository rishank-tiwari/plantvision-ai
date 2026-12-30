// Serverpod's Flutter packages still build on package:flutter/material.dart.
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/glass/glass.dart';
import '../models/crop_info.dart';
import '../onboarding_providers.dart';
import '../widgets/onboarding_responsive_frame.dart';

class _SlideData {
  const _SlideData({
    required this.icon,
    required this.accentIcon,
    required this.titleEn,
    required this.titleHi,
    required this.bodyEn,
    required this.bodyHi,
    required this.badgeEn,
    required this.badgeHi,
    required this.accentColor,
  });

  final IconData icon;
  final IconData accentIcon;
  final String titleEn;
  final String titleHi;
  final String bodyEn;
  final String bodyHi;
  final String badgeEn;
  final String badgeHi;
  final Color accentColor;
}

const List<_SlideData> _slides = [
  _SlideData(
    icon: Icons.document_scanner_outlined,
    accentIcon: Icons.memory_rounded,
    titleEn: 'AI Plant Disease Detection',
    titleHi: 'AI पौधा रोग पहचान',
    bodyEn:
        'Snap a leaf to screen 38 PlantVillage crop conditions on-device with MobileNetV3Small, even offline.',
    bodyHi:
        'मोबाइल कैमरे से पत्ती की जाँच करें। ऑन-डिवाइस MobileNetV3Small 38 फसल स्थितियों की पहचान करता है।',
    badgeEn: 'ON-DEVICE ML',
    badgeHi: 'ऑन-डिवाइस ML',
    accentColor: AppTheme.emerald,
  ),
  _SlideData(
    icon: Icons.health_and_safety_outlined,
    accentIcon: Icons.auto_awesome_outlined,
    titleEn: 'Smart Plant Health Analysis',
    titleHi: 'स्मार्ट पौधा स्वास्थ्य विश्लेषण',
    bodyEn:
        'Get structured offline disease reports, ICAR/KVK-grounded care steps, and honest OOD confidence warnings when photos are unclear.',
    bodyHi:
        'संरचित ऑफ़लाइन रोग रिपोर्ट, देखभाल सुझाव और अस्पष्ट या असमर्थित फ़ोटो पर स्पष्ट चेतावनी प्राप्त करें।',
    badgeEn: 'OFFLINE KNOWLEDGE',
    badgeHi: 'ऑफ़लाइन ज्ञानकोश',
    accentColor: AppTheme.darkForestGreen,
  ),
  _SlideData(
    icon: Icons.groups_outlined,
    accentIcon: Icons.eco_outlined,
    titleEn: 'Farming Community',
    titleHi: 'किसान समुदाय',
    bodyEn:
        'Connect with fellow growers, share recovery stories, and learn from real field observations.',
    bodyHi:
        'अन्य किसानों और बागवानों से जुड़ें, अनुभव साझा करें और व्यावहारिक सलाह पाएं।',
    badgeEn: 'COMMUNITY HUB',
    badgeHi: 'समुदाय मंच',
    accentColor: AppTheme.mint,
  ),
  _SlideData(
    icon: Icons.auto_graph_outlined,
    accentIcon: Icons.menu_book_outlined,
    titleEn: 'Better Growing Guidance',
    titleHi: 'बेहतर खेती मार्गदर्शन',
    bodyEn:
        'Keep your selected crops, pest guides, and practical cultivation tips organized in one calm dashboard.',
    bodyHi:
        'अपनी चुनी हुई फसलें, कीट गाइड और खेती के सुझाव एक ही डैशबोर्ड में देखें।',
    badgeEn: 'CROP INTELLIGENCE',
    badgeHi: 'फसल मार्गदर्शन',
    accentColor: AppTheme.mutedOlive,
  ),
];

/// Four-slide botanical glassmorphism feature introduction carousel.
class OnboardingCarouselScreen extends ConsumerStatefulWidget {
  const OnboardingCarouselScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  ConsumerState<OnboardingCarouselScreen> createState() =>
      _OnboardingCarouselScreenState();
}

class _OnboardingCarouselScreenState
    extends ConsumerState<OnboardingCarouselScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onContinue();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isHindi =
        ref.watch(onboardingControllerProvider).language == AppLanguage.hi;
    final isLast = _index == _slides.length - 1;

    return SafeArea(
      top: false,
      child: OnboardingResponsiveFrame(
        maxWidth: OnboardingResponsiveFrame.defaultMaxWidth,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: widget.onContinue,
                    child: Text(isHindi ? 'छोड़ें' : 'Skip'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final slide = _slides[i];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 16),
                        _BotanicalSlideIllustration(slide: slide),
                        const SizedBox(height: 30),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: slide.accentColor.withValues(alpha: 0.14),
                            border: Border.all(
                              color: slide.accentColor.withValues(alpha: 0.38),
                            ),
                          ),
                          child: Text(
                            isHindi ? slide.badgeHi : slide.badgeEn,
                            style: textTheme.labelSmall?.copyWith(
                              color: slide.accentColor,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isHindi ? slide.titleHi : slide.titleEn,
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall?.copyWith(
                            color: AppTheme.primaryText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GlassCard(
                          opacity: 0.36,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          showShadow: false,
                          child: Text(
                            i == 0 && kIsWeb
                                ? (isHindi
                                      ? 'वेब पर PlantVision AI देखें। 38 फसल स्थितियों के लिए ऑन-डिवाइस MobileNetV3Small निदान Android पर चलता है।'
                                      : 'Explore PlantVision AI on web. On-device MobileNetV3Small diagnosis for 38 crop conditions runs natively on Android.')
                                : (isHindi ? slide.bodyHi : slide.bodyEn),
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppTheme.secondaryText,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
              child: Row(
                children: [
                  Row(
                    children: List.generate(
                      _slides.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _index == i ? 28 : 8,
                        decoration: BoxDecoration(
                          color: _index == i
                              ? AppTheme.emerald
                              : AppTheme.mint.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  GlassButton(
                    onPressed: _next,
                    icon: isLast
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded,
                    label: isLast
                        ? (isHindi ? 'शुरू करें' : 'Get Started')
                        : (isHindi ? 'आगे' : 'Next'),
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

class _BotanicalSlideIllustration extends StatelessWidget {
  const _BotanicalSlideIllustration({required this.slide});

  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 204,
            height: 204,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  slide.accentColor.withValues(alpha: 0.24),
                  slide.accentColor.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          GlassCard(
            enableBlur: true,
            blurSigma: 12,
            borderRadius: 999,
            opacity: 0.44,
            padding: const EdgeInsets.all(24),
            borderColor: slide.accentColor.withValues(alpha: 0.34),
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    slide.accentColor,
                    AppTheme.primaryGreen,
                  ],
                ),
              ),
              child: Icon(
                slide.icon,
                size: 52,
                color: AppTheme.white,
              ),
            ),
          ),
          Positioned(
            top: 22,
            right: 22,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.glassSurface.withValues(alpha: 0.85),
                border: Border.all(
                  color: AppTheme.mint.withValues(alpha: 0.38),
                ),
              ),
              child: Icon(
                slide.accentIcon,
                size: 20,
                color: AppTheme.mint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
