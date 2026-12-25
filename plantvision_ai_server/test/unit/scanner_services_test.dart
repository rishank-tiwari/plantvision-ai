import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:plantvision_ai_server/src/ai/gemini_vision_client.dart';
import 'package:plantvision_ai_server/src/ai/plant_analysis_service.dart';
import 'package:plantvision_ai_server/src/generated/protocol.dart';
import 'package:plantvision_ai_server/src/scanner/upload_service.dart';
import 'package:test/test.dart';

Uint8List _fakeJpeg([int size = 64]) {
  final bytes = Uint8List(size);
  bytes[0] = 0xFF;
  bytes[1] = 0xD8;
  bytes[2] = 0xFF;
  bytes[3] = 0xE0;
  return bytes;
}

Uint8List _fakePng([int size = 64]) {
  final bytes = Uint8List(size);
  const sig = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  for (var i = 0; i < sig.length; i++) {
    bytes[i] = sig[i];
  }
  return bytes;
}

Uint8List _fakeWebp([int size = 64]) {
  final bytes = Uint8List(size);
  const riff = [0x52, 0x49, 0x46, 0x46];
  const webp = [0x57, 0x45, 0x42, 0x50];
  for (var i = 0; i < 4; i++) {
    bytes[i] = riff[i];
    bytes[i + 8] = webp[i];
  }
  return bytes;
}

