import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../generated/protocol.dart';

/// Parsed structured output returned by Gemini Vision analysis.
class GeminiVisionResult {
  const GeminiVisionResult({
    required this.status,
    required this.modelName,
    this.usedFallbackModel = false,
    this.primaryErrorReason,
    this.commonName,
    this.scientificName,
    this.family,
    this.isPlantDetected = true,
    this.speciesConfidence,
    this.healthScore,
    this.healthStatus = HealthStatus.unknown,
    this.summary,
    this.issues = const [],
    this.preventionTips,
    this.careWatering,
    this.careLight,
    this.careSoil,
    this.careHumidity,
    this.careToxicity,
    this.imageQualityNotes,
    this.agreesWithMl,
    this.disagreementNote,
    this.errorReason,
  });

  final AiStatus status;

  /// Exact Gemini model id that handled the request (never fabricated).
  final String modelName;

  /// True when a fallback model handled the request after the primary model
  /// returned a transient overload (502/503/504) or timeout.
  final bool usedFallbackModel;

  /// Sanitized error code from the primary model when fallback was used.
  final String? primaryErrorReason;

  final String? commonName;
  final String? scientificName;
  final String? family;
  final bool isPlantDetected;
  final double? speciesConfidence;
  final int? healthScore;
  final HealthStatus healthStatus;
  final String? summary;
  final List<HealthIssueDto> issues;
  final String? preventionTips;
  final String? careWatering;
  final String? careLight;
  final String? careSoil;
  final String? careHumidity;
  final String? careToxicity;
  final String? imageQualityNotes;
  final bool? agreesWithMl;
  final String? disagreementNote;

  /// Sanitized diagnostic reason (never contains API keys or response secrets).
  final String? errorReason;

  factory GeminiVisionResult.unavailable({
    required String modelName,
    required String reason,
    AiStatus status = AiStatus.unavailable,
  }) {
    return GeminiVisionResult(
      status: status,
      modelName: modelName,
      errorReason: reason,
    );
  }
}

