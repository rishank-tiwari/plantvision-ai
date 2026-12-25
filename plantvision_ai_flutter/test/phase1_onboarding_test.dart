import 'dart:io';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantvision_ai/core/services/plant_ml_service.dart';
import 'package:plantvision_ai/core/theme/app_theme.dart';
import 'package:plantvision_ai/features/onboarding/data/onboarding_storage.dart';
import 'package:plantvision_ai/features/onboarding/models/crop_info.dart';
import 'package:plantvision_ai/features/onboarding/onboarding_providers.dart';
import 'package:plantvision_ai/features/onboarding/screens/onboarding_flow_screen.dart';
import 'package:plantvision_ai/features/onboarding/screens/splash_screen.dart';
import 'package:flutter/services.dart';
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';
import 'package:plantvision_ai/features/shell/main_shell_screen.dart';

class _InMemoryOnboardingStorage implements OnboardingStorage {
  _InMemoryOnboardingStorage([this._prefs = const OnboardingPreferences()]);

  OnboardingPreferences _prefs;
  int saveCount = 0;

  @override
  Future<OnboardingPreferences> load() async => _prefs;

  @override
  Future<void> save(OnboardingPreferences preferences) async {
    _prefs = preferences;
    saveCount++;
  }

  @override
  Future<void> clear() async {
    _prefs = const OnboardingPreferences();
  }
}

class _EmptyOfflineHistoryStore implements OfflineScanHistoryStore {
  @override
  Future<void> clearAll() async {}
  @override
  Future<void> deleteById(String id) async {}
  @override
  Future<List<OfflineScanRecord>> loadAll() async => const [];
  @override
  Future<Uint8List?> readImageBytes(OfflineScanRecord record) async => null;
  @override
  Future<OfflineScanRecord> saveScan({
    required OfflineDiseaseReport report,
    Uint8List? imageBytes,
    String? qualityWarning,
  }) => throw UnimplementedError();
}

