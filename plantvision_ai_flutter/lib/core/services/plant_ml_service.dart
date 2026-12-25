import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

import 'image_preprocessor.dart';
import 'ml_runtime.dart';

/// Structured real output from the bundled on-device 38-class PlantVillage model.
///
/// Never fabricates labels or probabilities.
class PlantMlResult {
  const PlantMlResult({
    required this.status,
    required this.modelName,
    required this.modelVersion,
    required this.topPredictions,
    this.topLabel,
    this.topConfidence,
    this.isUnknownOrAmbiguous = false,
    this.message,
  });

  final MlStatus status;
  final String modelName;
  final String modelVersion;
  final List<MlPredictionDto> topPredictions;
  final String? topLabel;
  final double? topConfidence;

  /// True when probability is low or top-1/top-2 margin is too narrow to trust.
  final bool isUnknownOrAmbiguous;
  final String? message;

  factory PlantMlResult.unavailable({
    required String reason,
    String modelName = PlantMLService.defaultModelName,
    String modelVersion = PlantMLService.defaultModelVersion,
  }) {
    return PlantMlResult(
      status: MlStatus.unavailable,
      modelName: modelName,
      modelVersion: modelVersion,
      topPredictions: const [],
      isUnknownOrAmbiguous: true,
      message: reason,
    );
  }
}

/// On-device inference service for the custom-trained PlantVision AI model
/// (`mobilenetv3_small_100`, FP16 weight-quantized, 38 PlantVillage classes).
///
/// Verified scope: 38 crop/leaf-condition classes (NOT a universal plant ID model).
class PlantMLService {
  PlantMLService({
    MlModelRuntime? runtime,
    AssetBundle? assetBundle,
    this.modelAssetPath = defaultModelAssetPath,
    this.labelsAssetPath = defaultLabelsAssetPath,
  }) : _runtime = runtime ?? createMlRuntime(),
       _bundle = assetBundle ?? rootBundle;

  static const String defaultModelName = 'plantvillage_mobilenetv3_small_fp16';
  static const String defaultModelVersion = '2.0.0-custom-ep19';
  static const String defaultModelAssetPath =
      'assets/ml/plant_classifier.tflite';
  static const String defaultLabelsAssetPath = 'assets/ml/labels.txt';
  static const int expectedClassCount = 38;
  static const int expectedInputSize = 224;

  /// Below this probability, results are surfaced as `MlStatus.lowConfidence`.
  static const double confidenceThreshold = 0.45;

  /// When (top1 - top2) is smaller than this gap, flag as ambiguous/unknown.
  static const double minTopMargin = 0.12;

  final MlModelRuntime _runtime;
  final AssetBundle _bundle;
  final String modelAssetPath;
  final String labelsAssetPath;

  List<String> _labels = const [];
  bool _initialized = false;
  String? _initError;

  bool get isPlatformSupported => _runtime.isSupportedOnPlatform;
  bool get isReady => _initialized && _runtime.isLoaded && _labels.isNotEmpty;
  String? get initError => _initError;
  List<String> get labels => List<String>.unmodifiable(_labels);
  LoadedTensorInfo? get tensorInfo => _runtime.tensorInfo;

  /// Loads `labels.txt` and `plant_classifier.tflite`, verifying tensor shapes
  /// and label ordering count match the 38-class PlantVillage spec exactly.
  ///
  /// Checks platform support FIRST so Web preview never attempts to load native
  /// ML assets or displays a misleading missing-file error.
  Future<bool> initialize() async {
    if (isReady) return true;
    _initError = null;

    if (!_runtime.isSupportedOnPlatform) {
      _initError =
          'On-device ML is available on Android devices. You can still upload a plant photo here for Gemini visual analysis.';
      return false;
    }

    try {
      final rawLabels = await _bundle.loadString(labelsAssetPath);
      final parsedLabels = parseLabels(rawLabels);
      if (parsedLabels.length != expectedClassCount) {
        _initError =
            'Expected $expectedClassCount PlantVillage labels, found ${parsedLabels.length}.';
        return false;
      }

      final info = await _runtime.loadFromAsset(modelAssetPath);
      _validateTensorInfo(info, parsedLabels.length);

      _labels = parsedLabels;
      _initialized = true;
      return true;
    } catch (e) {
      _initError = 'Could not load on-device ML model: $e';
      _initialized = false;
      return false;
    }
  }

  /// Runs real on-device inference on a preprocessed image and returns top-3
  /// sorted predictions with honest low-confidence / unknown handling.
  Future<PlantMlResult> classify(PreprocessedPlantImage preprocessed) async {
    if (!isReady) {
      final loaded = await initialize();
      if (!loaded) {
        return PlantMlResult.unavailable(
          reason: _initError ?? 'On-device ML model is unavailable.',
        );
      }
    }

    try {
      final input4D = ImagePreprocessor.to4DTensor(preprocessed.modelInput);
      final rawScores = await _runtime.runFloat32(input4D, _labels.length);
      return buildResultFromScores(
        rawScores: rawScores,
        labels: _labels,
        qualityWarning: preprocessed.quality.warningMessage,
      );
    } catch (e) {
      return PlantMlResult.unavailable(
        reason: 'On-device ML inference failed: $e',
      );
    }
  }

