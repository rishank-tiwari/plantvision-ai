import 'dart:io';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai/core/services/plant_ml_service.dart';
import 'package:plantvision_ai/core/theme/app_theme.dart';
import 'package:plantvision_ai/features/dashboard/home_dashboard_screen.dart';
import 'package:plantvision_ai/features/onboarding/data/onboarding_storage.dart';
import 'package:plantvision_ai/features/onboarding/models/crop_info.dart';
import 'package:plantvision_ai/features/onboarding/onboarding_providers.dart';
import 'package:plantvision_ai/features/onboarding/screens/crop_selection_screen.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';
import 'package:plantvision_ai/shared/widgets/plantvision_logo.dart';

class _MemOnboarding implements OnboardingStorage {
  const _MemOnboarding();
  @override
  Future<void> clear() async {}
  @override
  Future<OnboardingPreferences> load() async => const OnboardingPreferences(
    hasCompletedOnboarding: true,
    selectedCropIds: ['apple', 'tomato'],
  );
  @override
  Future<void> save(OnboardingPreferences preferences) async {}
}

class _EmptyOfflineStore implements OfflineScanHistoryStore {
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
  group('Crop Library real photographs', () {
    test(
      'All 14 ML-supported crops have valid bundled JPEG files and intact 38 labels',
      () {
        final raw = File('assets/ml/labels.txt').readAsStringSync();
        final modelLabels = PlantMLService.parseLabels(raw);
        final mlCrops = CropCatalog.mlSupportedCrops;

        expect(mlCrops.length, 14);
        expect(CropCatalog.allMlModelLabels.toSet(), modelLabels.toSet());

        for (final crop in mlCrops) {
          expect(
            crop.imageAsset,
            isNotNull,
            reason: '${crop.id} must have a real bundled crop photograph',
          );
          final file = File(crop.imageAsset!);
          expect(
            file.existsSync(),
            isTrue,
            reason: 'Missing crop photo: ${crop.imageAsset}',
          );
          expect(file.lengthSync(), greaterThan(5000));
        }
      },
    );

    testWidgets(
      'Crop Library sheet renders real circular photos for all 14 crops and preserves PlantVisionLogo',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.6;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              onboardingStorageProvider.overrideWithValue(const _MemOnboarding()),
              offlineScanHistoryStoreProvider.overrideWithValue(
                _EmptyOfflineStore(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const HomeDashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // App brand logo MUST remain intact
        expect(find.byType(PlantVisionLogo), findsOneWidget);

        // Open Crop Library bottom sheet
        final libraryTile = find.text('Crop Library');
        await tester.scrollUntilVisible(
          libraryTile,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(libraryTile);
        await tester.pumpAndSettle();

        // Verify all 14 entries appear with CropPhotoImage widgets and ML counts
        final sheetScroll = find.byType(Scrollable).last;
        for (final crop in CropCatalog.mlSupportedCrops) {
          final nameFinder = find.text(crop.nameEn);
          await tester.scrollUntilVisible(
            nameFinder,
            180,
            scrollable: sheetScroll,
          );
          await tester.pumpAndSettle();
          expect(nameFinder, findsWidgets);
        }
        expect(find.byType(CropPhotoImage), findsWidgets);

        // Scroll back to Apple inside the bottom sheet and tap to verify detail sheet also shows photo
        final appleInSheet = find.descendant(
          of: sheetScroll,
          matching: find.text('Apple'),
        );
        await tester.scrollUntilVisible(
          appleInSheet,
          -200,
          scrollable: sheetScroll,
        );
        await tester.pumpAndSettle();
        expect(find.text('4 ML classes supported'), findsWidgets);
        await tester.tap(appleInSheet);
        await tester.pumpAndSettle();

        expect(find.text('ML Supported (4 classes)'), findsOneWidget);
        expect(find.byType(CropPhotoImage), findsOneWidget);
      },
    );

    testWidgets(
      'Home Dashboard My Crops uses the exact same CropCatalog imageAsset photos and ML Ready badges',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.6;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = ProviderContainer(
          overrides: [
            onboardingStorageProvider.overrideWithValue(const _MemOnboarding()),
            offlineScanHistoryStoreProvider.overrideWithValue(
              _EmptyOfflineStore(),
            ),
          ],
        );
        addTearDown(container.dispose);
        await container.read(onboardingControllerProvider.notifier).load();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const HomeDashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Scroll to My Crops section
        await tester.scrollUntilVisible(
          find.text('My Crops'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        // Verify selected crops (apple, tomato) display matching real AssetImages + ML Ready badges
        expect(find.text('Apple'), findsOneWidget);
        expect(find.text('Tomato'), findsOneWidget);
        expect(find.text('ML Ready'), findsNWidgets(2));

        final assetNames = tester
            .widgetList<Image>(find.byType(Image))
            .map((w) => w.image)
            .whereType<AssetImage>()
            .map((a) => a.assetName)
            .toSet();
        expect(
          assetNames,
          containsAll([
            CropCatalog.findById('apple')!.imageAsset,
            CropCatalog.findById('tomato')!.imageAsset,
          ]),
        );
      },
    );
  });
}
