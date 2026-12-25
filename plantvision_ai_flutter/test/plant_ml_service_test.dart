import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantvision_ai/core/services/image_preprocessor.dart';
import 'package:plantvision_ai/core/services/ml_runtime.dart';
import 'package:plantvision_ai/core/services/plant_ml_service.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

class _FakeMlRuntime implements MlModelRuntime {
  _FakeMlRuntime({
    required this.supported,
    required this.scores,
    this.info,
  });

  final bool supported;
  final List<double> scores;
  final LoadedTensorInfo? info;

  bool _loaded = false;

  @override
  bool get isSupportedOnPlatform => supported;

  @override
  bool get isLoaded => _loaded;

  @override
  LoadedTensorInfo? get tensorInfo => _loaded ? info : null;

  @override
  Future<LoadedTensorInfo> loadFromAsset(String assetPath) async {
    _loaded = true;
    return info ??
        const LoadedTensorInfo(
          inputShape: [1, 224, 224, 3],
          inputType: 'float32',
          outputShape: [1, 38],
          outputType: 'float32',
        );
  }

  @override
  Future<List<double>> runFloat32(
    List<List<List<List<double>>>> input4D,
    int outputClassCount,
  ) async {
    return scores;
  }

  @override
  void dispose() {
    _loaded = false;
  }
}

class _MemoryAssetBundle extends CachingAssetBundle {
  _MemoryAssetBundle(this.strings);
  final Map<String, String> strings;

  @override
  Future<ByteData> load(String key) async => ByteData(0);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final val = strings[key];
    if (val == null) throw FlutterError('Missing asset: $key');
    return val;
  }
}

PreprocessedPlantImage _dummyPreprocessed({String? warning}) {
  return PreprocessedPlantImage(
    modelInput: Float32List(224 * 224 * 3),
    uploadJpegBytes: Uint8List(64),
    inputWidth: 224,
    inputHeight: 224,
    quality: ImageQualityReport(
      width: 224,
      height: 224,
      meanLuminance: warning == null ? 120 : 15,
      laplacianVariance: warning == null ? 200 : 5,
      isTooDark: warning != null,
      isOverexposed: false,
      isBlurry: warning != null,
    ),
  );
}

