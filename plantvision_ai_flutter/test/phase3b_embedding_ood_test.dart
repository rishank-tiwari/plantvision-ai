import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantvision_ai/core/services/image_preprocessor.dart';
import 'package:plantvision_ai/core/services/ml_runtime.dart';
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai/core/services/plant_ml_service.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

class _DiskBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      File(key).readAsString();

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

class _MemoryBundle extends CachingAssetBundle {
  _MemoryBundle(this.strings);
  final Map<String, String> strings;

  @override
  Future<ByteData> load(String key) async => ByteData(0);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final v = strings[key];
    if (v == null) throw FlutterError('Missing asset: $key');
    return v;
  }
}

class _FakeDualRuntime implements EmbeddingMlModelRuntime {
  _FakeDualRuntime({
    required this.probs,
    required this.embedding,
  });

  final List<double> probs;
  final List<double> embedding;
  final LoadedTensorInfo info = const LoadedTensorInfo(
    inputShape: [1, 224, 224, 3],
    inputType: 'float32',
    outputShape: [1, 38],
    outputType: 'float32',
    outputCount: 2,
    probabilitiesOutputIndex: 1, // Deliberately swapped like real TFLite!
    embeddingOutputIndex: 0,
    embeddingShape: [1, 1024],
    embeddingType: 'float32',
  );
  bool _loaded = false;
  int dualCalls = 0;

  @override
  bool get isSupportedOnPlatform => true;

  @override
  bool get isLoaded => _loaded;

  @override
  LoadedTensorInfo? get tensorInfo => _loaded ? info : null;

  @override
  Future<LoadedTensorInfo> loadFromAsset(String assetPath) async {
    _loaded = true;
    return info;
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
  ) async {
    dualCalls++;
    return MlInferenceOutput(probabilities: probs, embedding: embedding);
  }

  @override
  void dispose() => _loaded = false;
}

List<double> _confidentScores(int winnerIdx, double p1) {
  final rest = (1.0 - p1) / 37.0;
  final s = List<double>.filled(38, rest);
  s[winnerIdx] = p1;
  return s;
}

PreprocessedPlantImage _cleanImage({double yellowOrangeRatio = 0.05}) {
  return PreprocessedPlantImage(
    modelInput: Float32List(224 * 224 * 3),
    uploadJpegBytes: Uint8List(64),
    inputWidth: 224,
    inputHeight: 224,
    quality: ImageQualityReport(
      width: 224,
      height: 224,
      meanLuminance: 120,
      laplacianVariance: 240,
      isTooDark: false,
      isOverexposed: false,
      isBlurry: false,
      exgPositiveRatio: 0.55,
      leafHueRatio: 0.72,
      yellowOrangeRatio: yellowOrangeRatio,
      hasFramingOrColorRisk: yellowOrangeRatio > 0.55,
    ),
  );
}

