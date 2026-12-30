import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Image quality check outcome prior to running on-device ML or uploading.
class ImageQualityReport {
  const ImageQualityReport({
    required this.width,
    required this.height,
    required this.meanLuminance,
    required this.laplacianVariance,
    required this.isTooDark,
    required this.isOverexposed,
    required this.isBlurry,
    this.exgPositiveRatio = 1.0,
    this.leafHueRatio = 1.0,
    this.whiteFlatRatio = 0.0,
    this.flatPixelRatio = 0.0,
    this.isLikelyUiOrBlank = false,
    this.isLowFoliage = false,
    this.isSyntheticNoise = false,
    this.minAxisD2Variance = 999.0,
    this.directionalD2Ratio = 1.0,
    this.isMotionBlurry = false,
    this.blueRedShift = 0.0,
    this.isCoolCast = false,
    this.borderSaturationMean = 0.0,
    this.yellowOrangeRatio = 0.0,
    this.exgCenterBorderDiff = 0.0,
    this.isMinimalGreenFoliage = false,
    this.hasFramingOrColorRisk = false,
  });

  final int width;
  final int height;

  /// Mean pixel luminance in range 0..255.
  final double meanLuminance;

  /// Variance of a 3x3 Laplacian edge filter (higher = sharper).
  final double laplacianVariance;

  final bool isTooDark;
  final bool isOverexposed;
  final bool isBlurry;

  /// Fraction of pixels with Excess Green `(2G - R - B)/255 > 0.04`.
  final double exgPositiveRatio;

  /// Fraction of pixels inside foliage hues (`22..165 deg`, `sat >= 0.18`, `val >= 0.12`).
  final double leafHueRatio;

  /// Fraction of near-neutral bright pixels (`sat < 0.08 && val > 0.85`).
  final double whiteFlatRatio;

  /// Mean fraction of horizontally/vertically flat neighbor pairs (`|dLuma| < 1`).
  final double flatPixelRatio;

  /// True when bright flat pixels + flat neighbor density indicate a UI screenshot or blank wall.
  final bool isLikelyUiOrBlank;

  /// True when foliage hues and Excess Green are both too low to look like a leaf photo.
  final bool isLowFoliage;

  /// True when Laplacian & second-derivative variance indicate synthetic/random noise.
  final bool isSyntheticNoise;

  /// Minimum variance of the horizontal (`d2x`) and vertical (`d2y`) 2nd derivatives.
  final double minAxisD2Variance;

  /// Ratio `min(var(d2x), var(d2y)) / max(var(d2x), var(d2y))`; drops sharply under motion blur.
  final double directionalD2Ratio;

  /// True when directional edge energy collapses along one axis (motion blur).
  final bool isMotionBlurry;

  /// Mean `(B - R) / 255` color-balance shift (positive = cool/blue tint).
  final double blueRedShift;

  /// True when a strong cool/blue color cast shifts leaf hues outside the training distribution.
  final bool isCoolCast;

  /// Mean HSV saturation in the outer border ring (outside central 50% crop).
  final double borderSaturationMean;

  /// Fraction of saturated yellow/orange/golden pixels (`hue 15..60`, `sat >= 0.25`, `val >= 0.20`).
  final double yellowOrangeRatio;

  /// Center-minus-border mean Excess Green index (`centerExG - borderExG`).
  final double exgCenterBorderDiff;

  /// True when non-dark image has `< 5%` Excess Green pixels (catches skin/warm non-plant tones).
  final bool isMinimalGreenFoliage;

  /// Phase 3A Option 1 soft color flag (`yellow_orange > 0.55`).
  /// (`border_sat` and `exg_cb` gates removed to avoid downgrading green bokeh / central lesions.)
  final bool hasFramingOrColorRisk;

  bool get hasQualityWarning =>
      isTooDark || isOverexposed || isBlurry || isCoolCast;

  bool get hasOodImageSignal =>
      isLikelyUiOrBlank ||
      isLowFoliage ||
      isMinimalGreenFoliage ||
      isSyntheticNoise;