void main() {
  group('CropCatalog alignment with real 38-class model labels', () {
    test(
      'mlSupportedCrops covers every single label in assets/ml/labels.txt exactly',
      () {
        final raw = File('assets/ml/labels.txt').readAsStringSync();
        final modelLabels = PlantMLService.parseLabels(raw);
        final catalogLabels = CropCatalog.allMlModelLabels;

        expect(CropCatalog.mlSupportedCrops.length, 14);
        expect(catalogLabels.length, 38);
        expect(catalogLabels.toSet(), modelLabels.toSet());
      },
    );

    test('infoOnlyCrops never claim ML support or carry model classes', () {
      for (final crop in CropCatalog.infoOnlyCrops) {
        expect(crop.isMlSupported, isFalse);
        expect(crop.modelClasses, isEmpty);
      }
    });
  });

  group('Onboarding persistence', () {
    test('OnboardingPreferences round-trips through JSON cleanly', () {
      const original = OnboardingPreferences(
        hasCompletedOnboarding: true,
        language: AppLanguage.hi,
        notificationsEnabled: true,
        locationEnabled: false,
        selectedCropIds: ['tomato', 'potato', 'rice'],
        farmingProfile: FarmingProfile.pottedPlants,
      );

      final decoded = OnboardingPreferences.fromJson(original.toJson());
      expect(decoded.hasCompletedOnboarding, isTrue);
      expect(decoded.language, AppLanguage.hi);
      expect(decoded.notificationsEnabled, isTrue);
      expect(decoded.locationEnabled, isFalse);
      expect(decoded.selectedCropIds, ['tomato', 'potato', 'rice']);
      expect(decoded.farmingProfile, FarmingProfile.pottedPlants);
    });

    test(
      'OnboardingController persists language, crops, profile, and completion',
      () async {
        final storage = _InMemoryOnboardingStorage();
        final container = ProviderContainer(
          overrides: [
            onboardingStorageProvider.overrideWithValue(storage),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(onboardingControllerProvider.notifier);
        await notifier.load();
        await notifier.setLanguage(AppLanguage.hi);
        await notifier.toggleCrop('tomato');
        await notifier.toggleCrop('apple');
        await notifier.toggleCrop('apple'); // toggle off
        await notifier.setFarmingProfile(FarmingProfile.homeGarden);
        await notifier.completeOnboarding();

        final saved = await storage.load();
        expect(saved.hasCompletedOnboarding, isTrue);
        expect(saved.language, AppLanguage.hi);
        expect(saved.selectedCropIds, ['tomato']);
        expect(saved.farmingProfile, FarmingProfile.homeGarden);
        expect(storage.saveCount, greaterThanOrEqualTo(5));
      },
    );
  });

  group('Phase 1 UI navigation & honesty checks', () {
    testWidgets('Splash routes to Onboarding when not completed', (
      tester,
    ) async {
      final storage = _InMemoryOnboardingStorage();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
              onboardingStorageProvider.overrideWithValue(storage),
              offlineScanHistoryStoreProvider.overrideWithValue(
                _EmptyOfflineHistoryStore(),
              ),
            ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SplashScreen(splashDelay: Duration(milliseconds: 10)),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingFlowScreen), findsOneWidget);
      expect(find.text('Choose your language'), findsOneWidget);
    });

    testWidgets(
      'Complete onboarding flow lands on dashboard with selected crop',
      (tester) async {
        final storage = _InMemoryOnboardingStorage();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              onboardingStorageProvider.overrideWithValue(storage),
              offlineScanHistoryStoreProvider.overrideWithValue(
                _EmptyOfflineHistoryStore(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const OnboardingFlowScreen(),
            ),
          ),
        );

        // 1. Language -> Continue
        expect(find.text('Choose your language'), findsOneWidget);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // 2. Carousel -> Skip
        expect(find.text('AI Plant Disease Detection'), findsOneWidget);
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();

        // 3. Permissions -> Continue
        expect(find.text('Helpful permissions'), findsOneWidget);
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // 4. Crop selection -> ML-supported crops (14) -> Select Tomato -> Save
        expect(find.text('Select your crops'), findsOneWidget);
        expect(find.text('ML-supported crops (14)'), findsOneWidget);
        final tomatoCard = find.text('Tomato');
        await tester.scrollUntilVisible(
          tomatoCard,
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(tomatoCard.last);
        await tester.pumpAndSettle();
        expect(find.text('1 selected'), findsOneWidget);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        // 5. Farming Profile -> Home garden -> Go to Dashboard
        expect(find.text('How do you grow?'), findsOneWidget);
        await tester.tap(find.text('Home garden'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Go to Dashboard'));
        await tester.pumpAndSettle();

        expect(find.byType(MainShellScreen), findsOneWidget);
        expect(find.text('My Crops'), findsOneWidget);
        expect(find.text('Tomato'), findsWidgets);
        expect(find.text('Weather & Location'), findsOneWidget);
        expect(find.text('Scan a Plant'), findsOneWidget);

        final saved = await storage.load();
        expect(saved.hasCompletedOnboarding, isTrue);
        expect(saved.selectedCropIds, ['tomato']);
        expect(saved.farmingProfile, FarmingProfile.homeGarden);
      },
    );

    testWidgets(
      'Bottom navigation switches cleanly across all 4 destinations',
      (tester) async {
        final storage = _InMemoryOnboardingStorage(
          const OnboardingPreferences(
            hasCompletedOnboarding: true,
            selectedCropIds: ['tomato'],
            farmingProfile: FarmingProfile.homeGarden,
          ),
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              onboardingStorageProvider.overrideWithValue(storage),
              offlineScanHistoryStoreProvider.overrideWithValue(
                _EmptyOfflineHistoryStore(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const MainShellScreen(),
            ),
          ),
        );

        expect(find.text('My Crops'), findsOneWidget);
        expect(find.text('Scan a Plant'), findsOneWidget);

        await tester.tap(find.text('Community'));
        await tester.pumpAndSettle();
        expect(find.text('No community posts yet'), findsOneWidget);

        await tester.tap(find.text('Market'));
        await tester.pumpAndSettle();
        expect(find.text('Verified market data coming soon'), findsOneWidget);

        await tester.tap(find.text('Your Crops'));
        await tester.pumpAndSettle();
        expect(find.text('My Crops'), findsOneWidget);
      },
    );
  });
}
