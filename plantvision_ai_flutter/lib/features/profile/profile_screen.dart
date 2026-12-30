// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../screens/sign_in_screen.dart';
import '../../shared/widgets/glass/glass.dart';
import '../journal/plant_journal_screen.dart';
import '../onboarding/models/crop_info.dart';
import '../onboarding/onboarding_providers.dart';
import '../onboarding/screens/crop_selection_screen.dart';
import '../onboarding/screens/farming_profile_screen.dart';
import '../onboarding/screens/onboarding_flow_screen.dart';

/// Design 04 Glassmorphism Profile ("You" tab) preserving Serverpod auth,
/// saved crops, farming profile, language switch, notification preference,
/// saved scans shortcut, and onboarding replay.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isSignedIn = false;
  bool _hasClient = false;

  @override
  void initState() {
    super.initState();
    try {
      _isSignedIn = client.auth.isAuthenticated;
      client.auth.authInfoListenable.addListener(_onAuthChanged);
      _hasClient = true;
    } catch (_) {
      _hasClient = false;
      _isSignedIn = false;
    }
  }

  @override
  void dispose() {
    if (_hasClient) {
      client.auth.authInfoListenable.removeListener(_onAuthChanged);
    }
    super.dispose();
  }

  void _onAuthChanged() {
    if (!mounted) return;
    setState(() => _isSignedIn = client.auth.isAuthenticated);
  }

  Future<void> _openSignIn() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (routeContext) => Scaffold(
          extendBodyBehindAppBar: true,
          appBar: const GlassAppBar(titleText: 'Sign In'),
          body: BotanicalBackground(
            child: Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(routeContext).top + kToolbarHeight,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: ResponsiveContentFrame(
                  maxWidth: 520,
                  child: SignInScreen(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: GlassButton(
                          label: 'Done',
                          expand: true,
                          onPressed: () => Navigator.of(routeContext).pop(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final vp = Responsive.of(context);
    final padH = Responsive.horizontalPadding(vp);
    final padB = Responsive.bottomPadding(vp);
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final lang = state.language;
    final isHindi = lang == AppLanguage.hi;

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
                  Text(
                    isHindi ? 'आपकी प्रोफ़ाइल' : 'You',
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),

                  // Account card
                  GlassCard(
                    enableBlur: true,
                    opacity: 0.52,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: _isSignedIn
                                      ? const [
                                          AppTheme.primaryGreen,
                                          AppTheme.primaryGreen,
                                        ]
                                      : [
                                          AppTheme.glassSurface,
                                          AppTheme.secondarySurface,
                                        ],
                                ),
                                border: Border.all(
                                  color: AppTheme.mint.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Icon(
                                _isSignedIn
                                    ? Icons.verified_user_outlined
                                    : Icons.person_outline_rounded,
                                size: 28,
                                color: _isSignedIn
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
                                    _isSignedIn
                                        ? (isHindi ? 'लॉग इन' : 'Signed In')
                                        : (isHindi
                                              ? 'अतिथि मोड'
                                              : 'Guest Mode'),
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _isSignedIn
                                        ? (isHindi
                                              ? 'Serverpod Cloud खाता जुड़ा है। ऑफ़लाइन ML और जर्नल हमेशा सक्रिय हैं।'
                                              : 'Serverpod Cloud account connected. Offline ML & journal always work.')
                                        : (isHindi
                                              ? 'वैकल्पिक: Serverpod Cloud खाते के लिए साइन इन करें। ऑफ़लाइन ML बिना साइन-इन काम करता है।'
                                              : 'Optional: sign in for Serverpod Cloud account. Offline ML works without sign-in.'),
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (_isSignedIn)
                          GlassButton(
                            label: isHindi ? 'लॉग आउट' : 'Sign out',
                            icon: Icons.logout_rounded,
                            variant: GlassButtonVariant.danger,
                            expand: true,
                            onPressed: () async => client.auth.signOutDevice(),
                          )
                        else
                          GlassButton(
                            label: isHindi ? 'साइन इन' : 'Sign in',
                            icon: Icons.login_rounded,
                            expand: true,
                            onPressed: _hasClient ? _openSignIn : null,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  GlassSectionHeader(
                    title: isHindi ? 'प्राथमिकताएँ' : 'Preferences',
                  ),
                  const SizedBox(height: 10),
                  GlassCard(
                    showShadow: false,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.language_rounded,
                            color: AppTheme.mint,
                          ),
                          title: Text(isHindi ? 'भाषा' : 'Language'),
                          subtitle: Text(lang.nativeName),
                          trailing: SegmentedButton<AppLanguage>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(
                                value: AppLanguage.en,
                                label: Text('EN'),
                              ),
                              ButtonSegment(
                                value: AppLanguage.hi,
                                label: Text('HI'),
                              ),
                            ],
                            selected: {lang},
                            onSelectionChanged: (sel) =>
                                controller.setLanguage(sel.first),
                          ),
                        ),
                        Divider(
                          height: 1,
                          color: AppTheme.mint.withValues(alpha: 0.12),
                        ),
                        ListTile(
                          leading: const Icon(
                            Icons.eco_outlined,
                            color: AppTheme.emerald,
                          ),
                          title: Text(
                            isHindi ? 'चुनी हुई फसलें' : 'Selected Crops',
                          ),
                          subtitle: Text(
                            isHindi
                                ? '${state.selectedCropIds.length} फसल चुनी गईं'
                                : '${state.selectedCropIds.length} crops selected',
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppTheme.mint,
                          ),
                          onTap: () {
                            Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (routeContext) => CropSelectionScreen(
                                  isStandaloneEdit: true,
                                  onContinue: () =>
                                      Navigator.of(routeContext).pop(),
                                ),
                              ),
                            );
                          },
                        ),
                        Divider(
                          height: 1,
                          color: AppTheme.mint.withValues(alpha: 0.12),
                        ),
                        ListTile(
                          leading: Icon(
                            state.farmingProfile?.icon ??
                                Icons.agriculture_outlined,
                            color: AppTheme.mint,
                          ),
                          title: Text(
                            isHindi ? 'खेती प्रोफ़ाइल' : 'Farming Profile',
                          ),
                          subtitle: Text(
                            state.farmingProfile?.title(lang) ??
                                (isHindi ? 'चयनित नहीं' : 'Not set'),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppTheme.mint,
                          ),
                          onTap: () {
                            Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (routeContext) => Scaffold(
                                  extendBodyBehindAppBar: true,
                                  appBar: GlassAppBar(
                                    titleText: isHindi
                                        ? 'खेती प्रोफ़ाइल'
                                        : 'Farming Profile',
                                  ),
                                  body: BotanicalBackground(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        top:
                                            MediaQuery.paddingOf(
                                              routeContext,
                                            ).top +
                                            kToolbarHeight,
                                      ),
                                      child: FarmingProfileScreen(
                                        onFinish: () =>
                                            Navigator.of(routeContext).pop(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        Divider(
                          height: 1,
                          color: AppTheme.mint.withValues(alpha: 0.12),
                        ),
                        SwitchListTile(
                          secondary: const Icon(
                            Icons.notifications_outlined,
                            color: AppTheme.mint,
                          ),
                          title: Text(isHindi ? 'सूचनाएँ' : 'Notifications'),
                          subtitle: Text(
                            isHindi
                                ? 'रिमाइंडर प्राथमिकता सहेजें।'
                                : 'Save alert preference locally.',
                          ),
                          value: state.preferences.notificationsEnabled,
                          onChanged: (v) => controller.setPermissions(
                            notificationsEnabled: v,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  GlassSectionHeader(
                    title: isHindi ? 'इतिहास और सेटअप' : 'Records & Setup',
                  ),
                  const SizedBox(height: 10),
                  GlassCard(
                    showShadow: false,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.book_outlined,
                            color: AppTheme.emerald,
                          ),
                          title: Text(
                            isHindi ? 'सहेजे गए स्कैन' : 'Saved Scans',
                          ),
                          subtitle: Text(
                            isHindi
                                ? 'अपने सहेजे गए ऑफ़लाइन स्कैन और रिपोर्ट देखें।'
                                : 'View your saved offline plant scan reports.',
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppTheme.mint,
                          ),
                          onTap: () {
                            Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => const PlantJournalScreen(),
                              ),
                            );
                          },
                        ),
                        Divider(
                          height: 1,
                          color: AppTheme.mint.withValues(alpha: 0.12),
                        ),
                        ListTile(
                          leading: const Icon(
                            Icons.replay_rounded,
                            color: AppTheme.mint,
                          ),
                          title: Text(
                            isHindi
                                ? 'ऑनबोर्डिंग फिर से चलाएँ'
                                : 'Replay Onboarding',
                          ),
                          subtitle: Text(
                            isHindi
                                ? 'भाषा, अनुमतियाँ, फसलें और प्रोफ़ाइल फिर से चुनें।'
                                : 'Review language, permissions, crops, and farming profile.',
                          ),
                          onTap: () async {
                            await controller.resetOnboarding();
                            if (!context.mounted) return;
                            await Navigator.of(
                              context,
                            ).pushAndRemoveUntil<void>(
                              MaterialPageRoute(
                                builder: (_) => const OnboardingFlowScreen(),
                              ),
                              (_) => false,
                            );
                          },
                        ),
                      ],
                    ),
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
