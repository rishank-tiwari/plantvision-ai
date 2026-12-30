import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantvision_ai/core/theme/app_theme.dart';
import 'package:plantvision_ai/features/onboarding/data/onboarding_storage.dart';
import 'package:plantvision_ai/features/onboarding/models/crop_info.dart';
import 'package:plantvision_ai/features/onboarding/onboarding_providers.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';
import 'package:plantvision_ai/features/scanner/scanner_screen.dart';
import 'package:plantvision_ai/features/shell/main_shell_screen.dart';
import 'package:plantvision_ai/shared/widgets/glass/glass_bottom_navigation.dart';
import 'package:plantvision_ai/shared/widgets/glass/glass_sidebar.dart';

class _InMemoryOnboardingStorage implements OnboardingStorage {
  _InMemoryOnboardingStorage(this._prefs);
  OnboardingPreferences _prefs;

  @override
  Future<OnboardingPreferences> load() async => _prefs;

  @override
  Future<void> save(OnboardingPreferences preferences) async =>
      _prefs = preferences;

  @override
  Future<void> clear() async => _prefs = const OnboardingPreferences();
}

class _EmptyOfflineStore implements OfflineScanHistoryStore {
  @override
  Future<List<OfflineScanRecord>> loadAll() async => const [];
  @override
  Future<OfflineScanRecord> saveScan({
    required report,
    imageBytes,
    qualityWarning,
  }) => throw UnimplementedError();
  @override
  Future<void> deleteById(String id) async {}
  @override
  Future<void> clearAll() async {}
  @override
  Future<Uint8List?> readImageBytes(OfflineScanRecord record) async => null;
}

Future<ProviderContainer> _createSeededContainer() async {
  final storage = _InMemoryOnboardingStorage(
    const OnboardingPreferences(
      hasCompletedOnboarding: true,
      language: AppLanguage.en,
      farmingProfile: FarmingProfile.fieldFarming,
      selectedCropIds: [
        'tomato',
        'potato',
        'apple',
        'maize',
        'grape',
        'capsicum_chilli',
        'blueberry',
      ],
    ),
  );
  final container = ProviderContainer(
    overrides: [
      onboardingStorageProvider.overrideWithValue(storage),
      offlineScanHistoryStoreProvider.overrideWithValue(_EmptyOfflineStore()),
    ],
  );
  await container.read(onboardingControllerProvider.notifier).load();
  return container;
}

void main() {
  const viewports = <String, Size>{
    'mobile_375x812': Size(375, 812),
    'tablet_768x1024': Size(768, 1024),
    'laptop_1366x768': Size(1366, 768),
    'desktop_1440x900': Size(1440, 900),
    'large_desktop_1920x1080': Size(1920, 1080),
  };

  for (final entry in viewports.entries) {
    testWidgets('MainShellScreen renders cleanly at ${entry.key}', (
      tester,
    ) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = await _createSeededContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const MainShellScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final isDesktop = entry.value.width >= 1024;
      if (isDesktop) {
        expect(find.byType(GlassSidebar), findsOneWidget);
        expect(find.byType(GlassBottomNavigation), findsNothing);
        expect(find.text('Crop Health Dashboard'), findsOneWidget);
      } else {
        expect(find.byType(GlassBottomNavigation), findsOneWidget);
        expect(find.byType(GlassSidebar), findsNothing);
      }

      if (entry.value.width >= 600) {
        expect(find.byType(GridView), findsOneWidget);
        expect(find.text('Tomato'), findsOneWidget);
      }

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Desktop sidebar collapses, expands, and switches all 4 tabs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = await _createSeededContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const MainShellScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Collapse sidebar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Expand sidebar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Community').first);
    await tester.pumpAndSettle();
    expect(find.text('No community posts yet'), findsOneWidget);

    await tester.tap(find.text('Market').first);
    await tester.pumpAndSettle();
    expect(find.text('Verified market data coming soon'), findsOneWidget);

    await tester.tap(find.text('You').first);
    await tester.pumpAndSettle();
    expect(find.text('Guest Mode'), findsWidgets);

    await tester.tap(find.text('Your Crops').first);
    await tester.pumpAndSettle();
    expect(find.text('Crop Health Dashboard'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('ScannerScreen renders cleanly on mobile, tablet, and desktop', (
    tester,
  ) async {
    final container = await _createSeededContainer();
    addTearDown(container.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in const [
      Size(375, 812),
      Size(768, 1024),
      Size(1440, 900),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ScannerScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    }
  });
}