void main() {
  late String rawLabels;
  late List<String> labels;
  late OfflineDiseaseReportService reportService;

  setUp(() async {
    rawLabels = File('assets/ml/labels.txt').readAsStringSync();
    labels = PlantMLService.parseLabels(rawLabels);
    reportService = OfflineDiseaseReportService(assetBundle: _DiskBundle());
    await reportService.initialize();
  });

  group('Phase 3B bundled model & centroid assets', () {
    test('legacy plant_classifier.tflite remains untouched backup', () {
      final f = File('assets/ml/plant_classifier.tflite');
      expect(f.existsSync(), isTrue);
      expect(f.lengthSync(), 3148772);
    });

    test('dual-output plant_classifier_v2_ood.tflite is valid TFL3', () {
      final f = File('assets/ml/plant_classifier_v2_ood.tflite');
      expect(f.existsSync(), isTrue);
      final bytes = f.readAsBytesSync();
      expect(bytes.length, 3152404);
      expect(String.fromCharCodes(bytes.sublist(4, 8)), 'TFL3');
    });

    test('class_centroids.json matches labels.txt 38x1024 unit vectors', () {
      final f = File('assets/ml/class_centroids.json');
      expect(f.existsSync(), isTrue);
      final centroids = PlantMLService.parseClassCentroids(
        f.readAsStringSync(),
        labels,
      );
      expect(centroids.length, 38);
      for (var i = 0; i < centroids.length; i++) {
        expect(centroids[i].length, 1024);
        final selfCos = PlantMLService.computeCosineSimilarity(
          centroids[i],
          centroids[i],
        );
        expect(selfCos, closeTo(1.0, 1e-6), reason: 'class $i self-cosine');
      }
    });
  });

  group('Phase 3B centroid parsing & cosine math', () {
    test('computeCosineSimilarity handles normal and invalid vectors', () {
      expect(PlantMLService.computeCosineSimilarity([1, 0], [1, 0]), closeTo(1.0, 1e-9));
      expect(PlantMLService.computeCosineSimilarity([1, 0], [0, 1]), closeTo(0.0, 1e-9));
      expect(PlantMLService.computeCosineSimilarity([1, 0], [-1, 0]), closeTo(-1.0, 1e-9));
      expect(PlantMLService.computeCosineSimilarity([2, 0], [5, 0]), closeTo(1.0, 1e-9));
      expect(PlantMLService.computeCosineSimilarity([1, 0], [1]), isNull);
      expect(PlantMLService.computeCosineSimilarity([0, 0], [1, 0]), isNull);
      expect(PlantMLService.computeCosineSimilarity([double.nan, 1], [1, 0]), isNull);
    });

    test('parseClassCentroids rejects wrong label order and bad dim', () {
      final badLabels = List<String>.from(labels);
      badLabels[0] = badLabels[1];
      final payload = jsonEncode({
        'embedding_dim': 1024,
        'num_classes': 38,
        'labels': badLabels,
        'centroids': List.generate(38, (_) => List<double>.filled(1024, 1.0)),
      });
      expect(
        () => PlantMLService.parseClassCentroids(payload, labels),
        throwsFormatException,
      );

      final badDim = jsonEncode({
        'embedding_dim': 512,
        'num_classes': 38,
        'labels': labels,
        'centroids': List.generate(38, (_) => List<double>.filled(512, 1.0)),
      });
      expect(
        () => PlantMLService.parseClassCentroids(badDim, labels),
        throwsFormatException,
      );
    });
  });

  group('Phase 3B two-tier embedding OOD gate', () {
    test('Tier 1 (< 0.62) rejects stubborn OOD profile as unsupported', () async {
      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(27, 0.954), // Strawberry___Leaf_scorch (brinjal profile)
        labels: labels,
        embeddingSimilarity: 0.436,
      );
      expect(ml.isOutOfDistribution, isTrue);
      expect(ml.isEmbeddingOutOfDistribution, isTrue);
      expect(ml.status, MlStatus.lowConfidence);
      expect(ml.decisionState, PlantMlDecisionState.unsupported);
      expect(ml.embeddingSimilarity, closeTo(0.436, 1e-6));

      final rep = await reportService.generateReport(ml);
      expect(rep.reportState, OfflineReportState.unsupported);
    });

    test('Tier 2 (0.62..0.78) downgrades domain-shifted outdoor leaf to lowConfidence', () async {
      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(4, 0.91), // Blueberry___healthy (PD-03 profile)
        labels: labels,
        embeddingSimilarity: 0.697,
      );
      expect(ml.isOutOfDistribution, isFalse);
      expect(ml.isEmbeddingOutOfDistribution, isFalse);
      expect(ml.status, MlStatus.lowConfidence);
      expect(ml.decisionState, PlantMlDecisionState.lowConfidence);
      expect(ml.message, contains('embedding similarity 70%'));

      final rep = await reportService.generateReport(ml);
      expect(rep.reportState, OfflineReportState.lowConfidence);
      expect(rep.uncertaintyNote, contains('embedding similarity 70%'));
    });

    test('Tier 3 (>= 0.78) allows supported leaf to pass through cleanly', () async {
      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(30, 0.872), // Tomato___Late_blight (PD-33 profile)
        labels: labels,
        embeddingSimilarity: 0.853,
      );
      expect(ml.status, MlStatus.ok);
      expect(ml.decisionState, PlantMlDecisionState.supported);
      expect(ml.isOutOfDistribution, isFalse);

      final rep = await reportService.generateReport(ml);
      expect(rep.reportState, OfflineReportState.confident);
    });

    test('exact threshold boundaries: 0.6199 / 0.62 / 0.7799 / 0.78', () {
      expect(
        PlantMLService.buildResultFromScores(
          rawScores: _confidentScores(37, 0.95),
          labels: labels,
          embeddingSimilarity: 0.6199,
        ).decisionState,
        PlantMlDecisionState.unsupported,
      );
      expect(
        PlantMLService.buildResultFromScores(
          rawScores: _confidentScores(37, 0.95),
          labels: labels,
          embeddingSimilarity: 0.62,
        ).decisionState,
        PlantMlDecisionState.lowConfidence,
      );
      expect(
        PlantMLService.buildResultFromScores(
          rawScores: _confidentScores(37, 0.95),
          labels: labels,
          embeddingSimilarity: 0.7799,
        ).decisionState,
        PlantMlDecisionState.lowConfidence,
      );
      expect(
        PlantMLService.buildResultFromScores(
          rawScores: _confidentScores(37, 0.95),
          labels: labels,
          embeddingSimilarity: 0.78,
        ).decisionState,
        PlantMlDecisionState.supported,
      );
    });

    test('Phase 3A yellow_orange > 0.55 still downgrades even when predCos >= 0.78 (wheat)', () {
      final imgPrep = _cleanImage(yellowOrangeRatio: 0.775);
      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(7, 0.96),
        labels: labels,
        qualityReport: imgPrep.quality,
        embeddingSimilarity: 0.828,
      );
      expect(ml.isOutOfDistribution, isFalse);
      expect(ml.decisionState, PlantMlDecisionState.lowConfidence);
      expect(ml.message, contains('Framing/domain caution'));
    });

    test('dual-output runtime computes predCos from real class_centroids.json', () async {
      final rawCentroids = File('assets/ml/class_centroids.json').readAsStringSync();
      final centroids = PlantMLService.parseClassCentroids(rawCentroids, labels);

      final service = PlantMLService(
        runtime: _FakeDualRuntime(
          probs: _confidentScores(27, 0.95),
          embedding: centroids[27], // exact match -> cos = 1.0
        ),
        assetBundle: _DiskBundle(),
      );
      expect(await service.initialize(), isTrue);
      expect(service.hasEmbeddingSupport, isTrue);

      final okRes = await service.classify(_cleanImage());
      expect(okRes.status, MlStatus.ok);
      expect(okRes.embeddingSimilarity, closeTo(1.0, 1e-6));

      // Orthogonal/different class embedding -> low cos -> unsupported!
      final negEmb = centroids[27].map((v) => -v).toList();
      final serviceOod = PlantMLService(
        runtime: _FakeDualRuntime(
          probs: _confidentScores(27, 0.95),
          embedding: negEmb,
        ),
        assetBundle: _DiskBundle(),
      );
      expect(await serviceOod.initialize(), isTrue);
      final oodRes = await serviceOod.classify(_cleanImage());
      expect(oodRes.decisionState, PlantMlDecisionState.unsupported);
      expect(oodRes.embeddingSimilarity, closeTo(-1.0, 1e-6));
    });

    test('missing class_centroids.json degrades gracefully without crashing', () async {
      final runtime = _FakeDualRuntime(
        probs: _confidentScores(37, 0.95),
        embedding: List<double>.filled(1024, 0.03125),
      );
      final service = PlantMLService(
        runtime: runtime,
        assetBundle: _MemoryBundle({
          PlantMLService.defaultLabelsAssetPath: rawLabels,
        }),
      );
      expect(await service.initialize(), isTrue);
      expect(service.hasCentroids, isFalse);
      expect(service.hasEmbeddingSupport, isFalse);

      final res = await service.classify(_cleanImage());
      expect(res.status, MlStatus.ok);
      expect(res.embeddingSimilarity, isNull);
    });
  });
}
