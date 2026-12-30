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
import 'package:plantvision_ai/features/onboarding/screens/crop_selection_screen.dart';

class _InMemoryOnboardingStorage implements OnboardingStorage {
  OnboardingPreferences _prefs = const OnboardingPreferences();

  @override
  Future<OnboardingPreferences> load() async => _prefs;

  @override
  Future<void> save(OnboardingPreferences preferences) async {
    _prefs = preferences;
  }

  @override
  Future<void> clear() async {
    _prefs = const OnboardingPreferences();
  }
}

void main() {
  const unsupportedNames = [
    'Rice',
    'Brinjal',
    'Okra',
    'Cucumber',
    'Bitter Gourd',
    'Wheat',
    'Mango',
    'Onion',
    'Cotton',
    'Banana',
    'Citrus',
    'Sugarcane',
  ];

  group('ML-Supported Crop Selection UI & Single Source of Truth', () {
    test(
      'CropCatalog.mlSupportedCrops matches all 38 labels.txt entries with real bundled JPEGs',
      () {
        final raw = File('assets/ml/labels.txt').readAsStringSync();
        final modelLabels = PlantMLService.parseLabels(raw);
        final mlCrops = CropCatalog.mlSupportedCrops;

        expect(mlCrops.length, 14);
        expect(CropCatalog.allMlModelLabels.length, 38);
        expect(CropCatalog.allMlModelLabels.toSet(), modelLabels.toSet());

        for (final crop in mlCrops) {
          expect(crop.isMlSupported, isTrue);
          expect(
            crop.imageAsset,
            isNotNull,
            reason: '${crop.id} missing asset',
          );
          expect(crop.imageAsset!, endsWith('.jpg'));
          final file = File(crop.imageAsset!);
          expect(
            file.existsSync(),
            isTrue,
            reason: 'Missing bundled crop photo: ${crop.imageAsset}',
          );
          expect(file.lengthSync(), greaterThan(5000));
        }

        // Info-only crops remain preserved in catalog (not deleted)
        expect(CropCatalog.findById('rice'), isNotNull);
        expect(CropCatalog.findById('rice')!.isMlSupported, isFalse);
      },
    );

    testWidgets(
      'Shows ONLY the 14 ML-supported crops, excludes unsupported crops, and gates Save',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.6;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final storage = _InMemoryOnboardingStorage();
        var saved = false;
        var backed = false;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [onboardingStorageProvider.overrideWithValue(storage)],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: CropSelectionScreen(
                isStandaloneEdit: true,
                onBack: () => backed = true,
                onContinue: () => saved = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Select your crops'), findsOneWidget);
        expect(find.text('ML-supported crops (14)'), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

        // Save button disabled until at least 1 ML crop is selected
        ElevatedButton saveButton() =>
            tester.widget<ElevatedButton>(find.byType(ElevatedButton));
        expect(saveButton().onPressed, isNull);

        // All 14 ML-supported crops are present with real Image.asset photos
        final scrollable = find.byType(Scrollable).first;
        for (final crop in CropCatalog.mlSupportedCrops) {
          final target = find.text(crop.nameEn);
          await tester.scrollUntilVisible(target, 180, scrollable: scrollable);
          await tester.pumpAndSettle();
          expect(target, findsOneWidget);
        }
        expect(find.byType(Image), findsWidgets);

        // Unsupported/info-only crops must NOT appear anywhere in selection UI
        for (final name in unsupportedNames) {
          expect(find.text(name), findsNothing);
        }

        // Scroll back to top and select 3 ML-supported crops
        await tester.scrollUntilVisible(
          find.text('Apple'),
          -200,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();

        for (final name in ['Apple', 'Maize', 'Tomato']) {
          final target = find.text(name);
          await tester.scrollUntilVisible(target, 180, scrollable: scrollable);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }
        expect(find.text('3 selected'), findsOneWidget);
        expect(saveButton().onPressed, isNotNull);

        // Save persists selection
        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();
        expect(saved, isTrue);
        final persisted = await storage.load();
        expect(persisted.selectedCropIds, ['apple', 'corn', 'tomato']);

        // Deselecting all disables Save again
        for (final name in ['Apple', 'Maize', 'Tomato']) {
          final target = find.text(name);
          await tester.scrollUntilVisible(
            target,
            name == 'Tomato' ? 180 : -180,
            scrollable: scrollable,
          );
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }
        expect(saveButton().onPressed, isNull);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pump();
        expect(backed, isTrue);
      },
    );

    testWidgets(
      'CropPhotoImage shows graceful fallback icon when asset missing',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 96,
                height: 96,
                child: CropPhotoImage(
                  imageAsset: 'assets/images/crops/does_not_exist.jpg',
                  fallbackIcon: Icons.eco_outlined,
                  fallbackTint: Colors.green,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.eco_outlined), findsOneWidget);
      },
    );
  });
}
