import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

import '../../core/services/camera_picker_service.dart';
import '../../core/services/image_preprocessor.dart';
import '../../core/services/offline_disease_report_service.dart';
import '../../core/services/plant_ml_service.dart';
import 'offline_scan_history_store.dart';
import 'scanner_repository.dart';

/// Current stage of the offline-first plant scanning pipeline.
enum ScanPipelineStage {
  idle,
  picking,
  preprocessing,
  runningMl,
  generatingReport,
  savingLocal,
  readyLocal,
  uploading,
  analyzingAi,
  completed,
  error,
}

class ScannerState {
  const ScannerState({
    this.stage = ScanPipelineStage.idle,
    this.previewBytes,
    this.uploadJpegBytes,
    this.qualityReport,
    this.mlResult,
    this.offlineReport,
    this.savedRecord,
    this.serverResult,
    this.errorMessage,
    this.requiresSignIn = false,
  });

  final ScanPipelineStage stage;
  final Uint8List? previewBytes;
  final Uint8List? uploadJpegBytes;
  final ImageQualityReport? qualityReport;
  final PlantMlResult? mlResult;
  final OfflineDiseaseReport? offlineReport;
  final OfflineScanRecord? savedRecord;
  final ScanResultDto? serverResult;
  final String? errorMessage;
  final bool requiresSignIn;

  bool get isBusy =>
      stage == ScanPipelineStage.picking ||
      stage == ScanPipelineStage.preprocessing ||
      stage == ScanPipelineStage.runningMl ||
      stage == ScanPipelineStage.generatingReport ||
      stage == ScanPipelineStage.savingLocal ||
      stage == ScanPipelineStage.uploading ||
      stage == ScanPipelineStage.analyzingAi;

  String get stageLabel {
    switch (stage) {
      case ScanPipelineStage.picking:
        return 'Opening camera/gallery...';
      case ScanPipelineStage.preprocessing:
        return 'Checking image quality & resizing...';
      case ScanPipelineStage.runningMl:
        return 'Running on-device PlantVision ML model...';
      case ScanPipelineStage.generatingReport:
        return 'Generating offline plant disease report...';
      case ScanPipelineStage.savingLocal:
        return 'Saving report to local history...';
      case ScanPipelineStage.uploading:
        return 'Uploading photo (optional online check)...';
      case ScanPipelineStage.analyzingAi:
        return 'Running optional cloud analysis...';
      default:
        return '';
    }
  }
}

final cameraPickerServiceProvider = Provider<CameraPickerService>(
  (ref) => CameraPickerService(),
);

final plantMlServiceProvider = Provider<PlantMLService>((ref) {
  final service = PlantMLService();
  ref.onDispose(service.dispose);
  return service;
});

final offlineReportServiceProvider = Provider<OfflineDiseaseReportService>(
  (ref) => OfflineDiseaseReportService(),
);

final scannerRepositoryProvider = Provider<ScannerRepository>(
  (ref) => ScannerRepository.global(),
);

final scannerControllerProvider =
    NotifierProvider<ScannerController, ScannerState>(ScannerController.new);

class ScannerController extends Notifier<ScannerState> {
  @override
  ScannerState build() => const ScannerState();

  /// Primary offline workflow:
  /// Camera -> ImagePreprocessor -> Local TFLite -> Offline Knowledge Base -> Local History.
  Future<void> scanFromCamera({int? plantId}) {
    return _captureAndProcess(fromCamera: true, plantId: plantId);
  }

  /// Primary offline workflow from Gallery (zero network/Gemini dependency).
  Future<void> scanFromGallery({int? plantId}) {
    return _captureAndProcess(fromCamera: false, plantId: plantId);
  }

  /// OPTIONAL future online action (never called automatically during scanning).
  Future<void> uploadAndAnalyzeCurrent({int? plantId}) async {
    final jpegBytes = state.uploadJpegBytes;
    final mlResult = state.mlResult;
    if (jpegBytes == null || mlResult == null) return;

    final repo = ref.read(scannerRepositoryProvider);
    if (!repo.isAuthenticated) {
      state = ScannerState(
        stage: ScanPipelineStage.readyLocal,
        previewBytes: state.previewBytes,
        uploadJpegBytes: jpegBytes,
        qualityReport: state.qualityReport,
        mlResult: mlResult,
        offlineReport: state.offlineReport,
        savedRecord: state.savedRecord,
        requiresSignIn: true,
        errorMessage: null,
      );
      return;
    }

    try {
      final serverResult = await repo.uploadAndAnalyze(
        jpegBytes: jpegBytes,
        mlResult: mlResult,
        plantId: plantId,
        onStage: (stage) {
          state = ScannerState(
            stage: stage == 'uploading'
                ? ScanPipelineStage.uploading
                : ScanPipelineStage.analyzingAi,
            previewBytes: state.previewBytes,
            uploadJpegBytes: jpegBytes,
            qualityReport: state.qualityReport,
            mlResult: mlResult,
            offlineReport: state.offlineReport,
            savedRecord: state.savedRecord,
          );
        },
      );

      state = ScannerState(
        stage: ScanPipelineStage.completed,
        previewBytes: state.previewBytes,
        uploadJpegBytes: jpegBytes,
        qualityReport: state.qualityReport,
        mlResult: mlResult,
        offlineReport: state.offlineReport,
        savedRecord: state.savedRecord,
        serverResult: serverResult,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Optional cloud analysis failed (offline report intact): $e');
      }
      state = ScannerState(
        stage: ScanPipelineStage.readyLocal,
        previewBytes: state.previewBytes,
        uploadJpegBytes: jpegBytes,
        qualityReport: state.qualityReport,
        mlResult: mlResult,
        offlineReport: state.offlineReport,
        savedRecord: state.savedRecord,
        errorMessage: 'Optional cloud check unavailable. Your offline report is complete.',
      );
    }
  }

