import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantvision_ai/core/theme/app_theme.dart';
import 'package:plantvision_ai/features/onboarding/data/onboarding_storage.dart';
import 'package:plantvision_ai/features/onboarding/onboarding_providers.dart';
import 'package:plantvision_ai/features/onboarding/screens/onboarding_flow_screen.dart';
import 'package:plantvision_ai/features/onboarding/widgets/onboarding_responsive_frame.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';
import 'package:plantvision_ai/shared/widgets/glass/glass_bottom_navigation.dart';
import 'package:plantvision_ai/shared/widgets/glass/glass_sidebar.dart';

class _MemOnboarding implements OnboardingStorage {
  OnboardingPreferences _prefs = const OnboardingPreferences();
  @override
  Future<OnboardingPreferences> load() async => _prefs;
  @override
  Future<void> save(OnboardingPreferences preferences) async =>
      _prefs = preferences;
  @override
  Future<void> clear() async => _prefs = const OnboardingPreferences();
}

class _EmptyHistory implements OfflineScanHistoryStore {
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

Widget _app() {
  return ProviderScope(
    overrides: [
      onboardingStorageProvider.overrideWithValue(_MemOnboarding()),
      offlineScanHistoryStoreProvider.overrideWithValue(_EmptyHistory()),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: const OnboardingFlowScreen(),
    ),
  );
}

void main() {
  const viewports = <String, Size>{
    '375x812': Size(375, 812),
    '768x1024': Size(768, 1024),
    '1366x768': Size(1366, 768),
    '1440x900': Size(1440, 900),
    '1920x1080': Size(1920, 1080),
  };

  for (final entry in viewports.entries) {
    testWidgets(
      'All 5 onboarding steps render cleanly at ${entry.key}',
      (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_app());
        await tester.pumpAndSettle();

        // Step 1: Language Selection
        expect(find.text('Choose your language'), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (entry.value.width >= 1024) {
          final btnSize = tester.getSize(find.text('Continue'));
          expect(btnSize.width, lessThan(800));
        }

        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 2: AI Plant Disease Detection carousel
        expect(find.text('AI Plant Disease Detection'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();

        // Step 3: Helpful Permissions
        expect(find.text('Helpful permissions'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 4: Select your crops
        expect(find.text('Select your crops'), findsOneWidget);
        final expectedCols = OnboardingResponsiveFrame.cropColumnsForViewport(
          entry.value.width,
        );
        final grid = tester.widget<GridView>(find.byType(GridView));
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, expectedCols);

        // Verify crop card size is controlled (no giant 450px dinner plates!)
        final appleCardSize = tester.getSize(find.text('Apple'));
        expect(appleCardSize.width, lessThan(220));

        await tester.tap(find.text('Apple'));
        await tester.pumpAndSettle();
        expect(find.text('1 selected'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        // Step 5: How do you grow?
        expect(find.text('How do you grow?'), findsOneWidget);
        await tester.tap(find.text('Field farming'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Complete onboarding -> MainShellScreen navigation check!
        await tester.tap(find.text('Go to Dashboard'));
        await tester.pumpAndSettle();

        if (entry.value.width >= 1024) {
          expect(find.byType(GlassSidebar), findsOneWidget);
          expect(find.byType(GlassBottomNavigation), findsNothing);
        } else {
          expect(find.byType(GlassBottomNavigation), findsOneWidget);
          expect(find.byType(GlassSidebar), findsNothing);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}
