import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../ai/gemini_vision_client.dart';
import '../ai/plant_analysis_service.dart';
import '../generated/protocol.dart';
import 'upload_service.dart';

/// Authenticated endpoint powering PlantVision AI's scanner flow:
/// 1. Issue signed Serverpod File Storage upload ticket (`createScanUpload`).
/// 2. Verify upload, validate image magic bytes, run Gemini 3.8 Flash vision
///    analysis with real on-device ML telemetry, and persist (`analyzeScan`).
/// 3. Read/delete user-owned scan history.
class ScannerEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Creates a pending [PlantScan] row and issues a signed upload ticket
  /// scoped strictly to the authenticated user's private storage path.
  Future<UploadTicket> createScanUpload(
    Session session,
    String fileExtension, {
    int? plantId,
  }) async {
    final authUserId = _requireAuthUserId(session);

    if (plantId != null) {
      final plant = await Plant.db.findById(session, plantId);
      if (plant == null || plant.authUserId != authUserId) {
        throw AppException(
          code: 'NOT_FOUND',
          message: 'The selected plant could not be found.',
        );
      }
    }

    final path = UploadService.buildPrivateScanPath(authUserId, fileExtension);
    final uploadDescription =
        await UploadService.createPrivateUploadDescription(
          session,
          path,
        );

    final now = DateTime.now().toUtc();
    final scan = await PlantScan.db.insertRow(
      session,
      PlantScan(
        authUserId: authUserId,
        plantId: plantId,
        imageStorageId: UploadService.privateStorageId,
        imagePath: path,
        status: ScanStatus.pendingUpload,
        createdAt: now,
        updatedAt: now,
      ),
    );

    return UploadTicket(
      scanId: scan.id,
      uploadDescription: uploadDescription,
      storageId: UploadService.privateStorageId,
      path: path,
      maxFileSizeBytes: UploadService.maxFileSizeBytes,
      allowedMimeTypes: UploadService.allowedMimeTypesHeader,
    );
  }

  /// Verifies the uploaded image, validates its binary content, runs server-side
  /// Gemini 3.8 Flash vision analysis grounded with real on-device ML outputs,
  /// and persists separated ML and AI fields.
  Future<ScanResultDto> analyzeScan(
    Session session,
    int scanId, {
    required MlStatus mlStatus,
    String? mlModelName,
    String? mlModelVersion,
    String? mlTopLabel,
    double? mlConfidence,
    List<MlPredictionDto>? mlTopPredictions,
  }) async {
    final authUserId = _requireAuthUserId(session);
    final scan = await PlantScan.db.findById(session, scanId);
    if (scan == null || scan.authUserId != authUserId) {
      throw AppException(
        code: 'NOT_FOUND',
        message: 'Scan not found.',
      );
    }

    if (scan.status == ScanStatus.analyzing) {
      throw AppException(
        code: 'SCAN_IN_PROGRESS',
        message: 'This scan is already being analyzed.',
      );
    }

    final sanitizedMl = PlantAnalysisService.sanitizeMlInput(
      mlStatus: mlStatus,
      mlModelName: mlModelName,
      mlModelVersion: mlModelVersion,
      mlTopLabel: mlTopLabel,
      mlConfidence: mlConfidence,
      mlTopPredictions: mlTopPredictions,
    );

    var workingScan = await PlantScan.db.updateRow(
      session,
      scan.copyWith(
        status: ScanStatus.analyzing,
        updatedAt: DateTime.now().toUtc(),
      ),
    );

    final bytes = await _verifyAndValidateOrFail(session, workingScan);
    final mimeType = UploadService.detectImageMimeType(bytes)!;

    final geminiClient = GeminiVisionClient(
      apiKey: session.passwords['geminiApiKey'],
    );
    GeminiVisionResult aiResult;
    try {
      aiResult = await PlantAnalysisService.runVisionAnalysis(
        client: geminiClient,
        imageBytes: bytes,
        mimeType: mimeType,
        mlStatus: sanitizedMl.status,
        mlModelName: sanitizedMl.modelName,
        mlPredictions: sanitizedMl.predictions,
      );
    } finally {
      geminiClient.close();
    }

    if (aiResult.status != AiStatus.ok) {
      session.log(
        'Gemini Vision (${aiResult.modelName}) returned status=${aiResult.status.name} '
        'reason=${aiResult.errorReason ?? 'unknown'} for scanId=$scanId',
        level: LogLevel.warning,
      );
    } else if (aiResult.usedFallbackModel) {
      session.log(
        'Gemini Vision primary failed (${aiResult.primaryErrorReason}); '
        'used fallback model=${aiResult.modelName} for scanId=$scanId',
        level: LogLevel.info,
      );
    }

    final now = DateTime.now().toUtc();
    workingScan = workingScan.copyWith(
      mlStatus: sanitizedMl.status,
      mlModelName: sanitizedMl.modelName,
      mlModelVersion: sanitizedMl.modelVersion,
      mlTopLabel: sanitizedMl.topLabel,
      mlConfidence: sanitizedMl.topConfidence,
      mlTopPredictionsJson: PlantAnalysisService.encodeMlPredictions(
        sanitizedMl.predictions,
      ),
      aiStatus: aiResult.status,
      aiModelName: aiResult.modelName,
      commonName: aiResult.commonName,
      scientificName: aiResult.scientificName,
      family: aiResult.family,
      isPlantDetected: aiResult.isPlantDetected,
      healthScore: aiResult.healthScore,
      healthStatus: aiResult.healthStatus,
      aiSummary: aiResult.summary,
      detectedIssuesJson: PlantAnalysisService.encodeIssues(aiResult.issues),
      preventionTips: aiResult.preventionTips,
      careWatering: aiResult.careWatering,
      careLight: aiResult.careLight,
      careSoil: aiResult.careSoil,
      careHumidity: aiResult.careHumidity,
      careToxicity: aiResult.careToxicity,
      imageQualityNotes: aiResult.imageQualityNotes,
      status: ScanStatus.completed,
      updatedAt: now,
    );

    final updated = await session.db.transaction((tx) async {
      final savedScan = await PlantScan.db.updateRow(
        session,
        workingScan,
        transaction: tx,
      );

      final linkedPlantId = savedScan.plantId;
      if (linkedPlantId != null &&
          savedScan.isPlantDetected &&
          savedScan.healthScore != null) {
        final plant = await Plant.db.findById(
          session,
          linkedPlantId,
          transaction: tx,
        );
        if (plant != null && plant.authUserId == authUserId) {
          await Plant.db.updateRow(
            session,
            plant.copyWith(
              latestHealthScore: savedScan.healthScore,
              latestHealthStatus: savedScan.healthStatus,
              coverImageStorageId: plant.coverImagePath == null
                  ? savedScan.imageStorageId
                  : plant.coverImageStorageId,
              coverImagePath: plant.coverImagePath ?? savedScan.imagePath,
              updatedAt: now,
            ),
            transaction: tx,
          );
        }
      }
      return savedScan;
    });

    final imageUrl = await UploadService.tryGetTemporaryImageUrl(
      session,
      updated.imageStorageId,
      updated.imagePath,
    );
    final consistency = PlantAnalysisService.evaluateConsistency(
      mlStatus: updated.mlStatus,
      mlTopLabel: updated.mlTopLabel,
      mlConfidence: updated.mlConfidence,
      aiStatus: updated.aiStatus,
      isPlantDetected: updated.isPlantDetected,
      aiCommonName: updated.commonName,
      aiScientificName: updated.scientificName,
      aiSpeciesConfidence: aiResult.speciesConfidence,
      aiAgreesWithMl: aiResult.agreesWithMl,
      aiDisagreementNote: aiResult.disagreementNote,
      imageQualityNotes: updated.imageQualityNotes,
    );

    return ScanResultDto(
      scan: updated,
      imageUrl: imageUrl,
      mlPredictions: sanitizedMl.predictions,
      issues: aiResult.issues,
      hasMlAiConflict: consistency.hasMlAiConflict,
      conflictNote: consistency.conflictNote,
      isLowConfidence: consistency.isLowConfidence,
      warningMessage: consistency.warningMessage,
    );
  }

  /// Returns paginated scan history belonging strictly to the current user.
  Future<List<ScanResultDto>> getScanHistory(
    Session session, {
    int limit = 20,
    int offset = 0,
  }) async {
    final authUserId = _requireAuthUserId(session);
    final safeLimit = limit.clamp(1, 50);
    final safeOffset = offset < 0 ? 0 : offset;

    final scans = await PlantScan.db.find(
      session,
      where: (t) => t.authUserId.equals(authUserId),
      orderBy: (t) => t.createdAt.desc(),
      limit: safeLimit,
      offset: safeOffset,
    );

    final results = <ScanResultDto>[];
    for (final scan in scans) {
      results.add(await _toDto(session, scan));
    }
    return results;
  }

  /// Returns a single user-owned scan with resolved temporary image URL.
  Future<ScanResultDto> getScanDetail(Session session, int scanId) async {
    final authUserId = _requireAuthUserId(session);
    final scan = await PlantScan.db.findById(session, scanId);
    if (scan == null || scan.authUserId != authUserId) {
      throw AppException(
        code: 'NOT_FOUND',
        message: 'Scan not found.',
      );
    }
    return _toDto(session, scan);
  }

  /// Deletes a user-owned scan record and cleans up its private image file.
  Future<void> deleteScan(Session session, int scanId) async {
    final authUserId = _requireAuthUserId(session);
    final scan = await PlantScan.db.findById(session, scanId);
    if (scan == null || scan.authUserId != authUserId) {
      throw AppException(
        code: 'NOT_FOUND',
        message: 'Scan not found.',
      );
    }

    await PlantScan.db.deleteRow(session, scan);
    await UploadService.tryDeleteFile(
      session,
      scan.imageStorageId,
      scan.imagePath,
    );
  }

  Future<ScanResultDto> _toDto(Session session, PlantScan scan) async {
    final imageUrl = await UploadService.tryGetTemporaryImageUrl(
      session,
      scan.imageStorageId,
      scan.imagePath,
    );
    final mlPredictions = PlantAnalysisService.decodeMlPredictions(
      scan.mlTopPredictionsJson,
    );
    final issues = PlantAnalysisService.decodeIssues(scan.detectedIssuesJson);
    final consistency = PlantAnalysisService.evaluateConsistency(
      mlStatus: scan.mlStatus,
      mlTopLabel: scan.mlTopLabel,
      mlConfidence: scan.mlConfidence,
      aiStatus: scan.aiStatus,
      isPlantDetected: scan.isPlantDetected,
      aiCommonName: scan.commonName,
      aiScientificName: scan.scientificName,
      imageQualityNotes: scan.imageQualityNotes,
    );

    return ScanResultDto(
      scan: scan,
      imageUrl: imageUrl,
      mlPredictions: mlPredictions,
      issues: issues,
      hasMlAiConflict: consistency.hasMlAiConflict,
      conflictNote: consistency.conflictNote,
      isLowConfidence: consistency.isLowConfidence,
      warningMessage: consistency.warningMessage,
    );
  }

  Future<Uint8List> _verifyAndValidateOrFail(
    Session session,
    PlantScan scan,
  ) async {
    try {
      final bytes = await UploadService.verifyAndReadPrivateImage(
        session,
        scan.imagePath,
      );
      UploadService.validateImageBytes(bytes);
      return bytes;
    } on AppException catch (e) {
      await PlantScan.db.updateRow(
        session,
        scan.copyWith(
          status: ScanStatus.failed,
          imageQualityNotes: e.message,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      if (e.code == 'INVALID_IMAGE' || e.code == 'IMAGE_TOO_LARGE') {
        await UploadService.tryDeleteFile(
          session,
          scan.imageStorageId,
          scan.imagePath,
        );
      }
      rethrow;
    }
  }

  UuidValue _requireAuthUserId(Session session) {
    final authUserId = session.authenticated?.authUserId;
    if (authUserId == null) {
      throw AppException(
        code: 'UNAUTHENTICATED',
        message: 'Please sign in to scan plants.',
      );
    }
    return authUserId;
  }
}
