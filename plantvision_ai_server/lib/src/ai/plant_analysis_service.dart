import 'dart:convert';
import 'dart:typed_data';

import '../generated/protocol.dart';
import 'gemini_vision_client.dart';

/// Evaluated consistency flags comparing real on-device ML output and AI output.
class ConsistencyEvaluation {
  const ConsistencyEvaluation({
    required this.hasMlAiConflict,
    required this.isLowConfidence,
    this.conflictNote,
    this.warningMessage,
  });

  final bool hasMlAiConflict;
  final String? conflictNote;
  final bool isLowConfidence;
  final String? warningMessage;
}

/// Coordinates real on-device ML input sanitization, Gemini Vision calls,
/// and honest low-confidence / conflict detection.
///
/// Never invents plant identifications or disease diagnoses.
class PlantAnalysisService {
  static const double mlConfidenceThreshold = 0.45;
  static const double aiSpeciesConfidenceThreshold = 0.50;

  /// Sanitizes ML predictions sent by the Android client.
  ///
  /// When [mlStatus] is [MlStatus.unavailable], all label/confidence fields
  /// are stripped to null so no phantom prediction can ever be persisted.
  static ({
    MlStatus status,
    String? modelName,
    String? modelVersion,
    String? topLabel,
    double? topConfidence,
    List<MlPredictionDto> predictions,
  })
  sanitizeMlInput({
    required MlStatus mlStatus,
    String? mlModelName,
    String? mlModelVersion,
    String? mlTopLabel,
    double? mlConfidence,
    List<MlPredictionDto>? mlTopPredictions,
  }) {
    if (mlStatus == MlStatus.unavailable) {
      return (
        status: MlStatus.unavailable,
        modelName: null,
        modelVersion: null,
        topLabel: null,
        topConfidence: null,
        predictions: const [],
      );
    }

    final cleanPredictions = <MlPredictionDto>[];
    if (mlTopPredictions != null) {
      for (final p in mlTopPredictions.take(5)) {
        final label = p.label.trim();
        if (label.isEmpty) continue;
        if (p.confidence.isNaN || p.confidence < 0.0 || p.confidence > 1.0) {
          throw AppException(
            code: 'INVALID_ML_CONFIDENCE',
            message: 'ML prediction confidence must be between 0.0 and 1.0.',
          );
        }
        cleanPredictions.add(
          MlPredictionDto(label: label, confidence: p.confidence),
        );
      }
    }

    final rawTopLabel = mlTopLabel?.trim();
    if (mlConfidence != null &&
        (mlConfidence.isNaN || mlConfidence < 0.0 || mlConfidence > 1.0)) {
      throw AppException(
        code: 'INVALID_ML_CONFIDENCE',
        message: 'ML confidence must be between 0.0 and 1.0.',
      );
    }

    final effectiveLabel = (rawTopLabel != null && rawTopLabel.isNotEmpty)
        ? rawTopLabel
        : (cleanPredictions.isNotEmpty ? cleanPredictions.first.label : null);
    final effectiveConfidence =
        mlConfidence ??
        (cleanPredictions.isNotEmpty
            ? cleanPredictions.first.confidence
            : null);

    if (effectiveLabel == null || effectiveConfidence == null) {
      return (
        status: MlStatus.unavailable,
        modelName: null,
        modelVersion: null,
        topLabel: null,
        topConfidence: null,
        predictions: const [],
      );
    }

    final effectiveStatus = effectiveConfidence < mlConfidenceThreshold
        ? MlStatus.lowConfidence
        : mlStatus;

    final listWithTop = cleanPredictions.isNotEmpty
        ? cleanPredictions
        : [
            MlPredictionDto(
              label: effectiveLabel,
              confidence: effectiveConfidence,
            ),
          ];

    return (
      status: effectiveStatus,
      modelName: _trimOrNull(mlModelName),
      modelVersion: _trimOrNull(mlModelVersion),
      topLabel: effectiveLabel,
      topConfidence: effectiveConfidence,
      predictions: listWithTop,
    );
  }

  /// Runs Gemini 3.8 Flash visual explanation against verified image bytes.
  static Future<GeminiVisionResult> runVisionAnalysis({
    required GeminiVisionClient client,
    required Uint8List imageBytes,
    required String mimeType,
    required MlStatus mlStatus,
    String? mlModelName,
    List<MlPredictionDto> mlPredictions = const [],
  }) {
    return client.analyzePlantImage(
      imageBytes: imageBytes,
      mimeType: mimeType,
      mlStatus: mlStatus,
      mlModelName: mlModelName,
      mlPredictions: mlPredictions,
    );
  }

