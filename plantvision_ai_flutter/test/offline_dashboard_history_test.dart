import 'dart:io';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai/core/theme/app_theme.dart';
import 'package:plantvision_ai/features/dashboard/home_dashboard_screen.dart';
import 'package:plantvision_ai/features/journal/offline_scan_detail_page.dart';
import 'package:plantvision_ai/features/onboarding/data/onboarding_storage.dart';
import 'package:plantvision_ai/features/onboarding/onboarding_providers.dart';
import 'package:plantvision_ai/features/scanner/offline_scan_history_store.dart';
import 'package:plantvision_ai/features/scanner/scan_history_provider.dart';
import 'package:plantvision_ai/features/scanner/scanner_screen.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

class _MemOnboardingStorage implements OnboardingStorage {
  const _MemOnboardingStorage();
  @override
  Future<void> clear() async {}
  @override
  Future<OnboardingPreferences> load() async => const OnboardingPreferences(
    hasCompletedOnboarding: true,
    selectedCropIds: ['tomato'],
  );
  @override
  Future<void> save(OnboardingPreferences preferences) async {}
}

class _InMemoryOfflineHistoryStore implements OfflineScanHistoryStore {
  _InMemoryOfflineHistoryStore([List<OfflineScanRecord>? initial])
    : _records = List<OfflineScanRecord>.from(initial ?? const []);

  final List<OfflineScanRecord> _records;
  final Map<String, Uint8List> _images = {};
  int loadCalls = 0;
  bool shouldThrow = false;

