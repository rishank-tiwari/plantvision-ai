import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantvision_ai/core/theme/app_theme.dart';
import 'package:plantvision_ai/features/community/community_placeholder_screen.dart';
import 'package:plantvision_ai/features/dashboard/crop_info_sheet.dart';
import 'package:plantvision_ai/features/journal/plant_journal_screen.dart';
import 'package:plantvision_ai/features/market/market_placeholder_screen.dart';
import 'package:plantvision_ai/features/onboarding/data/onboarding_storage.dart';
import 'package:plantvision_ai/features/onboarding/models/crop_info.dart';
import 'package:plantvision_ai/features/onboarding/onboarding_providers.dart';
import 'package:plantvision_ai/features/onboarding/screens/splash_screen.dart';
import 'package:plantvision_ai/features/profile/profile_screen.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';

class _MemOnboarding implements OnboardingStorage {
  OnboardingPreferences _prefs;
  _MemOnboarding([OnboardingPreferences? initial])
    : _prefs =
          initial ??
          const OnboardingPreferences(
            hasCompletedOnboarding: true,
            selectedCropIds: ['apple', 'tomato'],
            farmingProfile: FarmingProfile.fieldFarming,
          );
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

Widget _wrap(Widget child, {OnboardingPreferences? prefs}) {
  return ProviderScope(
    overrides: [
      onboardingStorageProvider.overrideWithValue(_MemOnboarding(prefs)),
      offlineScanHistoryStoreProvider.overrideWithValue(_EmptyHistory()),
    ],
    child: MaterialApp(theme: AppTheme.light(), home: child),
  );
}

void main() {
  testWidgets('Community hides raw DB/endpoint jargon on EN and HI', (
    tester,
  ) async {
    for (final lang in [AppLanguage.en, AppLanguage.hi]) {
      for (final size in const [Size(375, 812), Size(1440, 900)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrap(
            const CommunityPlaceholderScreen(),
            prefs: OnboardingPreferences(
              hasCompletedOnboarding: true,
              language: lang,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('community_post'), findsNothing);
        expect(find.textContaining('CommunityEndpoint'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('Market renders cleanly at all 5 responsive viewports', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final size in const [
      Size(375, 812),
      Size(768, 1024),
      Size(1366, 768),
      Size(1440, 900),
      Size(1920, 1080),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(_wrap(const MarketPlaceholderScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Market'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'Profile shows honest offline journal copy, handles 375px EN/HI, and edits Farming Profile',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Mobile Hindi & English overflow check (SegmentedButton trailing)
      for (final lang in [AppLanguage.en, AppLanguage.hi]) {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        await tester.pumpWidget(
          _wrap(
            const ProfileScreen(),
            prefs: OnboardingPreferences(
              hasCompletedOnboarding: true,
              language: lang,
              selectedCropIds: ['apple'],
              farmingProfile: FarmingProfile.fieldFarming,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.textContaining('PostgreSQL'), findsNothing);
      }

      // Desktop Farming Profile edit flow
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(_wrap(const ProfileScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Farming Profile'));
      await tester.pumpAndSettle();
      expect(find.text('How do you grow?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('PlantJournalScreen empty card stays bounded on desktop', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const PlantJournalScreen()));
    await tester.pumpAndSettle();

    expect(find.text('No saved offline scans yet'), findsOneWidget);
    final box = tester.getSize(find.text('No saved offline scans yet'));
    expect(box.width, lessThan(520));
    expect(tester.takeException(), isNull);
  });

  testWidgets('SplashScreen displays updated honest tagline', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrap(const SplashScreen(splashDelay: Duration(milliseconds: 50))),
    );
    await tester.pump(const Duration(milliseconds: 20));
    expect(
      find.text('Smart crop care • Offline-first plant health'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'CropInfoSheet for Tomato (10 classes) scrolls without overflow',
    (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final tomato = CropCatalog.mlSupportedCrops.firstWhere(
        (c) => c.id == 'tomato',
      );
      for (final size in const [Size(375, 812), Size(1366, 768)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => Center(
                  child: ElevatedButton(
                    onPressed: () => showCropInfoSheet(
                      ctx,
                      crop: tomato,
                      language: AppLanguage.en,
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.text('Tomato'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