  /// Evaluates low-confidence warnings and real ML vs Gemini AI conflicts
  /// without hiding either result or fabricating a merged guess.
  static ConsistencyEvaluation evaluateConsistency({
    required MlStatus mlStatus,
    String? mlTopLabel,
    double? mlConfidence,
    required AiStatus aiStatus,
    bool isPlantDetected = true,
    String? aiCommonName,
    String? aiScientificName,
    double? aiSpeciesConfidence,
    bool? aiAgreesWithMl,
    String? aiDisagreementNote,
    String? imageQualityNotes,
  }) {
    final warnings = <String>[];
    var isLowConfidence = false;
    var hasConflict = false;
    String? conflictNote;

    if (!isPlantDetected && aiStatus == AiStatus.ok) {
      isLowConfidence = true;
      warnings.add(
        imageQualityNotes ??
            'No plant was clearly detected. Please retake the photo centered on a leaf in good light.',
      );
    }

    if (aiStatus == AiStatus.rateLimited) {
      isLowConfidence = true;
      warnings.add(
        'AI explanation is temporarily rate-limited. Real on-device ML results (if any) are shown below.',
      );
    } else if (aiStatus != AiStatus.ok) {
      isLowConfidence = true;
      warnings.add(
        'AI visual analysis is currently unavailable. No diagnosis was generated.',
      );
    }

    if (mlStatus == MlStatus.lowConfidence ||
        (mlConfidence != null && mlConfidence < mlConfidenceThreshold)) {
      isLowConfidence = true;
      warnings.add(
        'On-device ML confidence is low. Capture a closer, sharper photo of a single leaf for a stronger match.',
      );
    } else if (mlStatus == MlStatus.unavailable && isPlantDetected) {
      isLowConfidence = true;
      warnings.add(
        'On-device ML classification was unavailable for this scan.',
      );
    }

    if (aiStatus == AiStatus.ok &&
        isPlantDetected &&
        aiSpeciesConfidence != null &&
        aiSpeciesConfidence < aiSpeciesConfidenceThreshold) {
      isLowConfidence = true;
      warnings.add(
        'AI species confidence is low. Treat identification as preliminary.',
      );
    }

    final hasConfidentMl =
        mlStatus == MlStatus.ok &&
        mlTopLabel != null &&
        mlConfidence != null &&
        mlConfidence >= mlConfidenceThreshold;
    final hasAiName =
        aiStatus == AiStatus.ok &&
        isPlantDetected &&
        ((aiCommonName != null && aiCommonName.isNotEmpty) ||
            (aiScientificName != null && aiScientificName.isNotEmpty));

    if (hasConfidentMl && hasAiName) {
      final tokenMismatch = !_labelsShareMeaningfulToken(
        mlTopLabel,
        [aiCommonName, aiScientificName],
      );
      if (aiAgreesWithMl == false ||
          (aiAgreesWithMl == null && tokenMismatch)) {
        hasConflict = true;
        isLowConfidence = true;
        final aiLabel = aiCommonName ?? aiScientificName!;
        conflictNote =
            aiDisagreementNote ??
            'On-device ML predicted "$mlTopLabel" '
                '(${(mlConfidence * 100).toStringAsFixed(0)}%), '
                'while Gemini visual analysis suggested "$aiLabel". '
                'Both results are shown separately—retake a clearer photo to verify.';
        warnings.add(conflictNote);
      }
    }

    return ConsistencyEvaluation(
      hasMlAiConflict: hasConflict,
      conflictNote: conflictNote,
      isLowConfidence: isLowConfidence,
      warningMessage: warnings.isEmpty ? null : warnings.join(' '),
    );
  }

  /// Parses stored JSON array of real ML predictions safely.
  static List<MlPredictionDto> decodeMlPredictions(String? jsonStr) {
    if (jsonStr == null || jsonStr.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is! List) return const [];
      final out = <MlPredictionDto>[];
      for (final item in decoded) {
        if (item is Map &&
            item['label'] is String &&
            item['confidence'] is num) {
          out.add(
            MlPredictionDto(
              label: item['label'] as String,
              confidence: (item['confidence'] as num).toDouble().clamp(
                0.0,
                1.0,
              ),
            ),
          );
        }
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  /// Encodes real ML predictions to JSON (returns null when empty).
  static String? encodeMlPredictions(List<MlPredictionDto> predictions) {
    if (predictions.isEmpty) return null;
    return jsonEncode(
      predictions
          .map((p) => {'label': p.label, 'confidence': p.confidence})
          .toList(),
    );
  }

  /// Parses stored JSON array of AI health issues safely.
  static List<HealthIssueDto> decodeIssues(String? jsonStr) {
    if (jsonStr == null || jsonStr.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is! List) return const [];
      final out = <HealthIssueDto>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final name = item['name'];
        final category = item['category'];
        final severity = item['severity'];
        final confidence = item['confidence'];
        final symptoms = item['symptoms'];
        final treatment = item['treatment'];
        if (name is String &&
            category is String &&
            severity is String &&
            confidence is num &&
            symptoms is String &&
            treatment is String) {
          out.add(
            HealthIssueDto(
              name: name,
              category: category,
              severity: severity,
              confidence: confidence.toDouble().clamp(0.0, 1.0),
              symptoms: symptoms,
              treatment: treatment,
            ),
          );
        }
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  /// Encodes structured AI health issues to JSON (returns null when empty).
  static String? encodeIssues(List<HealthIssueDto> issues) {
    if (issues.isEmpty) return null;
    return jsonEncode(
      issues
          .map(
            (i) => {
              'name': i.name,
              'category': i.category,
              'severity': i.severity,
              'confidence': i.confidence,
              'symptoms': i.symptoms,
              'treatment': i.treatment,
            },
          )
          .toList(),
    );
  }

  static bool _labelsShareMeaningfulToken(
    String mlLabel,
    List<String?> aiLabels,
  ) {
    const ignored = {
      'healthy',
      'leaf',
      'leaves',
      'plant',
      'blight',
      'spot',
      'rust',
      'rot',
      'mold',
      'mildew',
      'virus',
      'mosaic',
      'early',
      'late',
      'common',
      'bacterial',
      'fungal',
      'disease',
    };
    final mlTokens = mlLabel
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((t) => t.length >= 3 && !ignored.contains(t))
        .toSet();
    if (mlTokens.isEmpty) return true;

    for (final raw in aiLabels) {
      if (raw == null) continue;
      final aiTokens = raw
          .toLowerCase()
          .split(RegExp(r'[^a-z0-9]+'))
          .where((t) => t.length >= 3 && !ignored.contains(t))
          .toSet();
      if (mlTokens.intersection(aiTokens).isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  static String? _trimOrNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