  @override
  Future<List<OfflineScanRecord>> loadAll() async {
    loadCalls++;
    if (shouldThrow) {
      throw StateError('Simulated local disk read error');
    }
    final sorted = List<OfflineScanRecord>.from(_records)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<OfflineScanRecord> saveScan({
    required OfflineDiseaseReport report,
    Uint8List? imageBytes,
    String? qualityWarning,
  }) async {
    final rec = OfflineScanRecord(
      id: 'scan_${_records.length + 1}',
      createdAt: DateTime.utc(2026, 12, 25, 10, _records.length),
      report: report,
    );
    _records.insert(0, rec);
    if (imageBytes != null) {
      _images[rec.id] = imageBytes;
    }
    return rec;
  }

  @override
  Future<void> deleteById(String id) async {
    _records.removeWhere((r) => r.id == id);
    _images.remove(id);
  }

  @override
  Future<void> clearAll() async {
    _records.clear();
    _images.clear();
  }

  @override
  Future<Uint8List?> readImageBytes(OfflineScanRecord record) async =>
      _images[record.id];
}

OfflineDiseaseReport _buildReport({
  required OfflineReportState state,
  required String cropName,
  required String diseaseName,
  required String status,
  required double confidence,
  int classIndex = 0,
}) {
  return OfflineDiseaseReport(
    reportState: state,
    classIndex: classIndex,
    className: '${cropName}___$diseaseName',
    cropName: cropName,
    diseaseName: diseaseName,
    diseaseStatus: status,
    predictionConfidence: confidence,
    topPredictions: [
      MlPredictionDto(
        label: '${cropName}___$diseaseName',
        confidence: confidence,
      ),
    ],
    diseaseOverview: 'Overview for $cropName - $diseaseName.',
    symptoms: const ['Symptom A'],
    possibleCauses: const ['Cause A'],
    pathogenInformation: 'Pathogen info.',
    favorableConditions: 'Warm and humid.',
    spreadInformation: 'Water splash.',
    immediateManagement: const ['Isolate affected leaves.'],
    managementRecommendations: const ['Monitor weekly.'],
    prevention: const ['Use healthy planting material.'],
    longTermManagement: const ['Crop rotation.'],
    monitoringGuidance: 'Check underside of leaves regularly.',
    expertAdvice: 'Consult local KVK if spreading.',
    sourceReferences: const ['ICAR reference'],
    diagnosisLimitations: const ['Only covers 38 trained classes.'],
    uncertaintyNote: state == OfflineReportState.lowConfidence
        ? 'Low confidence prediction.'
        : null,
    modelName: 'plantvillage_mobilenetv3_small_fp16',
    modelVersion: '2.0.0-custom-ep19',
    knowledgeBaseVersion: '1.0.0-icar-grounded',
    generatedAt: DateTime.utc(2026, 12, 25, 9, 30),
  );
}

Uint8List _tinyJpeg() {
  final image = img.Image(width: 24, height: 24);
  img.fill(image, color: img.ColorRgb8(40, 140, 60));
  return Uint8List.fromList(img.encodeJpg(image));
}

Future<void> _scrollToRecentScans(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Recent Scans'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Phase 7 — Home Dashboard Offline Scan History', () {
    testWidgets(
      'Empty state shows Scan Plant action without sign-in prompt or cloud call',
      (tester) async {
        final store = _InMemoryOfflineHistoryStore();
        var cloudLoaderCalls = 0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              onboardingStorageProvider.overrideWithValue(
                const _MemOnboardingStorage(),
              ),
              offlineScanHistoryStoreProvider.overrideWithValue(store),
              scanHistoryLoaderProvider.overrideWithValue(() async {
                cloudLoaderCalls++;
                throw StateError('Cloud /scanner/getScanHistory MUST NOT run');
              }),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const HomeDashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(cloudLoaderCalls, 0);
        expect(store.loadCalls, greaterThanOrEqualTo(1));
        expect(find.textContaining('Sign in'), findsNothing);
        expect(
          find.textContaining('No offline scans recorded yet.'),
          findsOneWidget,
        );

        await _scrollToRecentScans(tester);
        expect(find.text('No scans yet'), findsOneWidget);
        expect(find.text('Scan Plant'), findsOneWidget);

        await tester.tap(find.text('Scan Plant'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(ScannerScreen), findsOneWidget);
        expect(cloudLoaderCalls, 0);
      },
    );

    testWidgets(
      'Displays latest 3 offline scans, real stats, thumbnail, and opens OfflineScanDetailPage',
      (tester) async {
        final tmpDir = Directory.systemTemp.createTempSync('pv_dash_test_');
        addTearDown(() {
          if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);
        });
        final thumbFile = File('${tmpDir.path}/leaf.jpg')
          ..writeAsBytesSync(_tinyJpeg());

        final records = [
          OfflineScanRecord(
            id: 'scan_1',
            createdAt: DateTime.utc(2026, 12, 25, 11, 15),
            localImagePath: thumbFile.path,
            report: _buildReport(
              state: OfflineReportState.confident,
              cropName: 'Tomato',
              diseaseName: 'Late Blight',
              status: 'diseased',
              confidence: 0.964,
              classIndex: 30,
            ),
          ),
          OfflineScanRecord(
            id: 'scan_2',
            createdAt: DateTime.utc(2026, 12, 25, 10, 45),
            localImagePath: null,
            report: _buildReport(
              state: OfflineReportState.confident,
              cropName: 'Apple',
              diseaseName: 'Healthy Leaf',
              status: 'healthy',
              confidence: 0.992,
              classIndex: 3,
            ),
          ),
          OfflineScanRecord(
            id: 'scan_3',
            createdAt: DateTime.utc(2026, 12, 25, 9, 20),
            localImagePath: null,
            report: _buildReport(
              state: OfflineReportState.lowConfidence,
              cropName: 'Potato',
              diseaseName: 'Early Blight',
              status: 'uncertain',
              confidence: 0.352,
              classIndex: 20,
            ),
          ),
          OfflineScanRecord(
            id: 'scan_4',
            createdAt: DateTime.utc(2026, 12, 24, 8, 10),
            localImagePath: null,
            report: _buildReport(
              state: OfflineReportState.confident,
              cropName: 'Grape',
              diseaseName: 'Black Rot',
              status: 'diseased',
              confidence: 0.881,
              classIndex: 11,
            ),
          ),
        ];

        final store = _InMemoryOfflineHistoryStore(records);
        var cloudLoaderCalls = 0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              onboardingStorageProvider.overrideWithValue(
                const _MemOnboardingStorage(),
              ),
              offlineScanHistoryStoreProvider.overrideWithValue(store),
              scanHistoryLoaderProvider.overrideWithValue(() async {
                cloudLoaderCalls++;
                throw StateError('Cloud /scanner/getScanHistory MUST NOT run');
              }),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const HomeDashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(cloudLoaderCalls, 0);

        // HealthOverviewCard real offline stats: Total=4, Healthy=1, Attention=1, Uncertain=2? Wait:
        // scan_1 (confident diseased), scan_2 (confident healthy), scan_3 (lowConfidence), scan_4 (confident diseased)
        // => Total=4, Healthy=1, Attention=2, Uncertain=1
        expect(find.text('4'), findsOneWidget);
        expect(find.text('Scans'), findsOneWidget);
        expect(find.text('Healthy'), findsWidgets);
        expect(find.text('Attention'), findsWidgets);
        expect(find.text('Uncertain'), findsOneWidget);
        expect(find.text('Avg score'), findsNothing);

        await _scrollToRecentScans(tester);

        // Shows latest 3 records (scan_1, scan_2, scan_3), hides scan_4
        expect(find.text('Late Blight'), findsOneWidget);
        expect(find.text('96.4%'), findsNothing); // rendered inside combined subtitle
        expect(find.textContaining('96.4%'), findsOneWidget);
        expect(find.textContaining(formatScanTimestamp(records[0].createdAt)), findsOneWidget);
        expect(find.text('Healthy Leaf'), findsOneWidget);
        expect(find.textContaining('99.2%'), findsOneWidget);
        expect(find.text('Early Blight'), findsOneWidget);
        expect(find.text('Low Conf.'), findsOneWidget);
        expect(find.text('Black Rot'), findsNothing);

        // Real thumbnail rendered via Image.file for scan_1
        expect(find.byType(Image), findsOneWidget);

        // Tap scan_1 opens OfflineScanDetailPage
        await tester.tap(find.text('Late Blight'));
        await tester.pumpAndSettle();
        expect(find.byType(OfflineScanDetailPage), findsOneWidget);
        expect(find.text('Saved Offline Report'), findsOneWidget);
        expect(find.text('Overview for Tomato - Late Blight.'), findsOneWidget);
        expect(cloudLoaderCalls, 0);
      },
    );

    testWidgets(
      'Error state renders gracefully and Retry reloads offlineScanHistoryProvider',
      (tester) async {
        final store = _InMemoryOfflineHistoryStore()..shouldThrow = true;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              onboardingStorageProvider.overrideWithValue(
                const _MemOnboardingStorage(),
              ),
              offlineScanHistoryStoreProvider.overrideWithValue(store),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const HomeDashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Could not load offline scan stats.'), findsOneWidget);
        await _scrollToRecentScans(tester);
        expect(find.text('Could not load recent offline scans.'), findsOneWidget);
        expect(find.text('Retry'), findsWidgets);

        // Recover and tap Retry
        store.shouldThrow = false;
        await store.saveScan(
          report: _buildReport(
            state: OfflineReportState.confident,
            cropName: 'Corn',
            diseaseName: 'Common Rust',
            status: 'diseased',
            confidence: 0.945,
            classIndex: 8,
          ),
        );

        await tester.tap(find.text('Retry').last);
        await tester.pumpAndSettle();

        expect(find.text('Common Rust'), findsOneWidget);
        expect(find.textContaining('94.5%'), findsOneWidget);
      },
    );
  });
}
