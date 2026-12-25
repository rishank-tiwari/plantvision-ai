// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/widgets/glass/glass.dart';
import '../community/community_placeholder_screen.dart';
import '../dashboard/home_dashboard_screen.dart';
import '../market/market_placeholder_screen.dart';
import '../onboarding/models/crop_info.dart';
import '../onboarding/onboarding_providers.dart';
import '../profile/profile_screen.dart';

/// Design 04 floating glass bottom navigation shell preserving state across
/// all 4 destinations: Your Crops | Community | Market | You.
class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  late int _index = widget.initialIndex;

  void _selectTab(int i) {
    if (_index != i) setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final isHindi =
        ref.watch(onboardingControllerProvider).language == AppLanguage.hi;

    return Scaffold(
      extendBody: true,
      body: BotanicalBackground(
        child: IndexedStack(
          index: _index,
          children: [
            HomeDashboardScreen(onOpenProfile: () => _selectTab(3)),
            const CommunityPlaceholderScreen(),
            const MarketPlaceholderScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: GlassBottomNavigation(
        currentIndex: _index,
        onTap: _selectTab,
        destinations: [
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
        ],
      ),
    );
  }
}
