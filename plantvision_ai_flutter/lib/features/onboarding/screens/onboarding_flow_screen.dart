// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/glass/glass.dart';
import '../../shell/main_shell_screen.dart';
import '../onboarding_providers.dart';
import '../widgets/onboarding_responsive_frame.dart';
import 'crop_selection_screen.dart';
import 'farming_profile_screen.dart';
import 'language_screen.dart';
import 'onboarding_carousel_screen.dart';
import 'permissions_screen.dart';

/// Sequential onboarding flow styled with Design 04 Glassmorphism:
/// Language -> 4-Slide Carousel -> Permissions -> Crop Selection -> Farming Profile.
class OnboardingFlowScreen extends ConsumerStatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  ConsumerState<OnboardingFlowScreen> createState() =>
      _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends ConsumerState<OnboardingFlowScreen> {
  int _step = 0;
  static const int _totalSteps = 5;

  void _next() {
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  Future<void> _finish() async {
    await ref.read(onboardingControllerProvider.notifier).completeOnboarding();
    if (!mounted) return;
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = <Widget>[
      LanguageScreen(onContinue: _next),
      OnboardingCarouselScreen(onContinue: _next),
      PermissionsScreen(onContinue: _next),
      CropSelectionScreen(onContinue: _next, showBackButton: false),
      FarmingProfileScreen(onFinish: _finish),
    ];

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) _back();
      },
      child: Scaffold(
        body: BotanicalBackground(
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: OnboardingResponsiveFrame(
                  maxWidth: _step == 3
                      ? OnboardingResponsiveFrame.wideMaxWidth
                      : OnboardingResponsiveFrame.defaultMaxWidth,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 12, 0, 4),
                    child: Row(
                      children: [
                        if (_step > 0)
                          IconButton(
                            tooltip: 'Back',
                            onPressed: _back,
                            visualDensity: VisualDensity.compact,
                            style: IconButton.styleFrom(
                              backgroundColor: AppTheme.glassSurface.withValues(
                                alpha: 0.45,
                              ),
                              foregroundColor: AppTheme.primaryText,
                              side: BorderSide(
                                color: AppTheme.mint.withValues(alpha: 0.18),
                              ),
                            ),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                            ),
                          )
                        else
                          const SizedBox(width: 40, height: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (_step + 1) / _totalSteps,
                              minHeight: 5,
                              backgroundColor: AppTheme.mint.withValues(
                                alpha: 0.14,
                              ),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.emerald,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${_step + 1}/$_totalSteps',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppTheme.mint,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  child: KeyedSubtree(
                    key: ValueKey(_step),
                    child: steps[_step],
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
