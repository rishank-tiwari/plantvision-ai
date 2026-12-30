import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';
import 'package:plantvision_ai/core/theme/app_theme.dart';
import 'package:plantvision_ai/features/scanner/scan_result_screen.dart';
import 'package:plantvision_ai/features/scanner/scanner_controller.dart';
import 'package:plantvision_ai/features/scanner/scanner_screen.dart';
import 'package:plantvision_ai/shared/widgets/offline_report_view.dart';

Uint8List _makeJpeg(
  int width,
  int height, {
  int r = 68,
  int g = 138,
  int b = 72,
}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(r, g, b));
  // Draw a lighter leaf shape in the center for realistic visual contrast.
  img.fillRect(
    image,
    x1: (width * 0.25).round(),
    y1: (height * 0.2).round(),
    x2: (width * 0.75).round(),
    y2: (height * 0.8).round(),
    color: img.ColorRgb8(112, 168, 92),
  );
  return Uint8List.fromList(img.encodeJpg(image, quality: 70));
}

OfflineDiseaseReport _buildReport({
  required OfflineReportState state,
  String crop = 'Tomato',
  String disease = 'Early Blight',
  String status = 'diseased',
  double? confidence = 0.924,
  List<MlPredictionDto>? predictions,
  String? note,
}) {
  final preds =
      predictions ??
      [
        MlPredictionDto(
          label: 'Tomato___Early_blight',
          confidence: 0.924,
        ),
        MlPredictionDto(
          label: 'Tomato___Late_blight',
          confidence: 0.052,
        ),
        MlPredictionDto(
          label: 'Tomato___Leaf_Mold',
          confidence: 0.014,
        ),
      ];
  return OfflineDiseaseReport(
    reportState: state,
    classIndex:
        state == OfflineReportState.unsupported ||
            state == OfflineReportState.unavailable
        ? null
        : 29,
    className:
        state == OfflineReportState.unsupported ||
            state == OfflineReportState.unavailable
        ? null
        : 'Tomato___Early_blight',
    cropName: crop,
    diseaseName: disease,
    diseaseStatus: status,
    predictionConfidence: confidence,
    topPredictions: preds,
    diseaseOverview:
        'Fungal foliage condition causing concentric brown target-like lesions on older leaves.',
    symptoms: [
      'Dark concentric ring spots on lower leaves.',
      'Yellow halo surrounding mature lesions.',
    ],
    possibleCauses: ['Warm humid weather with prolonged leaf wetness.'],
    pathogenInformation: 'Alternaria solani (fungus)',
    favorableConditions: 'Temperatures 24–29 °C with frequent dew or rain.',
    spreadInformation: 'Airborne spores and rain splash from infected debris.',
    immediateManagement: [
      'Remove heavily spotted lower leaves promptly.',
    ],
    managementRecommendations: [
      'Remove heavily spotted lower leaves promptly.',
      'Improve airflow and avoid overhead watering.',
    ],
    prevention: ['Rotate crops away from Solanaceae for 2–3 years.'],
    longTermManagement: ['Use resistant cultivars where available.'],
    monitoringGuidance: 'Inspect lower canopy twice weekly after rainfall.',
    expertAdvice:
        'Consult a local agricultural extension specialist if spread persists.',
    sourceReferences: ['ICAR Plant Disease Guide'],
    diagnosisLimitations: [
      'Trained on 38 PlantVillage classes; verify field symptoms carefully.',
    ],
    uncertaintyNote: note,
    modelName: 'MobileNetV3-Small',
    modelVersion: 'v2-ood',
    knowledgeBaseVersion: '1.0',
    generatedAt: DateTime(2026, 12, 30, 12, 0),
  );
}

class _StaticScannerController extends ScannerController {
  _StaticScannerController(this._initial);
  final ScannerState _initial;

  @override
  ScannerState build() => _initial;
}

