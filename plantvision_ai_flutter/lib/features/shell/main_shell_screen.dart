// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../community/community_placeholder_screen.dart';
import '../dashboard/home_dashboard_screen.dart';
import '../journal/plant_journal_screen.dart';
import '../market/market_placeholder_screen.dart';
import '../onboarding/models/crop_info.dart';
import '../onboarding/onboarding_providers.dart';
import '../profile/profile_screen.dart';
import '../scanner/scanner_screen.dart';

/// Responsive navigation shell preserving state across all 4 destinations:
/// Your Crops | Community | Market | You.
///
/// - Mobile (`< 600px`): exact floating glass bottom navigation bar.
/// - Tablet (`600px–1023px`): centered floating glass bottom navigation bar.
/// - Desktop (`>= 1024px`): collapsible frosted-ivory left [GlassSidebar].
class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  late int _index = widget.initialIndex;
  bool _sidebarCollapsed = false;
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

  void _selectTab(int i) {
    if (_index != i) setState(() => _index = i);
  }

  void _openScanner() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );
  }

  void _openJournal() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const PlantJournalScreen()),
    );
  }

  void _showNotificationsSheet(bool isHindi) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 680),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isHindi ? 'सूचनाएँ' : 'Notifications',
                style: Theme.of(ctx).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              GlassCard(
                showShadow: false,
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_paused_outlined,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isHindi
                            ? 'अभी कोई लाइव रोग अलर्ट या सूचना फ़ीड जुड़ी नहीं है।'
                            : 'No live notifications or regional alert feeds are connected yet.',
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingControllerProvider);
    final lang = onboarding.language;
    final isHindi = lang == AppLanguage.hi;

    final destinations = [
      GlassNavDestination(
        icon: Icons.eco_outlined,
        selectedIcon: Icons.eco_rounded,
        label: isHindi ? 'फसलें' : 'Your Crops',
      ),
      GlassNavDestination(
        icon: Icons.groups_outlined,
        selectedIcon: Icons.groups_rounded,
        label: isHindi ? 'समुदाय' : 'Community',
      ),
      GlassNavDestination(
        icon: Icons.storefront_outlined,
        selectedIcon: Icons.storefront_rounded,
        label: isHindi ? 'बाज़ार' : 'Market',
      ),
      GlassNavDestination(
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: isHindi ? 'आप' : 'You',
      ),
    ];

    final pages = IndexedStack(
      index: _index,
      children: [
        HomeDashboardScreen(onOpenProfile: () => _selectTab(3)),
        const CommunityPlaceholderScreen(),
        const MarketPlaceholderScreen(),
        const ProfileScreen(),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final vp = Responsive.classForWidth(constraints.maxWidth);

        if (vp == ViewportClass.desktop) {
          return Scaffold(
            body: BotanicalBackground(
              child: Row(
                children: [
                  GlassSidebar(
                    currentIndex: _index,
                    destinations: destinations,
                    onSelectTab: _selectTab,
                    onOpenScanner: _openScanner,
                    onOpenJournal: _openJournal,
                    onOpenNotifications: () => _showNotificationsSheet(isHindi),
                    collapsed: _sidebarCollapsed,
                    onToggleCollapsed: () =>
                        setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                    isHindi: isHindi,
                    isSignedIn: _isSignedIn,
                    profileSubtitle: onboarding.farmingProfile?.title(lang),
                  ),
                  Expanded(child: pages),
                ],
              ),
            ),
          );
        }

        final bottomNav = GlassBottomNavigation(
          currentIndex: _index,
          onTap: _selectTab,
          destinations: destinations,
        );

        return Scaffold(
          extendBody: true,
          body: BotanicalBackground(child: pages),
          bottomNavigationBar: vp == ViewportClass.tablet
              ? Align(
                  alignment: Alignment.bottomCenter,
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: bottomNav,
                  ),
                )
              : bottomNav,
        );
      },
    );
  }
}
