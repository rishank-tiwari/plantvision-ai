import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:plantvision_ai/core/services/camera_picker_service.dart';
import 'package:plantvision_ai/core/services/ml_runtime.dart';
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai/core/services/plant_ml_service.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';
import 'package:plantvision_ai/features/scanner/scanner_controller.dart';
import 'package:plantvision_ai/features/scanner/scanner_repository.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

class _FakePicker extends CameraPickerService {
  _FakePicker(this.bytes);
  final Uint8List bytes;
  @override
  Future<PickedLeafImage?> captureFromCamera() async =>
      PickedLeafImage(bytes: bytes, fileName: 'leaf.jpg', fileExtension: 'jpg', source: ImageSource.camera);
  @override
  Future<PickedLeafImage?> pickFromGallery() async =>
      PickedLeafImage(bytes: bytes, fileName: 'leaf.jpg', fileExtension: 'jpg', source: ImageSource.gallery);
}

class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsString();
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

class _FakeRuntime implements MlModelRuntime {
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
  ) async {
    final scores = List<double>.filled(outputClassCount, 0.002);
    scores[37] = 0.85;
    scores[36] = 0.05;
    scores[35] = 0.026;
    return scores;
  }
  @override
  void dispose() => _loaded = false;
}

class _MemHistoryStore implements OfflineScanHistoryStore {
  final List<OfflineScanRecord> _items = [];
  @override
  Future<List<OfflineScanRecord>> loadAll() async => List.of(_items);
  @override
  Future<OfflineScanRecord> saveScan({
    required OfflineDiseaseReport report,
    Uint8List? imageBytes,
    String? qualityWarning,
  }) async {
    final rec = OfflineScanRecord(
      id: 'mem_${_items.length}',
      createdAt: DateTime.now().toUtc(),
      report: report,
      qualityWarning: qualityWarning,
    );
    _items.insert(0, rec);
    return rec;
  }
  @override
  Future<void> deleteById(String id) async =>
      _items.removeWhere((e) => e.id == id);
  @override
  Future<void> clearAll() async => _items.clear();
  @override
  Future<Uint8List?> readImageBytes(OfflineScanRecord record) async => null;
}

class _OfflineRepo extends ScannerRepository {
  _OfflineRepo({required this.authed, this.throwNetworkError = false})
    : super(Client('http://localhost:8080/'));
  final bool authed;
  final bool throwNetworkError;
  @override
  bool get isAuthenticated => authed;
  @override
  Future<ScanResultDto> uploadAndAnalyze({
    required Uint8List jpegBytes,
    required PlantMlResult mlResult,
    int? plantId,
    void Function(String stage)? onStage,
  }) async {
    if (throwNetworkError) {
      throw ServerpodClientNetworkException('Offline test');
    }
    throw UnimplementedError();
  }
}

Uint8List _validLeafJpeg() {
  final image = img.Image(width: 240, height: 240);
  for (var y = 0; y < 240; y++) {
    for (var x = 0; x < 240; x++) {
      final edge = ((x ~/ 16 + y ~/ 16) % 2 == 0) ? 140 : 85;
      image.setPixelRgb(x, y, 40, edge, 50);
    }
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: 90));
}

void main() {
  test('Bundled MobileNetV3Small FP16 model and 38 labels exist intact', () {
    final modelFile = File('assets/ml/plant_classifier.tflite');
    final labelsFile = File('assets/ml/labels.txt');
    expect(modelFile.existsSync(), isTrue);
    expect(modelFile.lengthSync(), 3148772);
    final labels = PlantMLService.parseLabels(labelsFile.readAsStringSync());
    expect(labels.length, 38);
  });

  test(
    'Offline/guest scan completes locally with full report and no errorMessage',
    () async {
      final bundle = _DiskAssetBundle();
      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(
            _FakePicker(_validLeafJpeg()),
          ),
          plantMlServiceProvider.overrideWithValue(
            PlantMLService(runtime: _FakeRuntime(), assetBundle: bundle),
          ),
          offlineReportServiceProvider.overrideWithValue(
            OfflineDiseaseReportService(assetBundle: bundle),
          ),
          offlineScanHistoryStoreProvider.overrideWithValue(_MemHistoryStore()),
          scannerRepositoryProvider.overrideWithValue(
            _OfflineRepo(authed: false),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(scannerControllerProvider.notifier).scanFromCamera();
      final state = container.read(scannerControllerProvider);

      expect(state.stage, ScanPipelineStage.readyLocal);
      expect(state.requiresSignIn, isFalse);
      expect(state.errorMessage, isNull);
      expect(state.mlResult, isNotNull);
      expect(state.mlResult!.status, MlStatus.ok);
      expect(state.mlResult!.topPredictions.length, 3);
      expect(state.mlResult!.topLabel, 'Tomato___healthy');
      expect(state.offlineReport, isNotNull);
      expect(state.offlineReport!.isHealthy, isTrue);
    },
  );

  test(
    'Optional cloud network failure never clears or corrupts local report',
    () async {
      final bundle = _DiskAssetBundle();
      final container = ProviderContainer(
        overrides: [
          cameraPickerServiceProvider.overrideWithValue(
            _FakePicker(_validLeafJpeg()),
          ),
          plantMlServiceProvider.overrideWithValue(
            PlantMLService(runtime: _FakeRuntime(), assetBundle: bundle),
          ),
          offlineReportServiceProvider.overrideWithValue(
            OfflineDiseaseReportService(assetBundle: bundle),
          ),
          offlineScanHistoryStoreProvider.overrideWithValue(_MemHistoryStore()),
          scannerRepositoryProvider.overrideWithValue(
            _OfflineRepo(authed: true, throwNetworkError: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(scannerControllerProvider.notifier)
          .scanFromGallery();
      // Explicitly trigger OPTIONAL cloud check to confirm offline report survives failure
      await container
          .read(scannerControllerProvider.notifier)
          .uploadAndAnalyzeCurrent();
      final state = container.read(scannerControllerProvider);

      expect(state.stage, ScanPipelineStage.readyLocal);
      expect(state.mlResult, isNotNull);
      expect(state.mlResult!.status, MlStatus.ok);
      expect(state.mlResult!.topPredictions.length, 3);
      expect(state.mlResult!.topLabel, 'Tomato___healthy');
      expect(state.offlineReport, isNotNull);
      expect(state.errorMessage, contains('offline report is complete'));
    },
  );
}