void main() {
  group('UploadService validation', () {
    test('normalizes supported extensions', () {
      expect(UploadService.normalizeExtension('.JPEG'), 'jpg');
      expect(UploadService.normalizeExtension('png'), 'png');
      expect(UploadService.normalizeExtension(' WebP '), 'webp');
    });

    test('rejects unsupported extensions', () {
      expect(
        () => UploadService.normalizeExtension('svg'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            'INVALID_FILE_TYPE',
          ),
        ),
      );
      expect(
        () => UploadService.normalizeExtension('../jpg'),
        throwsA(isA<AppException>()),
      );
    });

    test('detects JPEG, PNG, and WebP magic bytes and rejects non-images', () {
      expect(UploadService.validateImageBytes(_fakeJpeg()), 'image/jpeg');
      expect(UploadService.validateImageBytes(_fakePng()), 'image/png');
      expect(UploadService.validateImageBytes(_fakeWebp()), 'image/webp');

      final spoofed = Uint8List.fromList(
        utf8.encode('<html>not actually a jpeg file at all!</html>'),
      );
      expect(
        () => UploadService.validateImageBytes(spoofed),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'INVALID_IMAGE'),
        ),
      );
    });

    test('rejects empty and oversized images', () {
      expect(
        () => UploadService.validateImageBytes(Uint8List(8)),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'INVALID_IMAGE'),
        ),
      );
      expect(
        () => UploadService.validateImageBytes(
          _fakeJpeg(UploadService.maxFileSizeBytes + 1),
        ),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'IMAGE_TOO_LARGE'),
        ),
      );
    });
  });

  group('GeminiVisionClient', () {
    test(
      'returns unavailable without calling HTTP when apiKey is missing',
      () async {
        var called = false;
        final client = GeminiVisionClient(
          apiKey: '   ',
          httpClient: MockClient((_) async {
            called = true;
            return http.Response('{}', 200);
          }),
        );

        final result = await client.analyzePlantImage(
          imageBytes: _fakeJpeg(),
          mimeType: 'image/jpeg',
          mlStatus: MlStatus.unavailable,
        );

        expect(called, isFalse);
        expect(result.status, AiStatus.unavailable);
        expect(result.errorReason, 'missing_api_key');
      },
    );

    test(
      'sends Interactions API request with gemini-3.8-flash and parses structured JSON',
      () async {
        late http.Request captured;
        final mockPayload = jsonEncode({
          'output_text': jsonEncode({
            'isPlantDetected': true,
            'commonName': 'Tomato',
            'scientificName': 'Solanum lycopersicum',
            'family': 'Solanaceae',
            'speciesConfidence': 0.91,
            'healthScore': 72,
            'healthStatus': 'needsAttention',
            'summary':
                'Mild yellowing and concentric spots visible on lower leaf.',
            'issues': [
              {
                'name': 'Possible early blight',
                'category': 'disease',
                'severity': 'moderate',
                'confidence': 0.74,
                'symptoms': 'Dark concentric rings on leaf surface.',
                'treatment':
                    'Remove affected lower leaves and improve airflow.',
              },
            ],
            'preventionTips':
                'Water soil directly rather than wetting foliage.',
            'careWatering': 'Keep soil evenly moist.',
            'agreesWithMl': true,
          }),
        });

        final client = GeminiVisionClient(
          apiKey: 'test-only-dummy-key',
          httpClient: MockClient((req) async {
            captured = req;
            return http.Response(mockPayload, 200);
          }),
        );

        final result = await client.analyzePlantImage(
          imageBytes: _fakeJpeg(),
          mimeType: 'image/jpeg',
          mlStatus: MlStatus.ok,
          mlModelName: 'plantvillage_mobilenetv3',
          mlPredictions: [
            MlPredictionDto(label: 'Tomato___Early_blight', confidence: 0.84),
          ],
        );

        expect(captured.url.toString(), contains('/v1beta/interactions'));
        expect(captured.headers['x-goog-api-key'], 'test-only-dummy-key');
        final sentBody = jsonDecode(captured.body) as Map<String, dynamic>;
        expect(sentBody['model'], 'gemini-3.8-flash');
        expect((sentBody['generation_config'] as Map)['thinking_level'], 'low');
        expect(
          (sentBody['response_format'] as Map)['mime_type'],
          'application/json',
        );
        expect(sentBody.containsKey('temperature'), isFalse);

        expect(result.status, AiStatus.ok);
        expect(result.commonName, 'Tomato');
        expect(result.healthScore, 72);
        expect(result.healthStatus, HealthStatus.needsAttention);
        expect(result.issues, hasLength(1));
        expect(result.issues.first.category, 'disease');
        expect(result.agreesWithMl, isTrue);
      },
    );

    test(
      'maps HTTP 429 to rateLimited and 401/500 without leaking secrets',
      () async {
        final key = 'super-secret-value-never-leak';
        final client429 = GeminiVisionClient(
          apiKey: key,
          httpClient: MockClient((_) async => http.Response('quota', 429)),
        );
        final r429 = await client429.analyzePlantImage(
          imageBytes: _fakeJpeg(),
          mimeType: 'image/jpeg',
          mlStatus: MlStatus.unavailable,
        );
        expect(r429.status, AiStatus.rateLimited);
        expect(r429.errorReason, isNot(contains(key)));

        final client401 = GeminiVisionClient(
          apiKey: key,
          httpClient: MockClient(
            (_) async => http.Response('bad key $key', 401),
          ),
        );
        final r401 = await client401.analyzePlantImage(
          imageBytes: _fakeJpeg(),
          mimeType: 'image/jpeg',
          mlStatus: MlStatus.unavailable,
        );
        expect(r401.status, AiStatus.unavailable);
        expect(r401.errorReason, 'auth_rejected_401');
        expect(r401.errorReason, isNot(contains(key)));
      },
    );

    test('parses outputs array fallback and rejects malformed JSON', () {
      final nested = jsonEncode({
        'outputs': [
          {
            'type': 'text',
            'text': jsonEncode({
              'isPlantDetected': false,
              'healthStatus': 'unknown',
              'summary': 'No plant visible.',
              'issues': [],
            }),
          },
        ],
      });
      final parsed = GeminiVisionClient.parseInteractionResponse(nested);
      expect(parsed.status, AiStatus.ok);
      expect(parsed.isPlantDetected, isFalse);
      expect(parsed.healthScore, isNull);
      expect(parsed.healthStatus, HealthStatus.unknown);

      final bad = GeminiVisionClient.parseInteractionResponse('not-json');
      expect(bad.status, AiStatus.failed);
    });

    test('parses live Interactions API steps[] model_output envelope', () {
      final liveEnvelope = jsonEncode({
        'id': 'v1_test',
        'status': 'completed',
        'model': 'gemini-3.6-flash',
        'steps': [
          {'type': 'thought', 'signature': 'abc'},
          {
            'type': 'model_output',
            'content': [
              {
                'type': 'text',
                'text': jsonEncode({
                  'isPlantDetected': true,
                  'commonName': 'Raspberry',
                  'scientificName': 'Rubus idaeus',
                  'healthScore': 88,
                  'healthStatus': 'healthy',
                  'summary':
                      'Foliage appears vibrant green with no obvious lesions.',
                  'issues': [],
                }),
              },
            ],
          },
        ],
      });

      final parsed = GeminiVisionClient.parseInteractionResponse(
        liveEnvelope,
        modelName: 'gemini-3.8-flash',
      );
      expect(parsed.status, AiStatus.ok);
      expect(parsed.modelName, 'gemini-3.6-flash');
      expect(parsed.commonName, 'Raspberry');
      expect(parsed.healthScore, 88);
      expect(parsed.healthStatus, HealthStatus.healthy);
    });

    test(
      'falls back to gemini-3.6-flash on HTTP 503 overload and records real model id',
      () async {
        final attemptedModels = <String>[];
        final client = GeminiVisionClient(
          apiKey: 'dummy-test-key',
          httpClient: MockClient((req) async {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            final model = body['model'] as String;
            attemptedModels.add(model);
            if (model == 'gemini-3.8-flash') {
              return http.Response(
                '{"error":{"code":"service_unavailable"}}',
                503,
              );
            }
            return http.Response(
              jsonEncode({
                'model': 'gemini-3.6-flash',
                'steps': [
                  {
                    'type': 'model_output',
                    'content': [
                      {
                        'type': 'text',
                        'text': jsonEncode({
                          'isPlantDetected': true,
                          'commonName': 'Tomato',
                          'healthScore': 80,
                          'healthStatus': 'healthy',
                          'summary':
                              'Independent Gemini observation succeeded.',
                          'issues': [],
                        }),
                      },
                    ],
                  },
                ],
              }),
              200,
            );
          }),
        );

        final result = await client.analyzePlantImage(
          imageBytes: _fakeJpeg(),
          mimeType: 'image/jpeg',
          mlStatus: MlStatus.unavailable,
        );

        expect(attemptedModels, ['gemini-3.8-flash', 'gemini-3.6-flash']);
        expect(result.status, AiStatus.ok);
        expect(result.modelName, 'gemini-3.6-flash');
        expect(result.usedFallbackModel, isTrue);
        expect(result.primaryErrorReason, 'http_error_503');
      },
    );

    test(
      'does not fall back on auth errors (401) or rate limits (429)',
      () async {
        var calls401 = 0;
        final c401 = GeminiVisionClient(
          apiKey: 'dummy-test-key',
          httpClient: MockClient((_) async {
            calls401++;
            return http.Response('unauthorized', 401);
          }),
        );
        await c401.analyzePlantImage(
          imageBytes: _fakeJpeg(),
          mimeType: 'image/jpeg',
          mlStatus: MlStatus.unavailable,
        );
        expect(calls401, 1);

        var calls429 = 0;
        final c429 = GeminiVisionClient(
          apiKey: 'dummy-test-key',
          httpClient: MockClient((_) async {
            calls429++;
            return http.Response('rate limited', 429);
          }),
        );
        final r429 = await c429.analyzePlantImage(
          imageBytes: _fakeJpeg(),
          mimeType: 'image/jpeg',
          mlStatus: MlStatus.unavailable,
        );
        expect(calls429, 1);
        expect(r429.status, AiStatus.rateLimited);
      },
    );
  });

  group('PlantAnalysisService consistency and sanitization', () {
    test('strips phantom ML fields when status is unavailable', () {
      final sanitized = PlantAnalysisService.sanitizeMlInput(
        mlStatus: MlStatus.unavailable,
        mlModelName: 'should_strip',
        mlTopLabel: 'Tomato___healthy',
        mlConfidence: 0.99,
      );
      expect(sanitized.status, MlStatus.unavailable);
      expect(sanitized.topLabel, isNull);
      expect(sanitized.topConfidence, isNull);
      expect(sanitized.predictions, isEmpty);
    });

    test('downgrades low confidence ML below threshold', () {
      final sanitized = PlantAnalysisService.sanitizeMlInput(
        mlStatus: MlStatus.ok,
        mlTopLabel: 'Apple___scab',
        mlConfidence: 0.30,
      );
      expect(sanitized.status, MlStatus.lowConfidence);
    });

    test('rejects invalid ML confidence outside 0..1', () {
      expect(
        () => PlantAnalysisService.sanitizeMlInput(
          mlStatus: MlStatus.ok,
          mlTopLabel: 'Tomato',
          mlConfidence: 1.5,
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            'INVALID_ML_CONFIDENCE',
          ),
        ),
      );
    });

    test('flags ML vs AI conflict when predictions disagree', () {
      final eval = PlantAnalysisService.evaluateConsistency(
        mlStatus: MlStatus.ok,
        mlTopLabel: 'Tomato___Early_blight',
        mlConfidence: 0.86,
        aiStatus: AiStatus.ok,
        isPlantDetected: true,
        aiCommonName: 'Monstera Deliciosa',
        aiScientificName: 'Monstera deliciosa',
        aiSpeciesConfidence: 0.90,
      );
      expect(eval.hasMlAiConflict, isTrue);
      expect(eval.isLowConfidence, isTrue);
      expect(eval.conflictNote, isNotNull);
    });

    test('does not flag conflict when ML and AI share species token', () {
      final eval = PlantAnalysisService.evaluateConsistency(
        mlStatus: MlStatus.ok,
        mlTopLabel: 'Tomato___Early_blight',
        mlConfidence: 0.86,
        aiStatus: AiStatus.ok,
        isPlantDetected: true,
        aiCommonName: 'Tomato',
        aiScientificName: 'Solanum lycopersicum',
        aiSpeciesConfidence: 0.92,
        aiAgreesWithMl: true,
      );
      expect(eval.hasMlAiConflict, isFalse);
      expect(eval.isLowConfidence, isFalse);
    });
  });
}
