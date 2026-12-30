import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

import 'image_preprocessor.dart';
import 'ml_runtime.dart';

/// Granular client-side reliability state for on-device ML output.
///
/// Maps cleanly onto the generated Serverpod [MlStatus] enum without editing
/// generated protocol files (`supported -> ok`, `unavailable -> unavailable`,
/// all cautious states `-> lowConfidence`).
enum PlantMlDecisionState {
  supported,
  ambiguous,
  lowConfidence,
  poorQuality,
  unsupported,
  unavailable,
}

/// Structured real output from the bundled on-device 38-class PlantVillage model.
///
/// Never fabricates labels or probabilities.
class PlantMlResult {
  const PlantMlResult({
    required this.status,
    required this.modelName,
    required this.modelVersion,
    required this.topPredictions,
    this.decisionState = PlantMlDecisionState.unavailable,
    this.topLabel,
    this.topConfidence,
    this.topMargin,
    this.normalizedEntropy,
    this.isUnknownOrAmbiguous = false,
    this.isOutOfDistribution = false,
    this.oodReasons = const [],
    this.message,
  });

  final MlStatus status;
  final PlantMlDecisionState decisionState;
  final String modelName;
  final String modelVersion;
  final List<MlPredictionDto> topPredictions;
  final String? topLabel;
  final double? topConfidence;
  final double? topMargin;
  final double? normalizedEntropy;

  /// True when probability is low, entropy is high, or top-1/top-2 margin is too narrow to trust.
  final bool isUnknownOrAmbiguous;

  /// True when multi-signal checks indicate a non-plant, UI, noise, or unsupported input.
  final bool isOutOfDistribution;

  /// Evidence-based reasons explaining why OOD rejection fired.
  final List<String> oodReasons;

  final String? message;

  factory PlantMlResult.unavailable({
    required String reason,
    String modelName = PlantMLService.defaultModelName,
    String modelVersion = PlantMLService.defaultModelVersion,
  }) {
    return PlantMlResult(
      status: MlStatus.unavailable,
      decisionState: PlantMlDecisionState.unavailable,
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

  /// Evidence-based normalized Shannon entropy ceiling (`H(p) / ln(K)`).
  /// Calibrated on 147 PlantVillage leaves (Set A max=0.152, Set B max=0.116,
  /// rotated stress=0.205; non-plant screenshots start at 0.340).
  static const double maxEntropyForConfident = 0.27;
  static const double highEntropyOodThreshold = 0.50;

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
        qualityReport: preprocessed.quality,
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

  /// Computes normalized Shannon entropy in `[0.0, 1.0]` for a probability vector.
  static double computeNormalizedEntropy(List<double> probabilities) {
    if (probabilities.length <= 1) return 0.0;
    var sum = 0.0;
    for (final p in probabilities) {
      if (p > 0.0) sum += p;
    }
    if (sum <= 0.0) return 1.0;
    var h = 0.0;
    for (final raw in probabilities) {
      final p = raw / sum;
      if (p > 1e-12) h -= p * math.log(p);
    }
    return (h / math.log(probabilities.length)).clamp(0.0, 1.0);
  }

  /// Pure-Dart top-3 ranker and multi-signal confidence/OOD evaluator (100% testable).
  static PlantMlResult buildResultFromScores({
    required List<double> rawScores,
    required List<String> labels,
    String? qualityWarning,
    ImageQualityReport? qualityReport,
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
    final normalizedEntropy = computeNormalizedEntropy(probabilities);

    final isLowConf = top1.confidence < confidenceThreshold;
    final isHighEntropy = normalizedEntropy > maxEntropyForConfident;
    final isVeryHighEntropy = normalizedEntropy >= highEntropyOodThreshold;
    final isAmbiguous = !isLowConf && margin < minTopMargin;
    final hasQualityIssue =
        (qualityReport?.hasQualityWarning ?? false) ||
        (qualityWarning != null && qualityWarning.isNotEmpty);

    final oodReasons = <String>[
      if (qualityReport != null) ...qualityReport.oodReasons,
    ];
    final hasImageOod = qualityReport?.hasOodImageSignal ?? false;
    final hasDiffuseLowFoliage =
        (isVeryHighEntropy || isLowConf) &&
        qualityReport != null &&
        !qualityReport.isTooDark &&
        qualityReport.exgPositiveRatio < 0.12 &&
        qualityReport.leafHueRatio < 0.15;
    if (hasDiffuseLowFoliage && oodReasons.isEmpty) {
      oodReasons.add(
        'Diffused prediction across unrelated classes combined with minimal leaf foliage.',
      );
    }
    final isOutOfDistribution = hasImageOod || hasDiffuseLowFoliage;
    final hasFramingRisk = qualityReport?.hasFramingOrColorRisk ?? false;

    final PlantMlDecisionState decisionState;
    if (isOutOfDistribution) {
      decisionState = PlantMlDecisionState.unsupported;
    } else if (hasQualityIssue) {
      decisionState = PlantMlDecisionState.poorQuality;
    } else if (isLowConf || (isHighEntropy && !isAmbiguous) || hasFramingRisk) {
      decisionState = PlantMlDecisionState.lowConfidence;
    } else if (isAmbiguous) {
      decisionState = PlantMlDecisionState.ambiguous;
    } else {
      decisionState = PlantMlDecisionState.supported;
    }

    final status = decisionState == PlantMlDecisionState.supported
        ? MlStatus.ok
        : MlStatus.lowConfidence;

    final notes = <String>[];
    if (qualityWarning != null && qualityWarning.isNotEmpty) {
      notes.add(qualityWarning);
    } else if (qualityReport?.warningMessage != null) {
      notes.add(qualityReport!.warningMessage!);
    }
    if (isOutOfDistribution) {
      notes.add(
        'Unsupported or non-leaf image detected: ${oodReasons.join(' ')} '
        'Do not treat the top match as a confirmed plant diagnosis.',
      );
    } else if (isLowConf) {
      notes.add(
        'Low confidence (${(top1.confidence * 100).toStringAsFixed(1)}%). '
        'This image may be outside the 38 PlantVillage crop/leaf classes or unclear.',
      );
    } else if (isHighEntropy) {
      notes.add(
        'Uncertain prediction spread across multiple classes '
        '(entropy ${(normalizedEntropy * 100).toStringAsFixed(0)}%). '
        'Verify that the frame shows a single leaf from a supported crop.',
      );
    } else if (hasFramingRisk && qualityReport?.framingWarningMessage != null) {
      notes.add(qualityReport!.framingWarningMessage!);
    } else if (isAmbiguous) {
      notes.add(
        'Top predictions are very close—retake a sharper single-leaf photo in natural light.',
      );
    }

    return PlantMlResult(
      status: status,
      decisionState: decisionState,
      modelName: modelName,
      modelVersion: modelVersion,
      topPredictions: top3,
      topLabel: top1.label,
      topConfidence: top1.confidence,
      topMargin: margin,
      normalizedEntropy: normalizedEntropy,
      isUnknownOrAmbiguous:
          isLowConf ||
          isHighEntropy ||
          isAmbiguous ||
          isOutOfDistribution ||
          hasQualityIssue ||
          hasFramingRisk,
      isOutOfDistribution: isOutOfDistribution,
      oodReasons: List<String>.unmodifiable(oodReasons),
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
