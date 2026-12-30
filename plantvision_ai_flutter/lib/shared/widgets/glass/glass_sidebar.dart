import 'dart:ui';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../plantvision_logo.dart';
import 'glass_bottom_navigation.dart';

/// Collapsible frosted-ivory left sidebar for desktop viewports (`>= 1024px`).
///
/// Mirrors PlantVision AI's Vibrant Botanical Glassmorphism identity and keeps
/// navigation state synchronized with [MainShellScreen]'s [IndexedStack].
class GlassSidebar extends StatelessWidget {
  const GlassSidebar({
    super.key,
    required this.currentIndex,
    required this.destinations,
    required this.onSelectTab,
    required this.onOpenScanner,
    required this.onOpenJournal,
    required this.onOpenNotifications,
    required this.collapsed,
    required this.onToggleCollapsed,
    required this.isHindi,
    this.profileSubtitle,
    this.isSignedIn = false,
  });

  final int currentIndex;
  final List<GlassNavDestination> destinations;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenScanner;
  final VoidCallback onOpenJournal;
  final VoidCallback onOpenNotifications;
  final bool collapsed;
  final VoidCallback onToggleCollapsed;
  final bool isHindi;
  final String? profileSubtitle;
  final bool isSignedIn;

  static const double expandedWidth = 248;
  static const double collapsedWidth = 80;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final targetWidth = collapsed ? collapsedWidth : expandedWidth;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: targetWidth,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: AppTheme.cardBorder.withValues(alpha: 0.9),
            width: 1.1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkForestText.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: ColoredBox(
            color: AppTheme.mainCard.withValues(alpha: 0.94),
            child: SafeArea(
              right: false,
              child: LayoutBuilder(
                builder: (context, sbConstraints) {
                  final isCompact = collapsed || sbConstraints.maxWidth < 190;
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 10 : 14,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: isCompact
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.stretch,
                      children: [
                        // Branding + collapse toggle
                        if (isCompact)
                          Column(
                            children: [
                              const PlantVisionLogo(size: 40),
                              const SizedBox(height: 10),
                              IconButton(
                                tooltip: isHindi ? 'बढ़ाएँ' : 'Expand sidebar',
                                onPressed: onToggleCollapsed,
                                icon: const Icon(Icons.chevron_right_rounded),
                                color: AppTheme.darkForestText,
                                style: IconButton.styleFrom(
                                  backgroundColor: AppTheme.secondarySurface
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          )
                        else
                          Row(
                            children: [
                              const PlantVisionLogo(size: 40),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PlantVision AI',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.titleMedium?.copyWith(
                                        color: AppTheme.darkForestText,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      isHindi
                                          ? 'स्मार्ट फ़सल साथी'
                                          : 'Smart Crop Care',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: AppTheme.primaryGreen,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: isHindi
                                    ? 'छोटा करें'
                                    : 'Collapse sidebar',
                                onPressed: onToggleCollapsed,
                                icon: const Icon(
                                  Icons.menu_open_rounded,
                                  size: 20,
                                ),
                                color: AppTheme.secondaryText,
                              ),
                            ],
                          ),
                        const SizedBox(height: 20),

                        // Primary Scan CTA
                        _SidebarCtaButton(
                          collapsed: isCompact,
                          label: isHindi ? 'पौधा स्कैन करें' : 'Scan a Plant',
                          onTap: onOpenScanner,
                        ),
                        const SizedBox(height: 18),

                        if (!isCompact) ...[
                          Padding(
                            padding: const EdgeInsets.only(left: 10, bottom: 6),
                            child: Text(
                              isHindi ? 'नेविगेशन' : 'WORKSPACE',
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 10.5,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.secondaryText,
                              ),
                            ),
                          ),
                        ],

                        // Primary destinations (Your Crops, Community, Market, Profile)
                        for (var i = 0; i < destinations.length; i++) ...[
                          _SidebarNavTile(
                            icon: destinations[i].icon,
                            selectedIcon: destinations[i].selectedIcon,
                            label: destinations[i].label,
                            selected: i == currentIndex,
                            collapsed: isCompact,
                            onTap: () => onSelectTab(i),
                          ),
                          const SizedBox(height: 4),
                        ],
                        const SizedBox(height: 12),
                        Divider(
                          height: 1,
                          color: AppTheme.cardBorder.withValues(alpha: 0.8),
                        ),
                        const SizedBox(height: 12),

                        // Utility links (Journal & Notifications)
                        _SidebarNavTile(
                          icon: Icons.book_outlined,
                          selectedIcon: Icons.book_rounded,
                          label: isHindi ? 'जर्नल' : 'Plant Journal',
                          selected: false,
                          collapsed: isCompact,
                          onTap: onOpenJournal,
                        ),
                        const SizedBox(height: 4),
                        _SidebarNavTile(
                          icon: Icons.notifications_outlined,
                          selectedIcon: Icons.notifications_rounded,
                          label: isHindi ? 'सूचनाएँ' : 'Notifications',
                          selected: false,
                          collapsed: isCompact,
                          onTap: onOpenNotifications,
                        ),

                        const Spacer(),

                        // Bottom profile summary card
                        InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => onSelectTab(3),
                          child: Container(
                            padding: EdgeInsets.all(isCompact ? 8 : 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: AppTheme.secondarySurface.withValues(
                                alpha: 0.65,
                              ),
                              border: Border.all(color: AppTheme.cardBorder),
                            ),
                            child: isCompact
                                ? Tooltip(
                                    message: isHindi ? 'प्रोफ़ाइल' : 'Profile',
                                    child: const Icon(
                                      Icons.person_outline_rounded,
                                      color: AppTheme.primaryGreen,
                                      size: 22,
                                    ),
                                  )
                                : Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              AppTheme.brightLeafGreen,
                                              AppTheme.primaryGreen,
                                            ],
                                          ),
                                        ),
                                        child: Icon(
                                          isSignedIn
                                              ? Icons.verified_user_outlined
                                              : Icons.person_outline_rounded,
                                          size: 18,
                                          color: AppTheme.white,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isSignedIn
                                                  ? (isHindi
                                                        ? 'लॉग इन'
                                                        : 'Signed In')
                                                  : (isHindi
                                                        ? 'अतिथि मोड'
                                                        : 'Guest Mode'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.labelLarge
                                                  ?.copyWith(
                                                    color:
                                                        AppTheme.darkForestText,
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            Text(
                                              profileSubtitle ??
                                                  (isHindi
                                                      ? 'प्रोफ़ाइल खोलें'
                                                      : 'Manage profile'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.labelSmall
                                                  ?.copyWith(
                                                    fontSize: 10.5,
                                                    color:
                                                        AppTheme.secondaryText,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarCtaButton extends StatelessWidget {
  const _SidebarCtaButton({
    required this.collapsed,
    required this.label,
    required this.onTap,
  });

  final bool collapsed;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: 46,
      padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF338754), AppTheme.primaryGreen],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.photo_camera_rounded,
            color: AppTheme.white,
            size: 19,
          ),
          if (!collapsed) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    final ink = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: content,
      ),
    );

    return collapsed ? Tooltip(message: label, child: ink) : ink;
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.collapsed,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppTheme.primaryGreen : AppTheme.secondaryText;
    final tile = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: 44,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? AppTheme.highlight.withValues(alpha: 0.55)
                : Colors.transparent,
            border: selected
                ? Border.all(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.25),
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment: collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(selected ? selectedIcon : icon, color: fg, size: 21),
              if (!collapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected
                          ? AppTheme.darkForestText
                          : AppTheme.secondaryText,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return collapsed ? Tooltip(message: label, child: tile) : tile;
  }
}