  /// OPTIONAL retry helper preserved for backward compatibility.
  Future<void> retryServerAnalysis() => uploadAndAnalyzeCurrent();

  void reset() {
    state = const ScannerState();
  }

  Future<void> _captureAndProcess({
    required bool fromCamera,
    int? plantId,
  }) async {
    state = const ScannerState(stage: ScanPipelineStage.picking);

    PickedLeafImage? picked;
    try {
      final picker = ref.read(cameraPickerServiceProvider);
      picked = fromCamera
          ? await picker.captureFromCamera()
          : await picker.pickFromGallery();
    } on CameraPickerException catch (e) {
      state = ScannerState(
        stage: ScanPipelineStage.error,
        errorMessage: e.message,
      );
      return;
    }

    if (picked == null) {
      state = const ScannerState();
      return;
    }

    state = ScannerState(
      stage: ScanPipelineStage.preprocessing,
      previewBytes: picked.bytes,
    );

    PreprocessedPlantImage preprocessed;
    try {
      preprocessed = ImagePreprocessor.prepare(picked.bytes);
    } on InvalidImageException catch (e) {
      state = ScannerState(
        stage: ScanPipelineStage.error,
        errorMessage: e.message,
      );
      return;
    }

    state = ScannerState(
      stage: ScanPipelineStage.runningMl,
      previewBytes: preprocessed.uploadJpegBytes,
      uploadJpegBytes: preprocessed.uploadJpegBytes,
      qualityReport: preprocessed.quality,
    );

    final mlResult = await ref
        .read(plantMlServiceProvider)
        .classify(preprocessed);

    state = ScannerState(
      stage: ScanPipelineStage.generatingReport,
      previewBytes: preprocessed.uploadJpegBytes,
      uploadJpegBytes: preprocessed.uploadJpegBytes,
      qualityReport: preprocessed.quality,
      mlResult: mlResult,
    );

    OfflineDiseaseReport? offlineReport;
    try {
      offlineReport = await ref
          .read(offlineReportServiceProvider)
          .generateReport(
            mlResult,
            qualityWarning: preprocessed.quality.warningMessage,
          );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Offline report generation failed: $e');
      }
      state = ScannerState(
        stage: ScanPipelineStage.readyLocal,
        previewBytes: preprocessed.uploadJpegBytes,
        uploadJpegBytes: preprocessed.uploadJpegBytes,
        qualityReport: preprocessed.quality,
        mlResult: mlResult,
        errorMessage: 'Could not load offline disease knowledge base: $e',
      );
      return;
    }

    state = ScannerState(
      stage: ScanPipelineStage.savingLocal,
      previewBytes: preprocessed.uploadJpegBytes,
      uploadJpegBytes: preprocessed.uploadJpegBytes,
      qualityReport: preprocessed.quality,
      mlResult: mlResult,
      offlineReport: offlineReport,
    );

    OfflineScanRecord? saved;
    try {
      if (mlResult.status != MlStatus.unavailable) {
        saved = await ref
            .read(offlineScanHistoryStoreProvider)
            .saveScan(
              report: offlineReport,
              imageBytes: preprocessed.uploadJpegBytes,
              qualityWarning: preprocessed.quality.warningMessage,
            );
        ref.invalidate(offlineScanHistoryProvider);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Could not persist offline scan locally: $e');
      }
    }

    // Complete locally right away — NO Gemini, NO Serverpod upload, NO internet needed!
    state = ScannerState(
      stage: ScanPipelineStage.readyLocal,
      previewBytes: preprocessed.uploadJpegBytes,
      uploadJpegBytes: preprocessed.uploadJpegBytes,
      qualityReport: preprocessed.quality,
      mlResult: mlResult,
      offlineReport: offlineReport,
      savedRecord: saved,
    );
  }
}