  List<String> get oodReasons {
    final reasons = <String>[];
    if (isLikelyUiOrBlank) {
      reasons.add('Image resembles a screenshot, blank surface, or flat UI background.');
    }
    if (isLowFoliage || isMinimalGreenFoliage) {
      reasons.add('Too little green/yellow-brown leaf foliage detected in the frame.');
    }
    if (isSyntheticNoise) {
      reasons.add('Extreme high-frequency pixel noise detected (corrupted or non-natural image).');
    }
    return reasons;
  }

  /// Soft framing/color guidance when Phase 3A R4 heuristic fires (never hard-rejects).
  String? get framingWarningMessage {
    if (!hasFramingOrColorRisk) return null;
    final parts = <String>[];
    if (yellowOrangeRatio > ImagePreprocessor.yellowOrangeRiskThreshold) {
      parts.add('strong yellow/orange tones (possible produce, grain, or dry field)');
    }
    return 'Framing/domain caution (${parts.join('; ')}). '
        'Center a single supported leaf against a plain neutral background and verify manually.';
  }

  String? get warningMessage {
    final reasons = <String>[];
    if (isTooDark) {
      reasons.add('Photo looks too darkâ€”move to brighter indirect light.');
    }
    if (isOverexposed) {
      reasons.add('Photo looks overexposedâ€”reduce harsh direct glare.');
    }
    if (isBlurry) {
      reasons.add(
        isMotionBlurry
            ? 'Motion blur detectedâ€”hold the camera steady and retake the leaf photo.'
            : 'Photo appears blurry or low-detailâ€”hold steady and refocus on the leaf.',
      );
    }
    if (isCoolCast) {
      reasons.add(
        'Strong cool/blue lighting tint detectedâ€”retake in neutral natural daylight.',
      );
    }
    return reasons.isEmpty ? null : reasons.join(' ');
  }
}

/// Output of preparing a captured leaf photo for both on-device ML and Serverpod upload.
class PreprocessedPlantImage {
  const PreprocessedPlantImage({
    required this.modelInput,
    required this.uploadJpegBytes,
    required this.quality,
    required this.inputWidth,
    required this.inputHeight,
  });

  /// Flat float32 RGB tensor laid out as `[1, 224, 224, 3]` (NHWC).
  ///
  /// Values stay in `[0.0, 255.0]` because the bundled custom-trained
  /// `mobilenetv3_small_100` FP16 model (`plant_classifier.tflite`) embeds
  /// ImageNet normalization `((x / 255.0) - mean) / std` inside the graph.
  final Float32List modelInput;

  /// Compressed JPEG bytes (max 1024px long side) safe for Serverpod File Storage.
  final Uint8List uploadJpegBytes;

  final ImageQualityReport quality;
  final int inputWidth;
  final int inputHeight;
}

/// Thrown when an image cannot be decoded or fails minimum validity checks.
class InvalidImageException implements Exception {
  const InvalidImageException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Pure-Dart image validator, quality analyzer, ML tensor builder, and upload compressor.
class ImagePreprocessor {
  static const int modelInputSize = 224;
  static const int minSourceDimension = 64;
  static const int maxUploadDimension = 1024;
  static const int uploadJpegQuality = 85;
  static const int maxUploadBytes = 5 * 1024 * 1024; // Matches server 5 MB cap

  /// Quality thresholds (calibrated conservatively for handheld phone photos).
  static const double darkThreshold = 32.0;
  static const double overexposedThreshold = 238.0;
  static const double blurVarianceThreshold = 45.0;

  /// Directional motion-blur & color-cast thresholds (evidence from 147 PlantVillage
  /// leaves: Set A min d2=12.27 & min ratio=0.246, Set B min ratio=0.413, max B-R=0.157;
  /// motion blur k=15 has lap=84.6, min d2=3.6, ratio=0.048; cool cast has B-R=+0.181).
  static const double motionBlurMinD2Threshold = 12.0;
  static const double motionBlurRatioThreshold = 0.18;
  static const double coolCastBlueRedThreshold = 0.16;

  /// Evidence-based OOD image-distribution thresholds (147 PlantVillage leaves:
  /// Set A min ExG=0.206, Set B min ExG=0.156, max Lap=4738; UI screenshots:
  /// whiteFlat>=0.655 & flatPixel>=0.613; random noise: Lap=10106).
  static const double uiWhiteFlatThreshold = 0.62;
  static const double uiFlatPixelThreshold = 0.58;
  static const double lowFoliageExgThreshold = 0.08;
  static const double lowFoliageLeafHueThreshold = 0.20;

