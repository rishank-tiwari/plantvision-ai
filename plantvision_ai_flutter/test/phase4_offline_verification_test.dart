import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:plantvision_ai/core/services/camera_picker_service.dart';
import 'package:plantvision_ai/core/services/image_preprocessor.dart';
import 'package:plantvision_ai/core/services/ml_runtime.dart';
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai/core/services/plant_ml_service.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';
import 'package:plantvision_ai/features/scanner/scanner_controller.dart';
import 'package:plantvision_ai/features/scanner/scanner_repository.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

class _DiskBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      File(key).readAsString();

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

class _OfflinePicker extends CameraPickerService {
  _OfflinePicker(this.bytes);
  final Uint8List bytes;

  @override
  Future<PickedLeafImage?> pickFromGallery() async => PickedLeafImage(
    bytes: bytes,
    fileName: 'leaf.jpg',
    fileExtension: 'jpg',
    source: ImageSource.gallery,
  );
}

class _OfflineDualRuntime implements EmbeddingMlModelRuntime {
  _OfflineDualRuntime(this.probs, this.embedding);
  final List<double> probs;
  final List<double> embedding;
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
    outputCount: 2,
    probabilitiesOutputIndex: 1,
    embeddingOutputIndex: 0,
    embeddingShape: [1, 1024],
    embeddingType: 'float32',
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
  ) async => probs;

  @override
  Future<MlInferenceOutput> runFloat32WithEmbedding(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  ) async => MlInferenceOutput(probabilities: probs, embedding: embedding);

  @override
  void dispose() => _loaded = false;
}

class _UnreachableBackendRepo extends ScannerRepository {
  _UnreachableBackendRepo() : super(Client('http://127.0.0.1:0/'));

  @override
  bool get isAuthenticated => true;

  @override
  Future<ScanResultDto> uploadAndAnalyze({
    required Uint8List jpegBytes,
    required PlantMlResult mlResult,
    int? plantId,
    void Function(String stage)? onStage,
  }) async {
    throw const SocketException('Simulated Airplane Mode: no network');
  }
}

List<double> _scores(int winner, double p1) {
  final rest = (1.0 - p1) / 37.0;
  final s = List<double>.filled(38, rest);
  s[winner] = p1;
  return s;
}

Uint8List _leafJpeg() {
  final im = img.Image(width: 240, height: 240);
  for (var y = 0; y < 240; y++) {
    for (var x = 0; x < 240; x++) {
      final hi = ((x ~/ 8) + (y ~/ 8)).isEven;
      im.setPixelRgb(x, y, hi ? 45 : 70, hi ? 155 : 115, hi ? 48 : 52);
    }
  }
  return Uint8List.fromList(img.encodeJpg(im, quality: 92));
}

