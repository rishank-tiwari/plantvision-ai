import 'dart:typed_data';

import 'package:plantvision_ai_client/plantvision_ai_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/services/plant_ml_service.dart';

/// Connects the Flutter scanner workflow to the Serverpod 4 `ScannerEndpoint`
/// and Serverpod File Storage (`FileUploader`).
///
/// All Gemini API keys remain strictly on the server.
class ScannerRepository {
  ScannerRepository(this._client);

  final Client _client;

  /// Uploads preprocessed JPEG bytes via a server-issued signed upload ticket
  /// and triggers Gemini 3.8 Flash analysis grounded with real ML telemetry.
  Future<ScanResultDto> uploadAndAnalyze({
    required Uint8List jpegBytes,
    required PlantMlResult mlResult,
    int? plantId,
    void Function(String stage)? onStage,
  }) async {
    onStage?.call('uploading');
    final ticket = await _client.scanner.createScanUpload(
      'jpg',
      plantId: plantId,
    );

    final scanId = ticket.scanId;
    if (scanId == null) {
      throw AppException(
        code: 'UPLOAD_INIT_FAILED',
        message: 'Server did not return a scan id.',
      );
    }

    final uploader = FileUploader(ticket.uploadDescription);
    final uploaded = await uploader.uploadByteData(
      ByteData.sublistView(jpegBytes),
    );
    if (!uploaded) {
      throw AppException(
        code: 'UPLOAD_FAILED',
        message:
            'Failed to upload photo to Serverpod storage. Please try again.',
      );
    }

    onStage?.call('analyzingAi');
    return _client.scanner.analyzeScan(
      scanId,
      mlStatus: mlResult.status,
      mlModelName: mlResult.status == MlStatus.unavailable
          ? null
          : mlResult.modelName,
      mlModelVersion: mlResult.status == MlStatus.unavailable
          ? null
          : mlResult.modelVersion,
      mlTopLabel: mlResult.topLabel,
      mlConfidence: mlResult.topConfidence,
      mlTopPredictions: mlResult.topPredictions.isEmpty
          ? null
          : mlResult.topPredictions,
    );
  }

  /// Retries AI analysis on an already-uploaded `scanId` without re-uploading.
  Future<ScanResultDto> retryAnalyze({
    required int scanId,
    required PlantMlResult mlResult,
  }) {
    return _client.scanner.analyzeScan(
      scanId,
      mlStatus: mlResult.status,
      mlModelName: mlResult.status == MlStatus.unavailable
          ? null
          : mlResult.modelName,
      mlModelVersion: mlResult.status == MlStatus.unavailable
          ? null
          : mlResult.modelVersion,
      mlTopLabel: mlResult.topLabel,
      mlConfidence: mlResult.topConfidence,
      mlTopPredictions: mlResult.topPredictions.isEmpty
          ? null
          : mlResult.topPredictions,
    );
  }

  /// Loads the signed-in user's recent scans.
  Future<List<ScanResultDto>> fetchRecentScans({int limit = 10}) {
    return _client.scanner.getScanHistory(limit: limit, offset: 0);
  }

  /// Helper exposing whether the user currently has an active Serverpod session.
  bool get isAuthenticated {
    try {
      return _client.auth.isAuthenticated;
    } catch (_) {
      return false;
    }
  }

  /// Convenience factory using the app's initialized global client.
  factory ScannerRepository.global() => ScannerRepository(client);
}
