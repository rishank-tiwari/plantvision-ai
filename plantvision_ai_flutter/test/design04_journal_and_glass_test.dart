import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai/core/theme/app_theme.dart';
import 'package:plantvision_ai/features/journal/plant_journal_screen.dart';
import 'package:plantvision_ai/features/onboarding/data/onboarding_storage.dart';
import 'package:plantvision_ai/features/onboarding/onboarding_providers.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';
import 'package:plantvision_ai/features/scanner/scan_history_provider.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

class _MemStorage implements OnboardingStorage {
  @override
  Future<void> clear() async {}
  @override
  Future<OnboardingPreferences> load() async =>
      const OnboardingPreferences(hasCompletedOnboarding: true);
  @override
  Future<void> save(OnboardingPreferences preferences) async {}
}

class _MemOfflineStore implements OfflineScanHistoryStore {
  _MemOfflineStore([List<OfflineScanRecord>? seed]) : _records = seed ?? [];
  final List<OfflineScanRecord> _records;
  @override
  Future<List<OfflineScanRecord>> loadAll() async => List.of(_records);
  @override
  Future<OfflineScanRecord> saveScan({
    required OfflineDiseaseReport report,
    Uint8List? imageBytes,
    String? qualityWarning,
  }) async {
    final r = OfflineScanRecord(
      id: 'id_${_records.length}',
      createdAt: DateTime(2026, 12, 25, 10, 30),
      report: report,
    );
    _records.insert(0, r);
    return r;
  }
  @override
  Future<void> deleteById(String id) async =>
      _records.removeWhere((r) => r.id == id);
  @override
  Future<void> clearAll() async => _records.clear();
  @override
  Future<Uint8List?> readImageBytes(OfflineScanRecord record) async => null;
}

OfflineScanRecord _makeOfflineRecord({
  required String id,
  required String crop,
  required String disease,
  required String status,
  required double confidence,
}) {
  return OfflineScanRecord(
    id: id,
    createdAt: DateTime(2026, 12, 25, 10, 30),
    report: OfflineDiseaseReport(
      reportState: OfflineReportState.confident,
      classIndex: status == 'healthy' ? 37 : 21,
      className: status == 'healthy' ? 'Tomato___healthy' : 'Potato___Late_blight',
      cropName: crop,
      diseaseName: disease,
      diseaseStatus: status,
      predictionConfidence: confidence,
      topPredictions: [
        MlPredictionDto(
          label: status == 'healthy' ? 'Tomato___healthy' : 'Potato___Late_blight',
          confidence: confidence,
        ),
      ],
      diseaseOverview: 'Sample overview',
      symptoms: const ['Sample symptom'],
      possibleCauses: const ['Sample cause'],
      pathogenInformation: 'Sample pathogen',
      favorableConditions: 'Sample conditions',
      spreadInformation: 'Sample spread',
      immediateManagement: const ['Sample action'],
      managementRecommendations: const ['Sample action'],
      prevention: const ['Sample prevention'],
      longTermManagement: const ['Sample long-term'],
      monitoringGuidance: 'Sample monitoring',
      expertAdvice: 'Consult KVK',
      sourceReferences: const ['ICAR'],
      diagnosisLimitations: OfflineDiseaseReportService.standardLimitations,
      uncertaintyNote: null,
      modelName: 'plantvillage_mobilenetv3_small_fp16',
      modelVersion: '2.0.0-custom-ep19',
      knowledgeBaseVersion: '1.0.0-icar-extension',
      generatedAt: DateTime(2026, 12, 25, 10, 30),
    ),
  );
}

ScanResultDto _makeDto({
  required int id,
  required String commonName,
  required HealthStatus status,
  int? healthScore,
}) {
  return ScanResultDto(
    scan: PlantScan(
      id: id,
      authUserId: UuidValue.fromString('00000000-0000-4000-8000-000000000001'),
      imagePath: 'scans/test/$id.jpg',
      mlStatus: MlStatus.ok,
      mlTopLabel: 'Tomato___healthy',
      mlConfidence: 0.91,
      aiStatus: AiStatus.ok,
      aiModelName: 'gemini-3.8-flash',
      commonName: commonName,
      healthScore: healthScore,
      healthStatus: status,
      aiSummary: 'Leaf looks healthy.',
      status: ScanStatus.completed,
      createdAt: DateTime(2026, 12, 24, 10, 30),
    ),
    mlPredictions: [
      MlPredictionDto(label: 'Tomato___healthy', confidence: 0.91),
    ],
    issues: [],
  );
}

void main() {
  test(
    'ScanHistorySnapshot computes only real statistics without fabrication',
    () {
      const empty = ScanHistorySnapshot(isAuthenticated: true, scans: []);
      expect(empty.totalCount, 0);
      expect(empty.averageHealthScore, isNull);

      final snapshot = ScanHistorySnapshot(
        isAuthenticated: true,
        scans: [
          _makeDto(id: 1, commonName: 'Tomato', status: HealthStatus.thriving, healthScore: 90),
          _makeDto(id: 2, commonName: 'Potato', status: HealthStatus.needsAttention, healthScore: 60),
          _makeDto(id: 3, commonName: 'Apple', status: HealthStatus.unknown, healthScore: null),
        ],
      );
      expect(snapshot.totalCount, 3);
      expect(snapshot.healthyCount, 1);
      expect(snapshot.attentionCount, 1);
      expect(snapshot.averageHealthScore, closeTo(75.0, 0.01));
    },
  );

  testWidgets('PlantJournalScreen shows offline empty state without sign-in', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingStorageProvider.overrideWithValue(_MemStorage()),
          offlineScanHistoryStoreProvider.overrideWithValue(_MemOfflineStore()),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const PlantJournalScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No saved offline scans yet'), findsOneWidget);
    expect(find.text('Sign in to view your journal'), findsNothing);
  });

  testWidgets('PlantJournalScreen renders saved offline records', (tester) async {
    final rec = _makeOfflineRecord(
      id: 'scan_1',
      crop: 'Tomato',
      disease: 'Healthy Leaf',
      status: 'healthy',
      confidence: 0.95,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingStorageProvider.overrideWithValue(_MemStorage()),
          offlineScanHistoryStoreProvider.overrideWithValue(
            _MemOfflineStore([rec]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const PlantJournalScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('Healthy Leaf'), findsOneWidget);
    expect(find.text('95.0%'), findsOneWidget);
  });
}