  /// Verified across 193 real leaves (Set A min=0.206, Set B min=0.156, PlantDoc min=0.078,
  /// E:lighting min=0.119 -> 0/193 false positives). Catches skin-tone portraits (ExG=0.005â€“0.013).
  static const double minimalGreenExgThreshold = 0.05;

  /// Phase 3A Option 1 threshold (`yellow_orange > 0.55` keeps chlorotic
  /// PotatoEarlyBlight4.JPG clean; `border_sat` and `exg_cb` removed to protect
  /// outdoor garden bokeh and central-necrosis leaves like PD-33 and PD-20).
  static const double yellowOrangeRiskThreshold = 0.55;

  static const double syntheticNoiseLapThreshold = 6500.0;
  static const double syntheticNoiseMinD2Threshold = 2000.0;

  /// Decodes, validates, checks image quality, builds the `[1, 224, 224, 3]`
  /// float32 RGB `[0..255]` tensor, and encodes a resized JPEG for upload.
  static PreprocessedPlantImage prepare(Uint8List rawBytes) {
    if (rawBytes.length < 32) {
      throw const InvalidImageException(
        'Selected file is empty or corrupted. Please choose another photo.',
      );
    }

    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw const InvalidImageException(
        'Unsupported or corrupted image file. Please select a valid JPG, PNG, or WebP photo.',
      );
    }

    // Apply EXIF orientation so portrait phone shots match upright leaves.
    final oriented = img.bakeOrientation(decoded);

    if (oriented.width < minSourceDimension ||
        oriented.height < minSourceDimension) {
      throw InvalidImageException(
        'Image resolution (${oriented.width}x${oriented.height}) is too small. '
        'Use a clearer photo of at least ${minSourceDimension}x$minSourceDimension pixels.',
      );
    }

    // Match training/validation preprocessing (`PIL.Image.resize((224, 224), BILINEAR)`):
    // apply EXIF orientation, then separable anti-aliased tent bilinear resize without
    // center cropping. (Neither `Interpolation.linear` — no AA on downsampling — nor
    // `Interpolation.average` — unweighted box-grid aliasing at 256->224 — matches PIL.)
    final modelImage = resizeBilinearAntiAliased(
      oriented,
      targetWidth: modelInputSize,
      targetHeight: modelInputSize,
    );

    final quality = assessQuality(modelImage, oriented.width, oriented.height);
    final tensor = buildModelTensor(modelImage);

    final uploadImage = _resizeForUpload(oriented);
    final jpegBytes = Uint8List.fromList(
      img.encodeJpg(uploadImage, quality: uploadJpegQuality),
    );
    if (jpegBytes.length > maxUploadBytes) {
      final smaller = img.encodeJpg(uploadImage, quality: 70);
      if (smaller.length > maxUploadBytes) {
        throw const InvalidImageException(
          'Compressed photo still exceeds 5 MB. Please select a smaller image.',
        );
      }
      return PreprocessedPlantImage(
        modelInput: tensor,
        uploadJpegBytes: Uint8List.fromList(smaller),
        quality: quality,
        inputWidth: modelInputSize,
        inputHeight: modelInputSize,
      );
    }

    return PreprocessedPlantImage(
      modelInput: tensor,
      uploadJpegBytes: jpegBytes,
      quality: quality,
      inputWidth: modelInputSize,
      inputHeight: modelInputSize,
    );
  }

  /// Kept for backward compatibility; [prepare] now uses direct bilinear
  /// `Resize(224, 224)` to match `plantvision_ml/src/dataset/dataset.py`.
  @Deprecated('Use direct resize via prepare() for training/inference parity.')
  static img.Image centerCropSquare(img.Image source) {
    final size = math.min(source.width, source.height);
    final offsetX = (source.width - size) ~/ 2;
    final offsetY = (source.height - size) ~/ 2;
    return img.copyCrop(
      source,
      x: offsetX,
      y: offsetY,
      width: size,
      height: size,
    );
  }

