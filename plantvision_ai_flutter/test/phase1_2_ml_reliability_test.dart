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

Uint8List _png(img.Image im) => Uint8List.fromList(img.encodePng(im));

img.Image _sharpLeafLike({int w = 240, int h = 240}) {
  final im = img.Image(width: w, height: h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final hi = ((x ~/ 6) + (y ~/ 6)).isEven;
      im.setPixelRgb(x, y, hi ? 45 : 75, hi ? 165 : 110, hi ? 40 : 48);
    }
  }
  return im;
}

img.Image _uiScreenshotLike() {
  final im = img.Image(width: 224, height: 224);
  img.fill(im, color: img.ColorRgb8(248, 250, 248));
  // Thin green header bar & dark text-like stripes (still >=75% flat white).
  for (var y = 12; y < 28; y++) {
    for (var x = 16; x < 208; x++) {
      im.setPixelRgb(x, y, 40, 140, 80);
    }
  }
  for (var y = 60; y < 64; y++) {
    for (var x = 20; x < 180; x++) {
      im.setPixelRgb(x, y, 30, 40, 35);
    }
  }
  return im;
}

img.Image _motionBlurredVerticalStripes() {
  // High-contrast vertical stripes blurred strongly along X:
  // preserves sharp vertical edges (d2x high -> Laplacian > 45!),
  // crushes vertical derivative (d2y ~ 0 -> directional motion blur!).
  final im = img.Image(width: 224, height: 224);
  for (var y = 0; y < 224; y++) {
    for (var x = 0; x < 224; x++) {
      final stripe = (x ~/ 4).isEven ? 155 : 95;
      final subtleWave = ((y ~/ 40).isEven) ? 2 : 0;
      im.setPixelRgb(x, y, 50 + subtleWave, stripe, 55);
    }
  }
  return im;
}

img.Image _randomNoiseLike() {
  final im = img.Image(width: 224, height: 224);
  var seed = 42;
  int nextByte() {
    seed = (seed * 1664525 + 1013904223) & 0xFFFFFFFF;
    return (seed >> 16) & 0xFF;
  }

  for (var y = 0; y < 224; y++) {
    for (var x = 0; x < 224; x++) {
      im.setPixelRgb(x, y, nextByte(), nextByte(), nextByte());
    }
  }
  return im;
}

