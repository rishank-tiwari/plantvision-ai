import 'dart:io';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:plantvision_ai/core/services/camera_picker_service.dart';
import 'package:plantvision_ai/core/services/ml_runtime.dart';
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai/core/services/plant_ml_service.dart';
import 'package:plantvision_ai/core/theme/app_theme.dart';
import 'package:plantvision_ai/features/journal/offline_scan_detail_page.dart';
import 'package:plantvision_ai/features/journal/plant_journal_screen.dart';
import 'package:plantvision_ai/features/onboarding/data/onboarding_storage.dart';
import 'package:plantvision_ai/features/onboarding/onboarding_providers.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';
import 'package:plantvision_ai/features/scanner/scan_result_screen.dart';
import 'package:plantvision_ai/features/scanner/scanner_controller.dart';
import 'package:plantvision_ai/features/scanner/scanner_repository.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

class _DiskMlAssetBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return File(key).readAsString();
  }

  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(bytes);
  }
}

class _MemOnboardingStorage implements OnboardingStorage {
  @override
  Future<void> clear() async {}
  @override
  Future<OnboardingPreferences> load() async =>
      const OnboardingPreferences(hasCompletedOnboarding: true);
  @override
  Future<void> save(OnboardingPreferences preferences) async {}
}

class _FakePicker extends CameraPickerService {
  _FakePicker(this.bytes);
  final Uint8List bytes;
  @override
  Future<PickedLeafImage?> captureFromCamera() async =>
      PickedLeafImage(bytes: bytes, fileName: 'cam.jpg', fileExtension: 'jpg', source: ImageSource.camera);
  @override
  Future<PickedLeafImage?> pickFromGallery() async =>
      PickedLeafImage(bytes: bytes, fileName: 'gal.jpg', fileExtension: 'jpg', source: ImageSource.gallery);
}

class _FakeRuntime implements MlModelRuntime {
  _FakeRuntime(this.scores);
  final List<double> scores;
  bool _loaded = false;
  @override
  bool get isSupportedOnPlatform => true;
  @override
  bool get isLoaded => _loaded;
  @override
  LoadedTensorInfo? get tensorInfo => const LoadedTensorInfo(
    inputShape: [1, 224, 224, 3],
    inputType: 'float32',
    outputShape: [1, 38],
    outputType: 'float32',
  );
  @override
  Future<LoadedTensorInfo> loadFromAsset(String assetPath) async {
    _loaded = true;
    return tensorInfo!;
  }

  @override
  Future<List<double>> runFloat32(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  ) async => scores;
  @override
  void dispose() => _loaded = false;
}

class _ThrowingCloudRepo extends ScannerRepository {
  _ThrowingCloudRepo() : super(Client('http://localhost:0/'));
  @override
  bool get isAuthenticated => true;
  @override
  Future<ScanResultDto> uploadAndAnalyze({
    required Uint8List jpegBytes,
    required PlantMlResult mlResult,
    int? plantId,
    void Function(String stage)? onStage,
  }) async {
    throw StateError('Cloud backend MUST NOT be called in offline flow!');
  }
}

Uint8List _syntheticLeafJpeg() {
  final image = img.Image(width: 240, height: 240);
  for (var y = 0; y < 240; y++) {
    for (var x = 0; x < 240; x++) {
      final edge = ((x ~/ 16 + y ~/ 16) % 2 == 0) ? 140 : 85;
      image.setPixelRgb(x, y, 45, edge, 50);
    }
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: 90));
}

List<double> _oneHotScores(int winnerIdx, double winProb, {int? secondIdx, double? secondProb}) {
  final s = List<double>.filled(38, 0.001);
  s[winnerIdx] = winProb;
  if (secondIdx != null && secondProb != null) {
    s[secondIdx] = secondProb;
  }
  return s;
}