void main() {
  group('Bundled PlantVillage assets', () {
    test('labels.txt contains exactly 38 ordered non-empty classes', () {
      final raw = File('assets/ml/labels.txt').readAsStringSync();
      final labels = PlantMLService.parseLabels(raw);
      expect(labels.length, 38);
      expect(labels.first, 'Apple___Apple_scab');
      expect(labels.last, 'Tomato___healthy');
      expect(labels.toSet().length, 38);
    });

    test(
      'plant_classifier.tflite is valid TFL3 flatbuffer matching verified size',
      () {
        final file = File('assets/ml/plant_classifier.tflite');
        expect(file.existsSync(), isTrue);
        final bytes = file.readAsBytesSync();
        expect(bytes.length, 3148772);
        final magic = String.fromCharCodes(bytes.sublist(4, 8));
        expect(magic, 'TFL3');
      },
    );
  });

  group('PlantMLService ranking & safety', () {
    late List<String> labels;
    late String rawLabels;

    setUp(() {
      rawLabels = File('assets/ml/labels.txt').readAsStringSync();
      labels = PlantMLService.parseLabels(rawLabels);
    });

    test(
      'sorts top-3 predictions descending and marks confident result ok',
      () {
        final scores = List<double>.filled(38, 0.001);
        scores[37] = 0.78; // Tomato___healthy
        scores[29] = 0.14; // Tomato___Early_blight
        scores[30] = 0.05; // Tomato___Late_blight

        final result = PlantMLService.buildResultFromScores(
          rawScores: scores,
          labels: labels,
        );

        expect(result.status, MlStatus.ok);
        expect(result.isUnknownOrAmbiguous, isFalse);
        expect(result.topPredictions, hasLength(3));
        expect(result.topPredictions[0].label, 'Tomato___healthy');
        expect(result.topPredictions[1].label, 'Tomato___Early_blight');
        expect(result.topPredictions[2].label, 'Tomato___Late_blight');
        expect(
          result.topPredictions[0].confidence,
          greaterThan(result.topPredictions[1].confidence),
        );
        expect(
          result.topPredictions[1].confidence,
          greaterThan(result.topPredictions[2].confidence),
        );
      },
    );

    test('marks low-confidence output below 0.45 honestly', () {
      final scores = List<double>.filled(38, 0.02);
      scores[0] = 0.28;

      final result = PlantMLService.buildResultFromScores(
        rawScores: scores,
        labels: labels,
      );

      expect(result.status, MlStatus.lowConfidence);
      expect(result.isUnknownOrAmbiguous, isTrue);
      expect(result.message, contains('Low confidence'));
    });

    test('marks narrow top-1/top-2 margin as ambiguous lowConfidence', () {
      final scores = List<double>.filled(38, 0.001);
      scores[0] = 0.49;
      scores[1] = 0.44; // margin = 0.05 < 0.12

      final result = PlantMLService.buildResultFromScores(
        rawScores: scores,
        labels: labels,
      );

      expect(result.status, MlStatus.lowConfidence);
      expect(result.isUnknownOrAmbiguous, isTrue);
    });

    test(
      'rejects mismatched output length or NaN values without fabricating labels',
      () {
        final mismatch = PlantMLService.buildResultFromScores(
          rawScores: const [0.5, 0.5],
          labels: labels,
        );
        expect(mismatch.status, MlStatus.unavailable);
        expect(mismatch.topPredictions, isEmpty);

        final nanScores = List<double>.filled(38, 0.0);
        nanScores[0] = double.nan;
        final nanResult = PlantMLService.buildResultFromScores(
          rawScores: nanScores,
          labels: labels,
        );
        expect(nanResult.status, MlStatus.unavailable);
        expect(nanResult.topPredictions, isEmpty);
      },
    );

    test(
      'loads runtime, verifies tensors, and runs classification via fake runtime',
      () async {
        final scores = List<double>.filled(38, 0.002);
        scores[29] = 0.81; // Tomato___Early_blight
        scores[30] = 0.08;
        scores[37] = 0.04;

        final service = PlantMLService(
          runtime: _FakeMlRuntime(supported: true, scores: scores),
          assetBundle: _MemoryAssetBundle({
            PlantMLService.defaultLabelsAssetPath: rawLabels,
          }),
        );

        expect(await service.initialize(), isTrue);
        expect(service.isReady, isTrue);
        expect(service.labels.length, 38);

        final result = await service.classify(_dummyPreprocessed());
        expect(result.status, MlStatus.ok);
        expect(result.topLabel, 'Tomato___Early_blight');
        expect(result.topPredictions.length, 3);
      },
    );

    test(
      'returns unavailable when model fails to load or tensor shape mismatches',
      () async {
        final badShapeService = PlantMLService(
          runtime: _FakeMlRuntime(
            supported: true,
            scores: List<double>.filled(38, 0.0),
            info: const LoadedTensorInfo(
              inputShape: [1, 128, 128, 3],
              inputType: 'float32',
              outputShape: [1, 38],
              outputType: 'float32',
            ),
          ),
          assetBundle: _MemoryAssetBundle({
            PlantMLService.defaultLabelsAssetPath: rawLabels,
          }),
        );

        expect(await badShapeService.initialize(), isFalse);
        final res = await badShapeService.classify(_dummyPreprocessed());
        expect(res.status, MlStatus.unavailable);
        expect(res.topLabel, isNull);
        expect(res.topPredictions, isEmpty);
      },
    );

    test(
      'returns Android-only message on unsupported platform without loading assets',
      () async {
        final emptyBundle = _MemoryAssetBundle({});
        final service = PlantMLService(
          runtime: _FakeMlRuntime(supported: false, scores: const []),
          assetBundle: emptyBundle,
        );

        final res = await service.classify(_dummyPreprocessed());
        expect(res.status, MlStatus.unavailable);
        expect(res.topPredictions, isEmpty);
        expect(res.message, contains('Android'));
        expect(res.message, isNot(contains('Unable to load asset')));
      },
    );

    test('formats PlantVillage class names cleanly for display', () {
      expect(
        PlantMLService.formatLabel('Tomato___Early_blight'),
        'Tomato — Early blight',
      );
      expect(
        PlantMLService.formatLabel('Corn_(maize)___Common_rust_'),
        'Corn (maize) — Common rust',
      );
    });
  });
}
