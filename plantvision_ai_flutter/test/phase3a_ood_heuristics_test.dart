import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:plantvision_ai/core/services/image_preprocessor.dart';
import 'package:plantvision_ai/core/services/offline_disease_report_service.dart';
import 'package:plantvision_ai/core/services/plant_ml_service.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

class _DiskBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      File(key).readAsString();

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

List<double> _confidentScores(int winnerIdx, double p1) {
  final rest = (1.0 - p1) / 37.0;
  final s = List<double>.filled(38, rest);
  s[winnerIdx] = p1;
  return s;
}

Uint8List _png(img.Image im) => Uint8List.fromList(img.encodePng(im));

void main() {
  late List<String> labels;
  late OfflineDiseaseReportService reportService;

  setUp(() async {
    labels = PlantMLService.parseLabels(
      File('assets/ml/labels.txt').readAsStringSync(),
    );
    reportService = OfflineDiseaseReportService(assetBundle: _DiskBundle());
    await reportService.initialize();
  });

  group('Phase 3A Option 1 — yellow_orange > 0.55 & Phase 3B gap documentation', () {
    const caughtByYellowOrange = <String, int>{
      'wheat.jpg': 7, // Corn___Cercospora (yo=0.78)
      'squash.jpg': 16, // Peach___Bacterial_spot (yo=0.67)
    };

    for (final entry in caughtByYellowOrange.entries) {
      test('${entry.key} triggers yellow_orange > 0.55 soft downgrade', () async {
        final bytes = File('assets/images/crops/${entry.key}').readAsBytesSync();
        final prep = ImagePreprocessor.prepare(bytes);
        expect(prep.quality.yellowOrangeRatio, greaterThan(0.55), reason: entry.key);
        expect(prep.quality.hasFramingOrColorRisk, isTrue, reason: entry.key);

        final ml = PlantMLService.buildResultFromScores(
          rawScores: _confidentScores(entry.value, 0.95),
          labels: labels,
          qualityReport: prep.quality,
          qualityWarning: prep.quality.warningMessage,
        );
        expect(ml.status, MlStatus.lowConfidence, reason: entry.key);
        expect(ml.decisionState, PlantMlDecisionState.lowConfidence, reason: entry.key);

        final rep = await reportService.generateReport(
          ml,
          qualityWarning: prep.quality.warningMessage,
        );
        expect(rep.reportState, OfflineReportState.lowConfidence, reason: entry.key);
        expect(rep.uncertaintyNote, contains('Framing/domain caution'), reason: entry.key);
      });
    }

    // Tracked transparently: these 4 require Phase 3B (1024-d pred_cos embedding OOD gate)
    // after removing border_sat > 0.45 and exg_cb < -0.10 to protect PD-33 and PD-20.
    const deferredToPhase3B = <String>[
      'brinjal.jpg',
      'cucumber.jpg',
      'orange.jpg',
      'strawberry.jpg',
    ];
    for (final name in deferredToPhase3B) {
      test('$name is honestly NOT falsely caught by yellow_orange > 0.55 (Phase 3B)', () {
        final bytes = File('assets/images/crops/$name').readAsBytesSync();
        final prep = ImagePreprocessor.prepare(bytes);
        expect(prep.quality.yellowOrangeRatio, lessThanOrEqualTo(0.55), reason: name);
        expect(prep.quality.hasFramingOrColorRisk, isFalse, reason: name);
      });
    }
  });

  group('Phase 3A — False-positive safety & skin-tone ExG rule', () {
    test('centered green leaf on neutral gray bg stays supported/confident', () async {
      final im = img.Image(width: 240, height: 240);
      img.fill(im, color: img.ColorRgb8(150, 150, 150));
      for (var y = 50; y < 190; y++) {
        for (var x = 60; x < 180; x++) {
          final hi = ((x ~/ 6) + (y ~/ 6)).isEven;
          im.setPixelRgb(x, y, hi ? 45 : 70, hi ? 160 : 120, hi ? 45 : 50);
        }
      }
      final prep = ImagePreprocessor.prepare(_png(im));
      expect(prep.quality.hasFramingOrColorRisk, isFalse);
      expect(prep.quality.isMinimalGreenFoliage, isFalse);

      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(37, 0.95),
        labels: labels,
        qualityReport: prep.quality,
      );
      expect(ml.status, MlStatus.ok);
      expect(ml.decisionState, PlantMlDecisionState.supported);

      final rep = await reportService.generateReport(ml);
      expect(rep.reportState, OfflineReportState.confident);
    });

    test('warm chlorotic leaf (yo ~ 0.46 < 0.55) does NOT trigger yellowOrange risk', () {
      final im = img.Image(width: 240, height: 240);
      img.fill(im, color: img.ColorRgb8(135, 135, 135));
      for (var y = 40; y < 200; y++) {
        for (var x = 40; x < 200; x++) {
          final hi = ((x ~/ 6) + (y ~/ 6)).isEven;
          // ~44% yellow-green leaf pixels inside centered leaf area on neutral background
          im.setPixelRgb(x, y, hi ? 185 : 155, hi ? 190 : 165, hi ? 75 : 70);
        }
      }
      final prep = ImagePreprocessor.prepare(_png(im));
      expect(prep.quality.yellowOrangeRatio, lessThanOrEqualTo(0.55));
      expect(prep.quality.hasFramingOrColorRisk, isFalse);
    });

    test('skin-tone warm image (leafHue high, ExG < 0.05) triggers unsupported', () {
      final im = img.Image(width: 240, height: 240);
      for (var y = 0; y < 240; y++) {
        for (var x = 0; x < 240; x++) {
          final hi = ((x ~/ 6) + (y ~/ 6)).isEven;
          im.setPixelRgb(x, y, hi ? 195 : 170, hi ? 152 : 132, hi ? 110 : 95);
        }
      }
      final prep = ImagePreprocessor.prepare(_png(im));
      expect(prep.quality.exgPositiveRatio, lessThan(0.05));
      expect(prep.quality.leafHueRatio, greaterThan(0.20));
      expect(prep.quality.isMinimalGreenFoliage, isTrue);
      expect(prep.quality.hasOodImageSignal, isTrue);

      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(7, 0.61),
        labels: labels,
        qualityReport: prep.quality,
      );
      expect(ml.isOutOfDistribution, isTrue);
      expect(ml.decisionState, PlantMlDecisionState.unsupported);
    });

    test('supported chlorotic PlantVillage sample PotatoEarlyBlight4.JPG stays clean', () {
      final f = File(r'E:\archive\test\test\PotatoEarlyBlight4.JPG');
      if (!f.existsSync()) return; // Portable in CI where E:\archive is absent
      final prep = ImagePreprocessor.prepare(f.readAsBytesSync());
      expect(prep.quality.hasFramingOrColorRisk, isFalse);
      expect(prep.quality.isMinimalGreenFoliage, isFalse);
      expect(prep.quality.hasOodImageSignal, isFalse);
    });

    test('pure-Dart ImagePreprocessor rejects raw un-transcoded HEIC bytes cleanly', () {
      // Minimal ISO BMFF ftypheic signature (Android image_picker transcodes HEIC -> JPEG upstream).
      final fakeHeic = Uint8List.fromList([
        0x00, 0x00, 0x00, 0x18, 0x66, 0x74, 0x79, 0x70, // ....ftyp
        0x68, 0x65, 0x69, 0x63, 0x00, 0x00, 0x00, 0x00, // heic....
        0x6D, 0x69, 0x66, 0x31, 0x68, 0x65, 0x69, 0x63, // mif1heic
        ...List<int>.filled(48, 0x00),
      ]);
      expect(
        () => ImagePreprocessor.prepare(fakeHeic),
        throwsA(isA<InvalidImageException>()),
      );
    });
  });
}