void main() {
  late _DiskBundle bundle;
  late List<String> labels;
  late List<List<double>> centroids;
  late OfflineDiseaseReportService reportService;

  setUp(() async {
    bundle = _DiskBundle();
    labels = PlantMLService.parseLabels(
      File('assets/ml/labels.txt').readAsStringSync(),
    );
    centroids = PlantMLService.parseClassCentroids(
      File('assets/ml/class_centroids.json').readAsStringSync(),
      labels,
    );
    reportService = OfflineDiseaseReportService(assetBundle: bundle);
    await reportService.initialize();
  });

  group('Phase 4 — Active model & KB integrity', () {
    test('v2 dual-output model is active and v1 backup remains intact', () {
      expect(
        PlantMLService.defaultModelAssetPath,
        'assets/ml/plant_classifier_v2_ood.tflite',
      );
      expect(
        PlantMLService.legacyModelAssetPath,
        'assets/ml/plant_classifier.tflite',
      );
      expect(File(PlantMLService.defaultModelAssetPath).existsSync(), isTrue);
      expect(File(PlantMLService.legacyModelAssetPath).existsSync(), isTrue);
      expect(centroids.length, 38);
    });

    test('all 38 KB entries align 1:1 with labels, have sources, and avoid dosages/placeholders', () {
      final placeholderRe = RegExp(r'\b(TODO|TBD|lorem|placeholder|FIXME)\b', caseSensitive: false);
      final dosageRe = RegExp(r'\b\d+(\.\d+)?\s*(ml/l|g/l|gm/l|kg/ha|ml/acre|oz/gal|ppm)\b', caseSensitive: false);

      expect(reportService.entries.length, 38);
      var healthy = 0;
      var diseased = 0;
      for (var i = 0; i < 38; i++) {
        final e = reportService.entryForIndex(i)!;
        expect(e.classIndex, i);
        expect(e.className, labels[i]);
        if (labels[i].endsWith('___healthy')) {
          expect(e.isHealthy, isTrue, reason: labels[i]);
          healthy++;
        } else {
          expect(e.isHealthy, isFalse, reason: labels[i]);
          diseased++;
        }
        expect(e.sourceReferences, isNotEmpty, reason: labels[i]);
        expect(e.whenToConsultExperts, isNotEmpty, reason: labels[i]);
        final joined = [
          e.overview,
          e.pathogenInformation,
          e.favorableConditions,
          e.spreadInformation,
          e.monitoringGuidance,
          e.whenToConsultExperts,
          ...e.commonSymptoms,
          ...e.commonCauses,
          ...e.immediateManagement,
          ...e.preventiveMeasures,
          ...e.longTermManagement,
        ].join(' ');
        expect(placeholderRe.hasMatch(joined), isFalse, reason: labels[i]);
        expect(dosageRe.hasMatch(joined), isFalse, reason: labels[i]);
      }
      expect(healthy, 12);
      expect(diseased, 26);
    });
  });

  group('Phase 4 — All 6 required offline report scenarios', () {
    test('1. Healthy plant -> confident healthy report', () async {
      final ml = PlantMLService.buildResultFromScores(
        rawScores: _scores(37, 0.943),
        labels: labels,
        embeddingSimilarity: 0.8916,
      );
      final rep = await reportService.generateReport(ml);
      expect(rep.reportState, OfflineReportState.confident);
      expect(rep.isHealthy, isTrue);
      expect(rep.cropName, 'Tomato');
      expect(rep.sourceReferences, isNotEmpty);
    });

    test('2. High-confidence disease -> confident diseased report with pathogen', () async {
      final ml = PlantMLService.buildResultFromScores(
        rawScores: _scores(29, 0.950),
        labels: labels,
        embeddingSimilarity: 0.9696,
      );
      final rep = await reportService.generateReport(ml);
      expect(rep.reportState, OfflineReportState.confident);
      expect(rep.isHealthy, isFalse);
      expect(rep.diseaseStatus, 'diseased');
      expect(rep.pathogenInformation, contains('Alternaria solani'));
    });

    test('3. Low-confidence (probability & Tier-2 embedding) -> lowConfidence warning', () async {
      final lowProb = PlantMLService.buildResultFromScores(
        rawScores: List<double>.filled(38, 1.0 / 38.0)..[29] = 0.30,
        labels: labels,
      );
      final rep1 = await reportService.generateReport(lowProb);
      expect(rep1.reportState, OfflineReportState.lowConfidence);
      expect(rep1.isUncertain, isTrue);

      final tier2Emb = PlantMLService.buildResultFromScores(
        rawScores: _scores(4, 0.866),
        labels: labels,
        embeddingSimilarity: 0.724,
      );
      final rep2 = await reportService.generateReport(tier2Emb);
      expect(rep2.reportState, OfflineReportState.lowConfidence);
      expect(rep2.uncertaintyNote, contains('embedding similarity 72%'));
    });

    test('4. Unsupported crop -> unsupported report, no disease guidance issued', () async {
      final ml = PlantMLService.buildResultFromScores(
        rawScores: _scores(26, 0.953), // brinjal -> Strawberry___Leaf_scorch profile
        labels: labels,
        embeddingSimilarity: 0.4861,
      );
      final rep = await reportService.generateReport(ml);
      expect(rep.reportState, OfflineReportState.unsupported);
      expect(rep.isUnsupported, isTrue);
      expect(rep.diseaseName, 'No Confirmed Diagnosis');
      expect(rep.symptoms, isEmpty);
      expect(rep.classIndex, isNull);
    });

    test('5. Non-plant image -> unsupported report', () async {
      const uiQuality = ImageQualityReport(
        width: 1080,
        height: 2400,
        meanLuminance: 215,
        laplacianVariance: 300,
        isTooDark: false,
        isOverexposed: false,
        isBlurry: false,
        whiteFlatRatio: 0.80,
        flatPixelRatio: 0.85,
        exgPositiveRatio: 0.01,
        leafHueRatio: 0.02,
        isLikelyUiOrBlank: true,
        isLowFoliage: true,
        isMinimalGreenFoliage: true,
      );
      final ml = PlantMLService.buildResultFromScores(
        rawScores: _scores(7, 0.80),
        labels: labels,
        qualityReport: uiQuality,
      );
      final rep = await reportService.generateReport(ml);
      expect(rep.reportState, OfflineReportState.unsupported);
      expect(rep.isUnsupported, isTrue);
    });

    test('6. Poor-quality (blurry/dark) image -> downgraded lowConfidence report', () async {
      const blurryQuality = ImageQualityReport(
        width: 800,
        height: 800,
        meanLuminance: 110,
        laplacianVariance: 18,
        isTooDark: false,
        isOverexposed: false,
        isBlurry: true,
      );
      final ml = PlantMLService.buildResultFromScores(
        rawScores: _scores(30, 0.92),
        labels: labels,
        qualityReport: blurryQuality,
        embeddingSimilarity: 0.90,
      );
      final rep = await reportService.generateReport(
        ml,
        qualityWarning: blurryQuality.warningMessage,
      );
      expect(rep.reportState, OfflineReportState.lowConfidence);
      expect(rep.uncertaintyNote, contains('image quality'));
    });
  });

  group('Phase 4 — Gemini/Serverpod unavailable & persistence round-trip', () {
    test('offline scan + optional failed cloud call leaves local report & restarted history intact', () async {
      final tmp = await Directory.systemTemp.createTemp('pv_phase4_');
      addTearDown(() async {
        if (tmp.existsSync()) await tmp.delete(recursive: true);
      });
      final store = FileOfflineScanHistoryStore(baseDirProvider: () async => tmp);
      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(_OfflinePicker(_leafJpeg())),
          plantMlServiceProvider.overrideWithValue(
            PlantMLService(
              runtime: _OfflineDualRuntime(_scores(29, 0.95), centroids[29]),
              assetBundle: bundle,
            ),
          ),
          offlineReportServiceProvider.overrideWithValue(reportService),
          offlineScanHistoryStoreProvider.overrideWithValue(store),
          scannerRepositoryProvider.overrideWithValue(_UnreachableBackendRepo()),
        ],
      );
      addTearDown(container.dispose);

      // 1. Offline gallery scan succeeds without calling Serverpod/Gemini
      await container.read(scannerControllerProvider.notifier).scanFromGallery();
      final localState = container.read(scannerControllerProvider);
      expect(localState.stage, ScanPipelineStage.readyLocal);
      expect(localState.offlineReport?.className, 'Tomato___Early_blight');
      expect(localState.savedRecord, isNotNull);

      // 2. Explicitly attempting optional cloud check when offline preserves report intact!
      await container.read(scannerControllerProvider.notifier).uploadAndAnalyzeCurrent();
      final afterFail = container.read(scannerControllerProvider);
      expect(afterFail.stage, ScanPipelineStage.readyLocal);
      expect(afterFail.offlineReport?.className, 'Tomato___Early_blight');
      expect(afterFail.errorMessage, contains('offline report is complete'));

      // 3. Simulated cold app restart reads saved record + image bytes cleanly
      final restarted = FileOfflineScanHistoryStore(baseDirProvider: () async => tmp);
      final loaded = await restarted.loadAll();
      expect(loaded, hasLength(1));
      expect(loaded.first.report.className, 'Tomato___Early_blight');
      expect(loaded.first.report.reportState, OfflineReportState.confident);
      expect(loaded.first.report.pathogenInformation, contains('Alternaria solani'));
      expect(await restarted.readImageBytes(loaded.first), isNotEmpty);
    });
  });
}