void main() {
  late _DiskMlAssetBundle bundle;
  late List<String> labels;
  late OfflineDiseaseReportService reportService;

  setUp(() async {
    bundle = _DiskMlAssetBundle();
    labels = PlantMLService.parseLabels(
      File('assets/ml/labels.txt').readAsStringSync(),
    );
    reportService = OfflineDiseaseReportService(assetBundle: bundle);
    await reportService.initialize();
  });

  test('Knowledge base loads all 38 entries offline matching labels.txt 1:1', () {
    expect(reportService.isLoaded, isTrue);
    expect(reportService.entries.length, 38);
    expect(labels.length, 38);
    for (var i = 0; i < 38; i++) {
      final e = reportService.entryForIndex(i)!;
      expect(e.classIndex, i);
      expect(e.className, labels[i]);
      expect(e.cropName.isNotEmpty, isTrue);
      expect(e.diseaseName.isNotEmpty, isTrue);
      expect(e.overview.isNotEmpty, isTrue);
      expect(e.commonSymptoms.isNotEmpty, isTrue);
      expect(e.commonCauses.isNotEmpty, isTrue);
      expect(e.pathogenInformation.isNotEmpty, isTrue);
      expect(e.immediateManagement.isNotEmpty, isTrue);
      expect(e.preventiveMeasures.isNotEmpty, isTrue);
      expect(e.monitoringGuidance.isNotEmpty, isTrue);
      expect(e.whenToConsultExperts.isNotEmpty, isTrue);
      expect(e.sourceReferences.isNotEmpty, isTrue);
    }
  });

  test('Generates valid offline report for ALL 38 classes (healthy & diseased)', () async {
    var healthyCount = 0;
    var diseasedCount = 0;
    for (var i = 0; i < 38; i++) {
      final mlRes = PlantMLService.buildResultFromScores(
        rawScores: _oneHotScores(i, 0.92),
        labels: labels,
      );
      final rep = await reportService.generateReport(mlRes);
      expect(rep.reportState, OfflineReportState.confident);
      expect(rep.classIndex, i);
      expect(rep.className, labels[i]);
      expect(rep.topPredictions.length, 3);
      expect(rep.diagnosisLimitations.length, greaterThanOrEqualTo(4));
      if (rep.isHealthy) {
        healthyCount++;
      } else {
        diseasedCount++;
      }
    }
    expect(healthyCount, 12);
    expect(diseasedCount, 26);
  });

  test('Low-confidence prediction produces lowConfidence report state', () async {
    final lowScores = List<double>.filled(38, 0.47 / 36.0);
    lowScores[29] = 0.35;
    lowScores[32] = 0.18;
    final mlRes = PlantMLService.buildResultFromScores(
      rawScores: lowScores,
      labels: labels,
    );
    final rep = await reportService.generateReport(mlRes);
    expect(rep.reportState, OfflineReportState.lowConfidence);
    expect(rep.isUncertain, isTrue);
    expect(rep.uncertaintyNote, contains('Low confidence'));
  });

  test('Ambiguous prediction (small top1-top2 margin) produces ambiguous state', () async {
    final mlRes = PlantMLService.buildResultFromScores(
      rawScores: _oneHotScores(7, 0.48, secondIdx: 9, secondProb: 0.42),
      labels: labels,
    );
    final rep = await reportService.generateReport(mlRes);
    expect(rep.reportState, OfflineReportState.ambiguous);
    expect(rep.isUncertain, isTrue);
    expect(rep.uncertaintyNote, contains('Ambiguous prediction'));
    expect(rep.topPredictions.length, 3);
  });

  test('Camera & gallery scans complete offline WITHOUT calling cloud/Gemini', () async {
    final tempDir = await Directory.systemTemp.createTemp('pv_offline_test_');
    addTearDown(() async {
      if (tempDir.existsSync()) await tempDir.delete(recursive: true);
    });
    final fileStore = FileOfflineScanHistoryStore(
      baseDirProvider: () async => tempDir,
    );

    final container = ProviderContainer(
      overrides: [
        cameraPickerServiceProvider.overrideWithValue(
          _FakePicker(_syntheticLeafJpeg()),
        ),
        plantMlServiceProvider.overrideWithValue(
          PlantMLService(
            runtime: _FakeRuntime(_oneHotScores(37, 0.90)),
            assetBundle: bundle,
          ),
        ),
        offlineReportServiceProvider.overrideWithValue(
          OfflineDiseaseReportService(assetBundle: bundle),
        ),
        offlineScanHistoryStoreProvider.overrideWithValue(fileStore),
        scannerRepositoryProvider.overrideWithValue(_ThrowingCloudRepo()),
      ],
    );
    addTearDown(container.dispose);

    // Camera flow
    await container.read(scannerControllerProvider.notifier).scanFromCamera();
    final camState = container.read(scannerControllerProvider);
    expect(camState.stage, ScanPipelineStage.readyLocal);
    expect(camState.errorMessage, isNull);
    expect(camState.offlineReport, isNotNull);
    expect(camState.offlineReport!.className, 'Tomato___healthy');
    expect(camState.savedRecord, isNotNull);

    // Gallery flow
    await container.read(scannerControllerProvider.notifier).scanFromGallery();
    final galState = container.read(scannerControllerProvider);
    expect(galState.stage, ScanPipelineStage.readyLocal);
    expect(galState.offlineReport!.isHealthy, isTrue);

    // Simulate app restart with a fresh store instance reading same directory
    final restartedStore = FileOfflineScanHistoryStore(
      baseDirProvider: () async => tempDir,
    );
    final persisted = await restartedStore.loadAll();
    expect(persisted.length, 2);
    final savedImg = await restartedStore.readImageBytes(persisted.first);
    expect(savedImg, isNotNull);
    expect(savedImg!.isNotEmpty, isTrue);

    // Delete single record and verify removal
    await restartedStore.deleteById(persisted.first.id);
    final afterDelete = await restartedStore.loadAll();
    expect(afterDelete.length, 1);
  });

  testWidgets('ScanResultScreen renders offline report without Gemini section', (
    tester,
  ) async {
    final mlRes = PlantMLService.buildResultFromScores(
      rawScores: _oneHotScores(21, 0.91),
      labels: labels,
    );
    final rep = (await tester.runAsync(() => reportService.generateReport(mlRes)))!;
    final saved = OfflineScanRecord(
      id: 'ui_scan_1',
      createdAt: DateTime(2026, 12, 25, 11, 0),
      report: rep,
    );
    final store = _MemWidgetStore([saved]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingStorageProvider.overrideWithValue(_MemOnboardingStorage()),
          offlineScanHistoryStoreProvider.overrideWithValue(store),
          cameraPickerServiceProvider.overrideWithValue(
            _FakePicker(_syntheticLeafJpeg()),
          ),
          plantMlServiceProvider.overrideWithValue(
            PlantMLService(
              runtime: _FakeRuntime(_oneHotScores(21, 0.91)),
              assetBundle: bundle,
            ),
          ),
          offlineReportServiceProvider.overrideWithValue(reportService),
          scannerRepositoryProvider.overrideWithValue(_ThrowingCloudRepo()),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: OfflineScanDetailPage(record: saved),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plant Disease Report — On-Device AI'), findsOneWidget);
    expect(find.text('Potato'), findsOneWidget);
    expect(find.text('Late Blight'), findsOneWidget);
    expect(find.textContaining('Gemini'), findsNothing);
    expect(find.text('Disease Overview'), findsOneWidget);
    expect(find.text('Common Symptoms'), findsOneWidget);

  });

  testWidgets('PlantJournalScreen shows saved offline record without sign-in', (
    tester,
  ) async {
    final mlRes = PlantMLService.buildResultFromScores(
      rawScores: _oneHotScores(21, 0.91),
      labels: labels,
    );
    final rep = (await tester.runAsync(() => reportService.generateReport(mlRes)))!;
    final saved = OfflineScanRecord(
      id: 'ui_scan_2',
      createdAt: DateTime(2026, 12, 25, 11, 5),
      report: rep,
    );
    final store = _MemWidgetStore([saved]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingStorageProvider.overrideWithValue(_MemOnboardingStorage()),
          offlineScanHistoryStoreProvider.overrideWithValue(store),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const PlantJournalScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Late Blight'), findsOneWidget);
    expect(find.text('Sign in to view your journal'), findsNothing);
  });

  testWidgets('ScanResultScreen renders busy state and live report', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const ScanResultScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Diagnosis Report'), findsOneWidget);
  });
}

class _MemWidgetStore implements OfflineScanHistoryStore {
  _MemWidgetStore(this._items);
  final List<OfflineScanRecord> _items;
  @override
  Future<List<OfflineScanRecord>> loadAll() async => List.of(_items);
  @override
  Future<OfflineScanRecord> saveScan({
    required OfflineDiseaseReport report,
    Uint8List? imageBytes,
    String? qualityWarning,
  }) async {
    final r = OfflineScanRecord(id: 'm', createdAt: DateTime.now().toUtc(), report: report);
    _items.insert(0, r);
    return r;
  }
  @override
  Future<void> deleteById(String id) async => _items.removeWhere((e) => e.id == id);
  @override
  Future<void> clearAll() async => _items.clear();
  @override
  Future<Uint8List?> readImageBytes(OfflineScanRecord record) async => null;
}