List<double> _confidentScores(int winnerIdx, double p1) {
  final rest = (1.0 - p1) / 37.0;
  final s = List<double>.filled(38, rest);
  s[winnerIdx] = p1;
  return s;
}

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

  group('P0 — Multi-signal OOD detection', () {
    test('rejects flat UI screenshot-like image as unsupported (no diagnosis)', () async {
      final prep = ImagePreprocessor.prepare(_png(_uiScreenshotLike()));
      expect(prep.quality.isLikelyUiOrBlank, isTrue);
      expect(prep.quality.hasOodImageSignal, isTrue);

      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(27, 0.94), // Strawberry___Leaf_scorch attractor
        labels: labels,
        qualityReport: prep.quality,
        qualityWarning: prep.quality.warningMessage,
      );
      expect(ml.isOutOfDistribution, isTrue);
      expect(ml.status, MlStatus.lowConfidence);
      expect(ml.decisionState, PlantMlDecisionState.unsupported);

      final rep = await reportService.generateReport(
        ml,
        qualityWarning: prep.quality.warningMessage,
      );
      expect(rep.reportState, OfflineReportState.unsupported);
      expect(rep.isUnsupported, isTrue);
      expect(rep.isUncertain, isTrue);
      expect(rep.isHealthy, isFalse);
      expect(rep.diseaseName, 'No Confirmed Diagnosis');
      expect(rep.managementRecommendations, isEmpty);
      expect(rep.symptoms, isEmpty);
    });

    test('rejects synthetic pixel noise as unsupported even at high softmax', () {
      final prep = ImagePreprocessor.prepare(_png(_randomNoiseLike()));
      expect(prep.quality.isSyntheticNoise, isTrue);

      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(10, 0.91),
        labels: labels,
        qualityReport: prep.quality,
      );
      expect(ml.isOutOfDistribution, isTrue);
      expect(ml.decisionState, PlantMlDecisionState.unsupported);
      expect(ml.status, MlStatus.lowConfidence);
    });

    test('rejects low-foliage red/brown produce image as unsupported', () {
      final redFruit = img.Image(width: 240, height: 240);
      for (var y = 0; y < 240; y++) {
        for (var x = 0; x < 240; x++) {
          final hi = ((x ~/ 8) + (y ~/ 8)).isEven;
          redFruit.setPixelRgb(x, y, hi ? 200 : 160, hi ? 40 : 25, hi ? 35 : 22);
        }
      }
      final prep = ImagePreprocessor.prepare(_png(redFruit));
      expect(prep.quality.isLowFoliage, isTrue);

      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(27, 0.96),
        labels: labels,
        qualityReport: prep.quality,
      );
      expect(ml.isOutOfDistribution, isTrue);
      expect(ml.decisionState, PlantMlDecisionState.unsupported);
    });

    test('flags diffused high-entropy prediction (>0.27) even if top-1 >= 0.45', () async {
      // Simulate wheat/crop OOD tail spread: top1=0.52, remaining split evenly across 37 classes.
      final scores = _confidentScores(7, 0.52);
      final ml = PlantMLService.buildResultFromScores(
        rawScores: scores,
        labels: labels,
      );
      expect(ml.normalizedEntropy, greaterThan(PlantMLService.maxEntropyForConfident));
      expect(ml.status, MlStatus.lowConfidence);
      expect(ml.decisionState, PlantMlDecisionState.lowConfidence);
      expect(ml.isUnknownOrAmbiguous, isTrue);

      final rep = await reportService.generateReport(ml);
      expect(rep.reportState, OfflineReportState.lowConfidence);
      expect(rep.uncertaintyNote, contains('entropy'));
    });

    test('preserves confident supported result for sharp foliage-like leaf', () async {
      final prep = ImagePreprocessor.prepare(_png(_sharpLeafLike()));
      expect(prep.quality.hasQualityWarning, isFalse);
      expect(prep.quality.hasOodImageSignal, isFalse);

      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(29, 0.952), // Label-smoothed PlantVillage range
        labels: labels,
        qualityReport: prep.quality,
        qualityWarning: prep.quality.warningMessage,
      );
      expect(ml.status, MlStatus.ok);
      expect(ml.decisionState, PlantMlDecisionState.supported);
      expect(ml.isOutOfDistribution, isFalse);
      expect(ml.normalizedEntropy, lessThan(0.15));

      final rep = await reportService.generateReport(
        ml,
        qualityWarning: prep.quality.warningMessage,
      );
      expect(rep.reportState, OfflineReportState.confident);
    });
  });

  group('P1 — Image quality, directional motion blur & state gating', () {
    test('detects anisotropic motion blur even when Laplacian variance exceeds 45', () {
      final prep = ImagePreprocessor.prepare(_png(_motionBlurredVerticalStripes()));
      expect(prep.quality.laplacianVariance, greaterThan(45.0));
      expect(prep.quality.isMotionBlurry, isTrue);

      // Solid flat blank white image must be flagged blurry (low-detail), NOT motion blur.
      final blank = img.Image(width: 224, height: 224)..clear(img.ColorRgb8(245, 245, 245));
      final blankPrep = ImagePreprocessor.prepare(_png(blank));
      expect(blankPrep.quality.isBlurry, isTrue);
      expect(blankPrep.quality.isMotionBlurry, isFalse);
      expect(blankPrep.quality.warningMessage, isNot(contains('Motion blur')));
      expect(prep.quality.isBlurry, isTrue);
      expect(prep.quality.warningMessage, contains('Motion blur'));

      final ml = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(0, 0.94),
        labels: labels,
        qualityReport: prep.quality,
        qualityWarning: prep.quality.warningMessage,
      );
      expect(ml.status, MlStatus.lowConfidence);
      expect(ml.decisionState, PlantMlDecisionState.poorQuality);
    });

    test('downgrades confident prediction when image is blurry, dark, overexposed, or cool-cast', () async {
      final cases = <String, img.Image>{
        'dark': img.Image(width: 240, height: 240)..clear(img.ColorRgb8(12, 18, 12)),
        'overexposed': img.Image(width: 240, height: 240)..clear(img.ColorRgb8(245, 248, 245)),
      };
      for (final entry in cases.entries) {
        final prep = ImagePreprocessor.prepare(_png(entry.value));
        final ml = PlantMLService.buildResultFromScores(
          rawScores: _confidentScores(37, 0.95),
          labels: labels,
          qualityReport: prep.quality,
          qualityWarning: prep.quality.warningMessage,
        );
        expect(ml.status, MlStatus.lowConfidence, reason: entry.key);
        final rep = await reportService.generateReport(
          ml,
          qualityWarning: prep.quality.warningMessage,
        );
        expect(rep.reportState, isNot(OfflineReportState.confident), reason: entry.key);
      }

      // Cool blue-tinted leaf
      final cool = img.Image(width: 240, height: 240);
      for (var y = 0; y < 240; y++) {
        for (var x = 0; x < 240; x++) {
          final hi = ((x ~/ 6) + (y ~/ 6)).isEven;
          cool.setPixelRgb(x, y, hi ? 40 : 60, hi ? 150 : 105, hi ? 145 : 130);
        }
      }
      final coolPrep = ImagePreprocessor.prepare(_png(cool));
      expect(coolPrep.quality.isCoolCast, isTrue);
      expect(coolPrep.quality.hasQualityWarning, isTrue);
      final coolMl = PlantMLService.buildResultFromScores(
        rawScores: _confidentScores(29, 0.94),
        labels: labels,
        qualityReport: coolPrep.quality,
        qualityWarning: coolPrep.quality.warningMessage,
      );
      expect(coolMl.decisionState, PlantMlDecisionState.poorQuality);
      expect(coolMl.status, MlStatus.lowConfidence);
      final coolRep = await reportService.generateReport(
        coolMl,
        qualityWarning: coolPrep.quality.warningMessage,
      );
      expect(coolRep.reportState, OfflineReportState.lowConfidence);
    });
  });

  group('P2 — Preprocessing parity & state consistency', () {
    test('direct Resize(224,224) retains left/right edge pixels on rectangular images', () {
      // Wide 448x224 image: bright magenta marker strictly on the left edge (would be center-cropped out!).
      final wide = img.Image(width: 448, height: 224);
      img.fill(wide, color: img.ColorRgb8(50, 150, 50));
      for (var y = 0; y < 224; y++) {
        for (var x = 0; x < 64; x++) {
          wide.setPixelRgb(x, y, 240, 20, 220);
        }
      }
      final prep = ImagePreprocessor.prepare(_png(wide));
      // Top-left pixel (x=5, y=100) must reflect the left-edge magenta marker!
      final base = (100 * 224 + 5) * 3;
      expect(prep.modelInput[base], greaterThan(180.0)); // R
      expect(prep.modelInput[base + 1], lessThan(80.0)); // G
      expect(prep.modelInput[base + 2], greaterThan(170.0)); // B
    });

    test('distinguishes ambiguous from lowConfidence cleanly in PlantMLService', () {
      final ambigScores = List<double>.filled(38, 0.001);
      ambigScores[7] = 0.48;
      ambigScores[9] = 0.42; // margin = 0.064 < 0.12, top1 = 0.513 >= 0.45
      final ambig = PlantMLService.buildResultFromScores(
        rawScores: ambigScores,
        labels: labels,
      );
      expect(ambig.decisionState, PlantMlDecisionState.ambiguous);
      expect(ambig.status, MlStatus.lowConfidence);
      expect(ambig.isUnknownOrAmbiguous, isTrue);

      final lowScores = _confidentScores(0, 0.30);
      final low = PlantMLService.buildResultFromScores(
        rawScores: lowScores,
        labels: labels,
      );
      expect(low.decisionState, PlantMlDecisionState.lowConfidence);
      expect(low.status, MlStatus.lowConfidence);
    });
  });
}