  /// Converts a 224x224 image to NHWC `Float32List` with raw RGB `[0.0, 255.0]`.
  ///
  /// Do NOT divide by 255 or apply ImageNet normalization here: the bundled FP16
  /// `plant_classifier.tflite` already embeds `((x / 255.0) - mean) / std`.
  static Float32List buildModelTensor(img.Image image224) {
    final buffer = Float32List(modelInputSize * modelInputSize * 3);
    var idx = 0;
    for (var y = 0; y < modelInputSize; y++) {
      for (var x = 0; x < modelInputSize; x++) {
        final pixel = image224.getPixel(x, y);
        buffer[idx++] = pixel.r.toDouble();
        buffer[idx++] = pixel.g.toDouble();
        buffer[idx++] = pixel.b.toDouble();
      }
    }
    return buffer;
  }

  /// Reshapes flat NHWC float32 values into a 4D Dart list `[1][224][224][3]`
  /// for interpreters expecting nested typed input tensors.
  static List<List<List<List<double>>>> to4DTensor(Float32List flat) {
    var idx = 0;
    return [
      List.generate(
        modelInputSize,
        (_) => List.generate(
          modelInputSize,
          (_) {
            final r = flat[idx++];
            final g = flat[idx++];
            final b = flat[idx++];
            return [r, g, b];
          },
          growable: false,
        ),
        growable: false,
      ),
    ];
  }