void main() {
  const viewports = <String, Size>{
    '375x812': Size(375, 812),
    '768x1024': Size(768, 1024),
    '1366x768': Size(1366, 768),
    '1440x900': Size(1440, 900),
    '1920x1080': Size(1920, 1080),
  };

  late Uint8List largeImageBytes;
  late Uint8List tallImageBytes;

  setUpAll(() {
    largeImageBytes = _makeJpeg(1600, 1200);
    tallImageBytes = _makeJpeg(400, 1600, r: 58, g: 122, b: 64);
  });

  for (final entry in viewports.entries) {
    testWidgets(
      'ScannerScreen renders cleanly with no overflow at ${entry.key}',
      (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              scannerControllerProvider.overrideWith(
                () => _StaticScannerController(
                  ScannerState(previewBytes: largeImageBytes),
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const ScannerScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('AI Plant Scanner'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Verify uploaded image preserves aspect ratio with BoxFit.contain.
        final previewImage = tester.widget<Image>(find.byType(Image).first);
        expect(previewImage.fit, BoxFit.contain);

        // Verify preview height stays bounded (not excessively tall).
        final imgBox = tester.getSize(find.byType(Image).first);
        expect(imgBox.height, lessThanOrEqualTo(465));

        if (entry.value.width >= 1024) {
          expect(find.text('Camera'), findsOneWidget);
          expect(find.text('View Diagnosis Report'), findsOneWidget);
        } else {
          expect(find.text('Results'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'ScanResultScreen (Diagnosis Report) renders cleanly at ${entry.key}',
      (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final diseasedReport = _buildReport(
          state: OfflineReportState.confident,
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              scannerControllerProvider.overrideWith(
                () => _StaticScannerController(
                  ScannerState(
                    stage: ScanPipelineStage.readyLocal,
                    previewBytes: largeImageBytes,
                    offlineReport: diseasedReport,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const ScanResultScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Diagnosis Report'), findsOneWidget);
        expect(find.text('Early Blight'), findsOneWidget);
        expect(find.text('Attention Needed'), findsOneWidget);
        expect(tester.takeException(), isNull);

        final imageWidget = tester.widget<Image>(find.byType(Image).first);
        expect(imageWidget.fit, BoxFit.contain);

        final imgSize = tester.getSize(find.byType(Image).first);
        final summaryTop = tester.getTopLeft(find.text('Early Blight')).dy;

        if (entry.value.width >= 1200) {
          // Desktop two-column: image height capped & summary sits beside image near top!
          expect(imgSize.height, lessThanOrEqualTo(445));
          expect(summaryTop, lessThan(320));
        } else if (entry.value.width >= 600) {
          // Tablet: controlled image height keeps summary visible near top.
          expect(imgSize.height, lessThanOrEqualTo(325));
        } else {
          // Mobile: compact stacked layout.
          expect(imgSize.height, lessThanOrEqualTo(285));
        }

        // Verify navigation footer actions are reachable.
        expect(find.text('View History'), findsOneWidget);
        expect(find.text('Scan Another'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'Very tall uploaded image stays bounded with BoxFit.contain on desktop and mobile',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final report = _buildReport(state: OfflineReportState.confident);
      for (final size in [Size(375, 812), Size(1440, 900)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: OfflineReportView(
                  report: report,
                  imageBytes: tallImageBytes,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final imgWidget = tester.widget<Image>(find.byType(Image).first);
        expect(imgWidget.fit, BoxFit.contain);

        final imgSize = tester.getSize(find.byType(Image).first);
        expect(
          imgSize.height,
          lessThanOrEqualTo(size.width >= 1200 ? 445 : 285),
        );
      }
    },
  );

  testWidgets(
    'Missing diagnosis, unsupported, healthy, and diseased states render clearly',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Missing report state
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scannerControllerProvider.overrideWith(
              () => _StaticScannerController(const ScannerState()),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ScanResultScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No Diagnosis Report Yet'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Unsupported image state
      final unsupported = _buildReport(
        state: OfflineReportState.unsupported,
        crop: 'Unsupported',
        disease: 'Unsupported or Non-Leaf Image',
        status: 'unknown',
        confidence: null,
        predictions: [],
        note: 'Image did not match supported crop leaf classes.',
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: OfflineReportView(
                report: unsupported,
                imageBytes: largeImageBytes,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Unsupported / Non-Leaf'), findsOneWidget);
      expect(
        find.text('Unsupported Image — No Diagnosis Issued'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // Healthy state
      final healthy = _buildReport(
        state: OfflineReportState.confident,
        crop: 'Apple',
        disease: 'Healthy',
        status: 'healthy',
        confidence: 0.962,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: OfflineReportView(
                report: healthy,
                imageBytes: largeImageBytes,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Healthy Leaf'), findsOneWidget);
      expect(find.text('Confidence: 96.2%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