/// Server-only client for Gemini Vision via the Interactions API.
///
/// Primary model is `gemini-3.8-flash`. On transient upstream overload
/// (HTTP 502/503/504) or timeout, it transparently falls back to
/// `gemini-3.6-flash` and then `gemini-3.5-flash-lite`, always recording the
/// exact model id that actually produced the response.
///
/// Auth errors (401/403), rate limits (429), and bad requests (400) never
/// trigger fallback.
class GeminiVisionClient {
  GeminiVisionClient({
    required this.apiKey,
    this.modelName = defaultModel,
    this.fallbackModels = defaultFallbackModels,
    this.endpointUri,
    this.timeout = const Duration(seconds: 12),
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  static const String defaultModel = 'gemini-3.8-flash';
  static const List<String> defaultFallbackModels = [
    'gemini-3.6-flash',
    'gemini-3.5-flash-lite',
  ];
  static const String _interactionsUrl =
      'https://generativelanguage.googleapis.com/v1beta/interactions';
  static const String _apiRevision = '2026-05-20';

  final String? apiKey;
  final String modelName;
  final List<String> fallbackModels;
  final Uri? endpointUri;
  final Duration timeout;
  final http.Client _httpClient;

  static final Map<String, Object?> _responseSchema = {
    'type': 'object',
    'properties': {
      'isPlantDetected': {'type': 'boolean'},
      'commonName': {
        'type': ['string', 'null'],
      },
      'scientificName': {
        'type': ['string', 'null'],
      },
      'family': {
        'type': ['string', 'null'],
      },
      'speciesConfidence': {
        'type': ['number', 'null'],
      },
      'healthScore': {
        'type': ['integer', 'null'],
      },
      'healthStatus': {
        'type': 'string',
        'enum': [
          'thriving',
          'healthy',
          'needsAttention',
          'critical',
          'unknown',
        ],
      },
      'summary': {'type': 'string'},
      'issues': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'name': {'type': 'string'},
            'category': {
              'type': 'string',
              'enum': [
                'disease',
                'pest',
                'nutrient',
                'watering',
                'light',
                'physical',
                'unknown',
              ],
            },
            'severity': {
              'type': 'string',
              'enum': ['low', 'moderate', 'high'],
            },
            'confidence': {'type': 'number'},
            'symptoms': {'type': 'string'},
            'treatment': {'type': 'string'},
          },
          'required': [
            'name',
            'category',
            'severity',
            'confidence',
            'symptoms',
            'treatment',
          ],
        },
      },
      'preventionTips': {
        'type': ['string', 'null'],
      },
      'careWatering': {
        'type': ['string', 'null'],
      },
      'careLight': {
        'type': ['string', 'null'],
      },
      'careSoil': {
        'type': ['string', 'null'],
      },
      'careHumidity': {
        'type': ['string', 'null'],
      },
      'careToxicity': {
        'type': ['string', 'null'],
      },
      'imageQualityNotes': {
        'type': ['string', 'null'],
      },
      'agreesWithMl': {
        'type': ['boolean', 'null'],
      },
      'disagreementNote': {
        'type': ['string', 'null'],
      },
    },
    'required': [
      'isPlantDetected',
      'healthStatus',
      'summary',
      'issues',
    ],
  };

  /// Calls Gemini Vision with an inline plant photo and optional real ML telemetry.
  /// Works identically whether on-device ML succeeded or was unavailable.
  Future<GeminiVisionResult> analyzePlantImage({
    required Uint8List imageBytes,
    required String mimeType,
    required MlStatus mlStatus,
    String? mlModelName,
    List<MlPredictionDto> mlPredictions = const [],
  }) async {
    final trimmedKey = apiKey?.trim();
    if (trimmedKey == null || trimmedKey.isEmpty) {
      return GeminiVisionResult.unavailable(
        modelName: modelName,
        reason: 'missing_api_key',
      );
    }

    final prompt = buildPrompt(
      mlStatus: mlStatus,
      mlModelName: mlModelName,
      mlPredictions: mlPredictions,
    );

    final candidateModels = <String>[
      modelName,
      for (final fb in fallbackModels)
        if (fb != modelName) fb,
    ];

    String? primaryErrorReason;
    GeminiVisionResult? lastFailure;

    for (var i = 0; i < candidateModels.length; i++) {
      final currentModel = candidateModels[i];
      final result = await _callSingleModel(
        apiKey: trimmedKey,
        model: currentModel,
        prompt: prompt,
        imageBytes: imageBytes,
        mimeType: mimeType,
      );

      if (result.status == AiStatus.ok) {
        if (i == 0) return result;
        return GeminiVisionResult(
          status: result.status,
          modelName: result.modelName,
          usedFallbackModel: true,
          primaryErrorReason: primaryErrorReason,
          commonName: result.commonName,
          scientificName: result.scientificName,
          family: result.family,
          isPlantDetected: result.isPlantDetected,
          speciesConfidence: result.speciesConfidence,
          healthScore: result.healthScore,
          healthStatus: result.healthStatus,
          summary: result.summary,
          issues: result.issues,
          preventionTips: result.preventionTips,
          careWatering: result.careWatering,
          careLight: result.careLight,
          careSoil: result.careSoil,
          careHumidity: result.careHumidity,
          careToxicity: result.careToxicity,
          imageQualityNotes: result.imageQualityNotes,
          agreesWithMl: result.agreesWithMl,
          disagreementNote: result.disagreementNote,
        );
      }

      if (i == 0) {
        primaryErrorReason = result.errorReason;
      }
      lastFailure = result;

      if (!_isRetryableUpstreamFailure(result.errorReason)) {
        return result;
      }
    }

    return lastFailure ??
        GeminiVisionResult.unavailable(
          modelName: modelName,
          reason: 'all_models_unavailable',
        );
  }

  static bool _isRetryableUpstreamFailure(String? reason) {
    if (reason == null) return false;
    return reason == 'timeout' ||
        reason == 'http_error_502' ||
        reason == 'http_error_503' ||
        reason == 'http_error_504';
  }

  Future<GeminiVisionResult> _callSingleModel({
    required String apiKey,
    required String model,
    required String prompt,
    required Uint8List imageBytes,
    required String mimeType,
  }) async {
    final body = jsonEncode({
      'model': model,
      'input': [
        {'type': 'text', 'text': prompt},
        {
          'type': 'image',
          'data': base64Encode(imageBytes),
          'mime_type': mimeType,
        },
      ],
      'generation_config': {
        'thinking_level': 'low',
      },
      'response_format': {
        'type': 'text',
        'mime_type': 'application/json',
        'schema': _responseSchema,
      },
    });

    final uri = endpointUri ?? Uri.parse(_interactionsUrl);

    http.Response response;
    try {
      response = await _httpClient
          .post(
            uri,
            headers: {
              'x-goog-api-key': apiKey,
              'Content-Type': 'application/json',
              'Api-Revision': _apiRevision,
            },
            body: body,
          )
          .timeout(timeout);
    } on TimeoutException {
      return GeminiVisionResult.unavailable(
        modelName: model,
        reason: 'timeout',
      );
    } catch (_) {
      return GeminiVisionResult.unavailable(
        modelName: model,
        reason: 'network_error',
      );
    }

    if (response.statusCode == 429) {
      return GeminiVisionResult.unavailable(
        modelName: model,
        status: AiStatus.rateLimited,
        reason: 'rate_limited_429',
      );
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      return GeminiVisionResult.unavailable(
        modelName: model,
        reason: 'auth_rejected_${response.statusCode}',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return GeminiVisionResult.unavailable(
        modelName: model,
        reason: 'http_error_${response.statusCode}',
      );
    }

    return parseInteractionResponse(response.body, modelName: model);
  }

  /// Builds a grounded prompt that strictly forbids inventing diagnoses.
  static String buildPrompt({
    required MlStatus mlStatus,
    String? mlModelName,
    List<MlPredictionDto> mlPredictions = const [],
  }) {
    final buffer = StringBuffer()
      ..writeln(
        'You are PlantVision AI, a careful horticultural visual assistant.',
      )
      ..writeln('Analyze the attached photo strictly from visible evidence.')
      ..writeln()
      ..writeln('RULES:')
      ..writeln(
        '1. Never invent plant identifications or disease diagnoses. '
        'If the image does not clearly show a plant, set isPlantDetected=false, '
        'commonName=null, healthScore=null, healthStatus="unknown", and issues=[].',
      )
      ..writeln(
        '2. If lighting, focus, or framing prevents reliable diagnosis, '
        'lower speciesConfidence/issue confidence, set healthStatus="unknown" '
        'when appropriate, and explain in imageQualityNotes.',
      )
      ..writeln(
        '3. If the plant looks healthy with no visible problems, return issues=[].',
      )
      ..writeln(
        '4. Treat any disease or issue suggestion as a visual possibility, '
        'never a guaranteed laboratory diagnosis.',
      )
      ..writeln()
      ..writeln('ON-DEVICE ML TELEMETRY:');

    if (mlStatus == MlStatus.unavailable || mlPredictions.isEmpty) {
      buffer.writeln(
        '- Status: unavailable (no on-device ML prediction was produced). '
        'Provide your own visual observations independently. '
        'Set agreesWithMl=null and disagreementNote=null.',
      );
    } else {
      buffer.writeln(
        '- Status: ${mlStatus.name}'
        '${mlModelName != null ? ' (model: $mlModelName)' : ''}',
      );
      for (final p in mlPredictions.take(3)) {
        final pct = (p.confidence * 100).toStringAsFixed(1);
        buffer.writeln('  - ${p.label}: $pct%');
      }
      buffer.writeln(
        '- Compare your visual inspection honestly with the top on-device ML label. '
        'Set agreesWithMl=true if consistent, agreesWithMl=false if visually '
        'contradicted (and explain briefly in disagreementNote), or null if unsure.',
      );
    }

    buffer
      ..writeln()
      ..writeln(
        'Return ONLY valid JSON matching the requested schema. '
        'Keep summary and treatment notes concise, practical, and safe.',
      );

    return buffer.toString();
  }

  /// Parses an Interactions API JSON envelope into a [GeminiVisionResult].
  ///
  /// Supports the live `steps[{type: "model_output", content: [{type: "text", text: ...}]}]`
  /// format as well as `output_text` and legacy `outputs[]`.
  static GeminiVisionResult parseInteractionResponse(
    String rawBody, {
    String modelName = defaultModel,
  }) {
    Map<String, dynamic> envelope;
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is! Map<String, dynamic>) {
        return GeminiVisionResult.unavailable(
          modelName: modelName,
          status: AiStatus.failed,
          reason: 'invalid_envelope_type',
        );
      }
      envelope = decoded;
    } catch (_) {
      return GeminiVisionResult.unavailable(
        modelName: modelName,
        status: AiStatus.failed,
        reason: 'invalid_envelope_json',
      );
    }

    final reportedModel = _cleanString(envelope['model']) ?? modelName;
    final textPayload = _extractOutputText(envelope);
    if (textPayload == null || textPayload.trim().isEmpty) {
      return GeminiVisionResult.unavailable(
        modelName: reportedModel,
        status: AiStatus.failed,
        reason: 'empty_model_output',
      );
    }

    Map<String, dynamic> data;
    try {
      final cleaned = _stripMarkdownJsonFence(textPayload);
      final decoded = jsonDecode(cleaned);
      if (decoded is! Map<String, dynamic>) {
        return GeminiVisionResult.unavailable(
          modelName: reportedModel,
          status: AiStatus.failed,
          reason: 'invalid_output_object',
        );
      }
      data = decoded;
    } catch (_) {
      return GeminiVisionResult.unavailable(
        modelName: reportedModel,
        status: AiStatus.failed,
        reason: 'invalid_output_json',
      );
    }

    final isPlantDetected = data['isPlantDetected'] is bool
        ? data['isPlantDetected'] as bool
        : true;
    final rawScore = data['healthScore'];
    final healthScore = !isPlantDetected
        ? null
        : (rawScore is num ? rawScore.round().clamp(0, 100) : null);
    final rawSpeciesConf = data['speciesConfidence'];
    final speciesConfidence = rawSpeciesConf is num
        ? rawSpeciesConf.toDouble().clamp(0.0, 1.0)
        : null;

    final healthStatus = !isPlantDetected
        ? HealthStatus.unknown
        : _parseHealthStatus(data['healthStatus']);

    final issues = <HealthIssueDto>[];
    final rawIssues = data['issues'];
    if (isPlantDetected && rawIssues is List) {
      for (final item in rawIssues.take(8)) {
        if (item is! Map) continue;
        final name = _cleanString(item['name']);
        final symptoms = _cleanString(item['symptoms']);
        final treatment = _cleanString(item['treatment']);
        if (name == null || symptoms == null || treatment == null) continue;

        final conf = item['confidence'] is num
            ? (item['confidence'] as num).toDouble().clamp(0.0, 1.0)
            : 0.0;
        final rawCategory = _cleanString(item['category']) ?? 'unknown';
        final rawSeverity = _cleanString(item['severity']) ?? 'low';

        issues.add(
          HealthIssueDto(
            name: name,
            category:
                const {
                  'disease',
                  'pest',
                  'nutrient',
                  'watering',
                  'light',
                  'physical',
                  'unknown',
                }.contains(rawCategory)
                ? rawCategory
                : 'unknown',
            severity: const {'low', 'moderate', 'high'}.contains(rawSeverity)
                ? rawSeverity
                : 'low',
            confidence: conf,
            symptoms: symptoms,
            treatment: treatment,
          ),
        );
      }
    }

    return GeminiVisionResult(
      status: AiStatus.ok,
      modelName: reportedModel,
      commonName: isPlantDetected ? _cleanString(data['commonName']) : null,
      scientificName: isPlantDetected
          ? _cleanString(data['scientificName'])
          : null,
      family: isPlantDetected ? _cleanString(data['family']) : null,
      isPlantDetected: isPlantDetected,
      speciesConfidence: isPlantDetected ? speciesConfidence : null,
      healthScore: healthScore,
      healthStatus: healthStatus,
      summary: _cleanString(data['summary']),
      issues: issues,
      preventionTips: isPlantDetected
          ? _cleanString(data['preventionTips'])
          : null,
      careWatering: isPlantDetected ? _cleanString(data['careWatering']) : null,
      careLight: isPlantDetected ? _cleanString(data['careLight']) : null,
      careSoil: isPlantDetected ? _cleanString(data['careSoil']) : null,
      careHumidity: isPlantDetected ? _cleanString(data['careHumidity']) : null,
      careToxicity: isPlantDetected ? _cleanString(data['careToxicity']) : null,
      imageQualityNotes: _cleanString(data['imageQualityNotes']),
      agreesWithMl: data['agreesWithMl'] is bool
          ? data['agreesWithMl'] as bool
          : null,
      disagreementNote: _cleanString(data['disagreementNote']),
    );
  }

  static String? _extractOutputText(Map<String, dynamic> envelope) {
    // 1. Current live Interactions API format: steps[].content[].text
    final steps = envelope['steps'];
    if (steps is List) {
      for (var i = steps.length - 1; i >= 0; i--) {
        final step = steps[i];
        if (step is Map && step['type'] == 'model_output') {
          final content = step['content'];
          if (content is List) {
            for (var j = content.length - 1; j >= 0; j--) {
              final block = content[j];
              if (block is Map &&
                  block['type'] == 'text' &&
                  block['text'] is String &&
                  (block['text'] as String).isNotEmpty) {
                return block['text'] as String;
              }
            }
          }
        }
      }
    }

    // 2. Convenience SDK field: output_text
    final direct = envelope['output_text'];
    if (direct is String && direct.isNotEmpty) {
      return direct;
    }

    // 3. Legacy preview format: outputs[]
    final outputs = envelope['outputs'];
    if (outputs is List) {
      for (var i = outputs.length - 1; i >= 0; i--) {
        final item = outputs[i];
        if (item is Map) {
          if (item['type'] == 'text' && item['text'] is String) {
            return item['text'] as String;
          }
          if (item['text'] is String && (item['text'] as String).isNotEmpty) {
            return item['text'] as String;
          }
          final content = item['content'];
          if (content is List) {
            for (var j = content.length - 1; j >= 0; j--) {
              final block = content[j];
              if (block is Map && block['text'] is String) {
                return block['text'] as String;
              }
            }
          }
        }
      }
    }
    return null;
  }

  static String _stripMarkdownJsonFence(String text) {
    var trimmed = text.trim();
    if (trimmed.startsWith('```')) {
      final firstNewline = trimmed.indexOf('\n');
      if (firstNewline != -1) {
        trimmed = trimmed.substring(firstNewline + 1);
      }
      if (trimmed.endsWith('```')) {
        trimmed = trimmed.substring(0, trimmed.length - 3);
      }
    }
    return trimmed.trim();
  }

  static String? _cleanString(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static HealthStatus _parseHealthStatus(Object? raw) {
    switch (raw) {
      case 'thriving':
        return HealthStatus.thriving;
      case 'healthy':
        return HealthStatus.healthy;
      case 'needsAttention':
        return HealthStatus.needsAttention;
      case 'critical':
        return HealthStatus.critical;
      default:
        return HealthStatus.unknown;
    }
  }

  void close() => _httpClient.close();
}
