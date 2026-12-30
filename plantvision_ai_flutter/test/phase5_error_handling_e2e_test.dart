import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:plantvision_ai/core/services/camera_picker_service.dart';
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

class _BrokenKbBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key.contains('knowledge')) {
      throw FlutterError('Simulated missing knowledge base asset');
    }
    return File(key).readAsString();
  }

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

class _ScriptedPicker extends CameraPickerService {
  _ScriptedPicker({this.galleryResult, this.errorToThrow});
  PickedLeafImage? get cameraResult => null;
  final PickedLeafImage? galleryResult;
  final CameraPickerException? errorToThrow;

  @override
  Future<PickedLeafImage?> captureFromCamera() async {
    if (errorToThrow != null) throw errorToThrow!;
    return cameraResult;
  }

  @override
  Future<PickedLeafImage?> pickFromGallery() async {
    if (errorToThrow != null) throw errorToThrow!;
    return galleryResult;
  }
}

class _DualRuntime implements EmbeddingMlModelRuntime {
  _DualRuntime({required this.probs, required this.embedding, this.failLoad = false});
  final List<double> probs;
  final List<double> embedding;
  final bool failLoad;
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
    if (failLoad) throw StateError('Simulated TFLite model load failure');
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

class _FailingHistoryStore implements OfflineScanHistoryStore {
  @override
  Future<List<OfflineScanRecord>> loadAll() async => const [];
  @override
  Future<OfflineScanRecord> saveScan({
    required OfflineDiseaseReport report,
    Uint8List? imageBytes,
    String? qualityWarning,
  }) async => throw const FileSystemException('Simulated disk full');
  @override
  Future<void> deleteById(String id) async =>
      throw const FileSystemException('Simulated delete error');
  @override
  Future<void> clearAll() async {}
  @override
  Future<Uint8List?> readImageBytes(OfflineScanRecord record) async => null;
}

class _ToggleCloudRepo extends ScannerRepository {
  _ToggleCloudRepo() : super(Client('http://127.0.0.1:0/'));
  bool online = false;
  bool geminiAvailable = false;
  bool authed = true;
  int calls = 0;

  @override
  bool get isAuthenticated => authed;

