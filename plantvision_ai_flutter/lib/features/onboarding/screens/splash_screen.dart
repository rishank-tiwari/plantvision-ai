// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/glass/glass.dart';
import '../../../shared/widgets/plantvision_logo.dart';
import '../../shell/main_shell_screen.dart';
import '../onboarding_providers.dart';
import 'onboarding_flow_screen.dart';

/// Branded dark emerald glassmorphism launch splash that restores saved
/// onboarding preferences and transitions smoothly into the app.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.splashDelay = const Duration(milliseconds: 900),
  });

  final Duration splashDelay;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeOutBack),
    );
    _anim.forward();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait<Object?>([
      ref.read(onboardingControllerProvider.notifier).load(),
      Future<void>.delayed(widget.splashDelay),
    ]);
    if (!mounted) return;
    final prefs = ref.read(onboardingControllerProvider).preferences;

    final destination = prefs.hasCompletedOnboarding
        ? const MainShellScreen()
        : const OnboardingFlowScreen();

    await Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: BotanicalBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GlassCard(
                        enableBlur: true,
                        blurSigma: 14,
                        borderRadius: 34,
                        opacity: 0.40,
                        padding: const EdgeInsets.all(18),
                        borderColor: AppTheme.emerald.withValues(alpha: 0.40),
                        child: const PlantVisionLogo(size: 84),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        'PlantVision AI',
                        style: textTheme.displaySmall?.copyWith(
                          color: AppTheme.primaryText,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: AppTheme.glassSurface.withValues(alpha: 0.45),
                          border: Border.all(
                            color: AppTheme.mint.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          'Smart crop care • Offline-first plant health',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppTheme.mint,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 48),
                      SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppTheme.emerald.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