  /// Evaluates mean luminance and Laplacian edge variance on the 224x224 image.
  static ImageQualityReport assessQuality(
    img.Image image224,
    int originalWidth,
    int originalHeight,
  ) {
    final w = image224.width;
    final h = image224.height;
    final totalPixels = w * h;
    final luma = Float32List(totalPixels);
    var sumLuma = 0.0;
    var sumR = 0.0;
    var sumB = 0.0;
    var exgPosCount = 0;
    var leafHueCount = 0;
    var yellowOrangeCount = 0;
    var whiteFlatCount = 0;
    var centerExgSum = 0.0;
    var centerCount = 0;
    var borderExgSum = 0.0;
    var borderSatSum = 0.0;
    var borderCount = 0;
    final cMinX = w ~/ 4;
    final cMaxX = (w * 3) ~/ 4;
    final cMinY = h ~/ 4;
    final cMaxY = (h * 3) ~/ 4;

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final p = image224.getPixel(x, y);
        final r = p.r.toDouble();
        final g = p.g.toDouble();
        final b = p.b.toDouble();
        final yVal = 0.299 * r + 0.587 * g + 0.114 * b;
        luma[y * w + x] = yVal;
        sumLuma += yVal;
        sumR += r;
        sumB += b;

        final exgVal = (2.0 * g - r - b) / 255.0;
        if (exgVal > 0.04) exgPosCount++;
        final cmax = math.max(r, math.max(g, b));
        final cmin = math.min(r, math.min(g, b));
        final delta = cmax - cmin;
        final sat = cmax > 1e-6 ? delta / cmax : 0.0;
        final val = cmax / 255.0;
        final inCenter = x >= cMinX && x < cMaxX && y >= cMinY && y < cMaxY;
        if (inCenter) {
          centerExgSum += exgVal;
          centerCount++;
        } else {
          borderExgSum += exgVal;
          borderSatSum += sat;
          borderCount++;
        }
        if (sat < 0.08 && val > 0.85) whiteFlatCount++;
        if (delta > 1e-6 && val >= 0.12) {
          double hue;
          if (cmax == r) {
            hue = (60.0 * ((g - b) / delta)) % 360.0;
          } else if (cmax == g) {
            hue = 60.0 * ((b - r) / delta) + 120.0;
          } else {
            hue = 60.0 * ((r - g) / delta) + 240.0;
          }
          if (sat >= 0.18 && hue >= 22.0 && hue <= 165.0) leafHueCount++;
          if (sat >= 0.25 && val >= 0.20 && hue >= 15.0 && hue < 60.0) {
            yellowOrangeCount++;
          }
        }
      }
    }
    final meanLuma = sumLuma / totalPixels;

    var flatH = 0;
    var flatV = 0;
    for (var y = 0; y < h; y++) {
      final row = y * w;
      for (var x = 0; x < w - 1; x++) {
        if ((luma[row + x + 1] - luma[row + x]).abs() < 1.0) flatH++;
      }
    }
    for (var y = 0; y < h - 1; y++) {
      final row = y * w;
      for (var x = 0; x < w; x++) {
        if ((luma[row + w + x] - luma[row + x]).abs() < 1.0) flatV++;
      }
    }
    final flatRatio =
        0.5 * ((flatH / (h * (w - 1))) + (flatV / ((h - 1) * w)));

    var count = 0;
    var sum = 0.0;
    var sumSq = 0.0;
    var sumD2x = 0.0;
    var sumSqD2x = 0.0;
    var sumD2y = 0.0;
    var sumSqD2y = 0.0;
    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final c = luma[y * w + x];
        final d2x = luma[y * w + (x - 1)] - 2.0 * c + luma[y * w + (x + 1)];
        final d2y = luma[(y - 1) * w + x] - 2.0 * c + luma[(y + 1) * w + x];
        final lap = d2x + d2y;
        sum += lap;
        sumSq += lap * lap;
        sumD2x += d2x;
        sumSqD2x += d2x * d2x;
        sumD2y += d2y;
        sumSqD2y += d2y * d2y;
        count++;
      }
    }
    final meanLap = count > 0 ? sum / count : 0.0;
    final variance = count > 0 ? (sumSq / count) - (meanLap * meanLap) : 0.0;
    final meanD2x = count > 0 ? sumD2x / count : 0.0;
    final varD2x = count > 0 ? (sumSqD2x / count) - (meanD2x * meanD2x) : 0.0;
    final meanD2y = count > 0 ? sumD2y / count : 0.0;
    final varD2y = count > 0 ? (sumSqD2y / count) - (meanD2y * meanD2y) : 0.0;
    final minD2 = math.min(varD2x, varD2y);
    final maxD2 = math.max(varD2x, varD2y);
    final d2Ratio = maxD2 > 1e-6 ? minD2 / maxD2 : 0.0;
    final blueRedShift = ((sumB - sumR) / totalPixels) / 255.0;

    final isDark = meanLuma < darkThreshold;
    final isOverexp = meanLuma > overexposedThreshold;
    final isMotionBlurry =
        maxD2 > 1e-3 &&
        minD2 < motionBlurMinD2Threshold &&
        d2Ratio < motionBlurRatioThreshold;
    final isBlurry = variance < blurVarianceThreshold || isMotionBlurry;
    final isCoolCast = blueRedShift > coolCastBlueRedThreshold;
    final exgRatio = exgPosCount / totalPixels;
    final leafRatio = leafHueCount / totalPixels;
    final yellowOrangeRatio = yellowOrangeCount / totalPixels;
    final borderSatMean = borderCount > 0 ? borderSatSum / borderCount : 0.0;
    final exgCbDiff =
        (centerCount > 0 ? centerExgSum / centerCount : 0.0) -
        (borderCount > 0 ? borderExgSum / borderCount : 0.0);
    final whiteFlatRatio = whiteFlatCount / totalPixels;
    final isMinimalGreen = !isDark && exgRatio < minimalGreenExgThreshold;
    final hasFramingRisk = yellowOrangeRatio > yellowOrangeRiskThreshold;

    return ImageQualityReport(
      width: originalWidth,
      height: originalHeight,
      meanLuminance: meanLuma,
      laplacianVariance: variance,
      isTooDark: isDark,
      isOverexposed: isOverexp,
      isBlurry: isBlurry,
      exgPositiveRatio: exgRatio,
      leafHueRatio: leafRatio,
      whiteFlatRatio: whiteFlatRatio,
      flatPixelRatio: flatRatio,
      isLikelyUiOrBlank:
          whiteFlatRatio >= uiWhiteFlatThreshold &&
          flatRatio >= uiFlatPixelThreshold,
      isLowFoliage:
          !isDark &&
          exgRatio < lowFoliageExgThreshold &&
          leafRatio < lowFoliageLeafHueThreshold,
      isSyntheticNoise:
          variance > syntheticNoiseLapThreshold &&
          minD2 > syntheticNoiseMinD2Threshold,
      minAxisD2Variance: minD2,
      directionalD2Ratio: d2Ratio,
      isMotionBlurry: isMotionBlurry,
      blueRedShift: blueRedShift,
      isCoolCast: isCoolCast,
      borderSaturationMean: borderSatMean,
      yellowOrangeRatio: yellowOrangeRatio,
      exgCenterBorderDiff: exgCbDiff,
      isMinimalGreenFoliage: isMinimalGreen,
      hasFramingOrColorRisk: hasFramingRisk,
    );
  }


  /// Separable two-pass anti-aliased bilinear (tent-filter) resizer matching
  /// `PIL.Image.resize((W, H), Image.Resampling.BILINEAR)` within <= 1 LSB.
  ///
  /// Uses filter support `max(1.0, srcLen / dstLen)` so high-resolution camera
  /// photos (e.g. 1600x1148) are properly low-pass filtered before sampling,
  /// while modest resizes (e.g. 256x256 -> 224x224) stay smooth with zero
  /// integer-box grid artifacts.
  static img.Image resizeBilinearAntiAliased(
    img.Image source, {
    required int targetWidth,
    required int targetHeight,
  }) {
    final srcW = source.width;
    final srcH = source.height;
    if (srcW == targetWidth && srcH == targetHeight) return source;

    // Pass 1: horizontal resample (srcH x srcW -> srcH x targetWidth) in float32.
    final horiz = Float32List(srcH * targetWidth * 3);
    final hWeights = _buildTentWeights(srcW, targetWidth);
    for (var y = 0; y < srcH; y++) {
      final rowOut = y * targetWidth * 3;
      for (var ox = 0; ox < targetWidth; ox++) {
        final w = hWeights[ox];
        var r = 0.0;
        var g = 0.0;
        var b = 0.0;
        for (var i = 0; i < w.weights.length; i++) {
          final px = source.getPixel(w.start + i, y);
          final wt = w.weights[i];
          r += px.r * wt;
          g += px.g * wt;
          b += px.b * wt;
        }
        final idx = rowOut + ox * 3;
        horiz[idx] = r;
        horiz[idx + 1] = g;
        horiz[idx + 2] = b;
      }
    }

    // Pass 2: vertical resample (srcH x targetWidth -> targetHeight x targetWidth).
    final out = img.Image(width: targetWidth, height: targetHeight);
    final vWeights = _buildTentWeights(srcH, targetHeight);
    for (var oy = 0; oy < targetHeight; oy++) {
      final w = vWeights[oy];
      for (var ox = 0; ox < targetWidth; ox++) {
        var r = 0.0;
        var g = 0.0;
        var b = 0.0;
        for (var i = 0; i < w.weights.length; i++) {
          final srcIdx = ((w.start + i) * targetWidth + ox) * 3;
          final wt = w.weights[i];
          r += horiz[srcIdx] * wt;
          g += horiz[srcIdx + 1] * wt;
          b += horiz[srcIdx + 2] * wt;
        }
        out.setPixelRgb(
          ox,
          oy,
          r.round().clamp(0, 255),
          g.round().clamp(0, 255),
          b.round().clamp(0, 255),
        );
      }
    }
    return out;
  }

  static List<({int start, Float64List weights})> _buildTentWeights(
    int srcLen,
    int dstLen,
  ) {
    final scale = srcLen / dstLen;
    final filterScale = math.max(1.0, scale);
    final invScale = 1.0 / filterScale;
    final result = List<({int start, Float64List weights})>.generate(dstLen, (o) {
      final center = (o + 0.5) * scale;
      final xmin = (center - filterScale + 0.5).floor().clamp(0, srcLen - 1);
      final xmax = (center + filterScale + 0.5).floor().clamp(xmin + 1, srcLen);
      final count = xmax - xmin;
      final weights = Float64List(count);
      var sum = 0.0;
      for (var i = 0; i < count; i++) {
        final dist = (xmin + i + 0.5 - center).abs() * invScale;
        final w = dist < 1.0 ? 1.0 - dist : 0.0;
        weights[i] = w;
        sum += w;
      }
      if (sum > 0.0) {
        final invSum = 1.0 / sum;
        for (var i = 0; i < count; i++) {
          weights[i] *= invSum;
        }
      }
      return (start: xmin, weights: weights);
    });
    return result;
  }

  static img.Image _resizeForUpload(img.Image oriented) {
    final maxDim = math.max(oriented.width, oriented.height);
    if (maxDim <= maxUploadDimension) return oriented;
    if (oriented.width >= oriented.height) {
      return img.copyResize(oriented, width: maxUploadDimension);
    }
    return img.copyResize(oriented, height: maxUploadDimension);
  }
}