  @override
  Future<ScanResultDto> uploadAndAnalyze({
    required Uint8List jpegBytes,
    required PlantMlResult mlResult,
    int? plantId,
    void Function(String stage)? onStage,
  }) async {
    calls++;
    if (!online) {
      throw const SocketException('Simulated offline state');
    }
    onStage?.call('uploading');
    onStage?.call('analyzingAi');
    return ScanResultDto(
      scan: PlantScan(
        id: 42,
        authUserId: UuidValue.fromString('00000000-0000-0000-0000-000000000001'),
        imagePath: 'scans/test/42.jpg',
        mlStatus: mlResult.status,
        mlModelName: mlResult.modelName,
        mlModelVersion: mlResult.modelVersion,
        mlTopLabel: mlResult.topLabel,
        mlConfidence: mlResult.topConfidence,
        aiStatus: geminiAvailable ? AiStatus.ok : AiStatus.unavailable,
        aiModelName: geminiAvailable ? 'gemini-3.8-flash' : null,
        aiSummary: geminiAvailable
            ? 'Visual inspection confirms leaf health.'
            : null,
        status: ScanStatus.completed,
      ),
      imageUrl: 'https://example.invalid/scan.jpg',
      mlPredictions: mlResult.topPredictions,
      issues: const [],
      hasMlAiConflict: false,
    );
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

  setUp(() {
    bundle = _DiskBundle();
    labels = PlantMLService.parseLabels(
      File('assets/ml/labels.txt').readAsStringSync(),
    );
    centroids = PlantMLService.parseClassCentroids(
      File('assets/ml/class_centroids.json').readAsStringSync(),
      labels,
    );
  });

  group('Phase 5 — Error handling safety matrix', () {
    test('camera permission denied surfaces actionable message without diagnosis', () async {
      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(
            _ScriptedPicker(
              errorToThrow: const CameraPickerException(
                'Camera permission was denied. Enable Camera access in Android Settings to scan live leaves.',
                isPermissionDenied: true,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(scannerControllerProvider.notifier).scanFromCamera();
      final s = container.read(scannerControllerProvider);
      expect(s.stage, ScanPipelineStage.error);
      expect(s.errorMessage, contains('Camera permission'));
      expect(s.mlResult, isNull);
      expect(s.offlineReport, isNull);
    });

    test('empty/cancelled picker returns cleanly to idle', () async {
      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(
            _ScriptedPicker(galleryResult: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(scannerControllerProvider.notifier).scanFromGallery();
      final s = container.read(scannerControllerProvider);
      expect(s.stage, ScanPipelineStage.idle);
      expect(s.errorMessage, isNull);
      expect(s.offlineReport, isNull);
    });

    test('invalid or corrupted image bytes fail gracefully without diagnosis', () async {
      final badBytes = Uint8List.fromList(List<int>.generate(64, (i) => (i * 13) % 256));
      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(
            _ScriptedPicker(
              galleryResult: PickedLeafImage(
                bytes: badBytes,
                fileName: 'corrupt.jpg',
                fileExtension: 'jpg',
                source: ImageSource.gallery,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(scannerControllerProvider.notifier).scanFromGallery();
      final s = container.read(scannerControllerProvider);
      expect(s.stage, ScanPipelineStage.error);
      expect(s.errorMessage, isNotEmpty);
      expect(s.offlineReport, isNull);
    });

    test('model loading failure yields unavailable report and never fabricates diagnosis', () async {
      final tmp = await Directory.systemTemp.createTemp('pv_p5_modelfail_');
      addTearDown(() async => tmp.existsSync() ? tmp.delete(recursive: true) : null);

      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(
            _ScriptedPicker(
              galleryResult: PickedLeafImage(
                bytes: _leafJpeg(),
                fileName: 'leaf.jpg',
                fileExtension: 'jpg',
                source: ImageSource.gallery,
              ),
            ),
          ),
          plantMlServiceProvider.overrideWithValue(
            PlantMLService(
              runtime: _DualRuntime(
                probs: _scores(37, 0.9),
                embedding: centroids[37],
                failLoad: true,
              ),
              assetBundle: bundle,
            ),
          ),
          offlineReportServiceProvider.overrideWithValue(
            OfflineDiseaseReportService(assetBundle: bundle),
          ),
          offlineScanHistoryStoreProvider.overrideWithValue(
            FileOfflineScanHistoryStore(baseDirProvider: () async => tmp),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(scannerControllerProvider.notifier).scanFromGallery();
      final s = container.read(scannerControllerProvider);
      expect(s.stage, ScanPipelineStage.readyLocal);
      expect(s.mlResult?.status, MlStatus.unavailable);
      expect(s.offlineReport?.reportState, OfflineReportState.unavailable);
      expect(s.offlineReport?.className, isNull);
      // Unavailable ML scans must NOT pollute persistent scan history.
      expect(s.savedRecord, isNull);
    });

    test('knowledge-base loading failure surfaces clear error without crash', () async {
      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(
            _ScriptedPicker(
              galleryResult: PickedLeafImage(
                bytes: _leafJpeg(),
                fileName: 'leaf.jpg',
                fileExtension: 'jpg',
                source: ImageSource.gallery,
              ),
            ),
          ),
          plantMlServiceProvider.overrideWithValue(
            PlantMLService(
              runtime: _DualRuntime(probs: _scores(37, 0.9), embedding: centroids[37]),
              assetBundle: bundle,
            ),
          ),
          offlineReportServiceProvider.overrideWithValue(
            OfflineDiseaseReportService(assetBundle: _BrokenKbBundle()),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(scannerControllerProvider.notifier).scanFromGallery();
      final s = container.read(scannerControllerProvider);
      expect(s.stage, ScanPipelineStage.readyLocal);
      expect(s.offlineReport, isNull);
      expect(s.errorMessage, contains('knowledge base'));
    });

    test('history persistence failure does not crash or discard offline report', () async {
      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(
            _ScriptedPicker(
              galleryResult: PickedLeafImage(
                bytes: _leafJpeg(),
                fileName: 'leaf.jpg',
                fileExtension: 'jpg',
                source: ImageSource.gallery,
              ),
            ),
          ),
          plantMlServiceProvider.overrideWithValue(
            PlantMLService(
              runtime: _DualRuntime(probs: _scores(29, 0.94), embedding: centroids[29]),
              assetBundle: bundle,
            ),
          ),
          offlineReportServiceProvider.overrideWithValue(
            OfflineDiseaseReportService(assetBundle: bundle),
          ),
          offlineScanHistoryStoreProvider.overrideWithValue(_FailingHistoryStore()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(scannerControllerProvider.notifier).scanFromGallery();
      final s = container.read(scannerControllerProvider);
      expect(s.stage, ScanPipelineStage.readyLocal);
      expect(s.offlineReport?.className, 'Tomato___Early_blight');
      expect(s.savedRecord, isNull);
    });
  });

  group('Phase 5 — Offline <-> Online transition safety', () {
    test('offline -> Serverpod fail -> online Gemini unavailable -> online Gemini ok', () async {
      final tmp = await Directory.systemTemp.createTemp('pv_p5_trans_');
      addTearDown(() async => tmp.existsSync() ? tmp.delete(recursive: true) : null);
      final repo = _ToggleCloudRepo();

      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(
            _ScriptedPicker(
              galleryResult: PickedLeafImage(
                bytes: _leafJpeg(),
                fileName: 'leaf.jpg',
                fileExtension: 'jpg',
                source: ImageSource.gallery,
              ),
            ),
          ),
          plantMlServiceProvider.overrideWithValue(
            PlantMLService(
              runtime: _DualRuntime(probs: _scores(37, 0.94), embedding: centroids[37]),
              assetBundle: bundle,
            ),
          ),
          offlineReportServiceProvider.overrideWithValue(
            OfflineDiseaseReportService(assetBundle: bundle),
          ),
          offlineScanHistoryStoreProvider.overrideWithValue(
            FileOfflineScanHistoryStore(baseDirProvider: () async => tmp),
          ),
          scannerRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      // Step 1: Completely offline scan succeeds with zero cloud calls.
      await container.read(scannerControllerProvider.notifier).scanFromGallery();
      expect(repo.calls, 0);
      expect(container.read(scannerControllerProvider).offlineReport?.isHealthy, isTrue);

      // Step 2: Optional cloud call while offline -> graceful fallback, report intact.
      await container.read(scannerControllerProvider.notifier).uploadAndAnalyzeCurrent();
      var s = container.read(scannerControllerProvider);
      expect(s.stage, ScanPipelineStage.readyLocal);
      expect(s.offlineReport?.isHealthy, isTrue);
      expect(s.errorMessage, contains('offline report is complete'));

      // Step 3: Serverpod reachable, Gemini unavailable -> honest aiStatus.unavailable.
      repo.online = true;
      repo.geminiAvailable = false;
      await container.read(scannerControllerProvider.notifier).uploadAndAnalyzeCurrent();
      s = container.read(scannerControllerProvider);
      expect(s.stage, ScanPipelineStage.completed);
      expect(s.serverResult?.scan.aiStatus, AiStatus.unavailable);
      expect(s.offlineReport?.isHealthy, isTrue);

      // Step 4: Both Serverpod and Gemini available -> completed cleanly.
      repo.geminiAvailable = true;
      await container.read(scannerControllerProvider.notifier).uploadAndAnalyzeCurrent();
      s = container.read(scannerControllerProvider);
      expect(s.stage, ScanPipelineStage.completed);
      expect(s.serverResult?.scan.aiStatus, AiStatus.ok);
      expect(s.serverResult?.scan.aiModelName, 'gemini-3.8-flash');
      expect(s.offlineReport?.isHealthy, isTrue);

      // Step 5: Unauthenticated cloud attempt sets requiresSignIn without losing report.
      repo.authed = false;
      await container.read(scannerControllerProvider.notifier).uploadAndAnalyzeCurrent();
      s = container.read(scannerControllerProvider);
      expect(s.requiresSignIn, isTrue);
      expect(s.offlineReport?.isHealthy, isTrue);
    });
  });
}