  /// Pure-Dart label parser used by both runtime initialization and unit tests.
  static List<String> parseLabels(String rawContent) {
    return rawContent
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
  }

  /// Pure-Dart top-3 ranker and confidence/ambiguity evaluator (100% testable).
  static PlantMlResult buildResultFromScores({
    required List<double> rawScores,
    required List<String> labels,
    String? qualityWarning,
    String modelName = defaultModelName,
    String modelVersion = defaultModelVersion,
  }) {
    if (rawScores.length != labels.length || rawScores.isEmpty) {
      return PlantMlResult.unavailable(
        reason:
            'Model output length (${rawScores.length}) does not match label count (${labels.length}).',
        modelName: modelName,
        modelVersion: modelVersion,
      );
    }

    // Reject NaN/Inf outputs honestly.
    final sanitized = <double>[];
    var sum = 0.0;
    for (final s in rawScores) {
      if (s.isNaN || s.isInfinite || s < 0) {
        return PlantMlResult.unavailable(
          reason: 'Model emitted invalid score values.',
          modelName: modelName,
          modelVersion: modelVersion,
        );
      }
      sanitized.add(s);
      sum += s;
    }

    // The verified model ends with SOFTMAX; if a test/runtime ever returned
    // slightly unnormalized values, only normalize when sum differs meaningfully.
    final probabilities = (sum > 0.0 && (sum < 0.98 || sum > 1.02))
        ? sanitized.map((v) => v / sum).toList(growable: false)
        : sanitized;

    final indexed = List<int>.generate(probabilities.length, (i) => i);
    indexed.sort((a, b) => probabilities[b].compareTo(probabilities[a]));

    final topCount = math.min(3, indexed.length);
    final top3 = <MlPredictionDto>[
      for (var i = 0; i < topCount; i++)
        MlPredictionDto(
          label: labels[indexed[i]],
          confidence: probabilities[indexed[i]].clamp(0.0, 1.0),
        ),
    ];

    final top1 = top3.first;
    final top2Conf = top3.length > 1 ? top3[1].confidence : 0.0;
    final margin = top1.confidence - top2Conf;

    final isLowConf = top1.confidence < confidenceThreshold;
    final isAmbiguous = margin < minTopMargin;
    final hasQualityIssue = qualityWarning != null && qualityWarning.isNotEmpty;

    final status = (isLowConf || isAmbiguous)
        ? MlStatus.lowConfidence
        : MlStatus.ok;

    final notes = <String>[];
    if (hasQualityIssue) {
      notes.add(qualityWarning);
    }
    if (isLowConf) {
      notes.add(
        'Low confidence (${(top1.confidence * 100).toStringAsFixed(1)}%). '
        'This image may be outside the 38 PlantVillage crop/leaf classes or unclear.',
      );
    } else if (isAmbiguous) {
      notes.add(
        'Top predictions are very close—retake a sharper single-leaf photo in natural light.',
      );
    }

    return PlantMlResult(
      status: status,
      modelName: modelName,
      modelVersion: modelVersion,
      topPredictions: top3,
      topLabel: top1.label,
      topConfidence: top1.confidence,
      isUnknownOrAmbiguous: isLowConf || isAmbiguous,
      message: notes.isEmpty ? null : notes.join(' '),
    );
  }

  /// Formats a PlantVillage label (e.g., `Tomato___Early_blight`) for display.
  static String formatLabel(String rawLabel) {
    return rawLabel
        .replaceAll('___', ' — ')
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static void _validateTensorInfo(LoadedTensorInfo info, int labelCount) {
    final inShape = info.inputShape;
    final outShape = info.outputShape;
    final validIn =
        inShape.length == 4 &&
        inShape[0] == 1 &&
        inShape[1] == expectedInputSize &&
        inShape[2] == expectedInputSize &&
        inShape[3] == 3;
    if (!validIn) {
      throw StateError(
        'Unexpected model input shape $inShape (expected [1, $expectedInputSize, $expectedInputSize, 3]).',
      );
    }
    final validOut =
        outShape.length == 2 && outShape[0] == 1 && outShape[1] == labelCount;
    if (!validOut) {
      throw StateError(
        'Unexpected model output shape $outShape (expected [1, $labelCount]).',
      );
    }
    if (!info.inputType.toLowerCase().contains('float32')) {
      throw StateError(
        'Unexpected model input type ${info.inputType} (expected float32).',
      );
    }
  }

  void dispose() {
    _runtime.dispose();
    _initialized = false;
  }
}
