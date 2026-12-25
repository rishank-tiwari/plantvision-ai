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

  bool get hasQualityWarning => isTooDark || isOverexposed || isBlurry;

  String? get warningMessage {
    final reasons = <String>[];
    if (isTooDark) {
      reasons.add('Photo looks too dark—move to brighter indirect light.');
    }
    if (isOverexposed) {
      reasons.add('Photo looks overexposed—reduce harsh direct glare.');
    }
    if (isBlurry) {
      reasons.add(
        'Photo appears blurry or low-detail—hold steady and refocus on the leaf.',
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
  /// Values stay in `[0.0, 255.0]` because the bundled `MobileNetV3Small`
  /// (`mobilenet_int8.tflite`) contains internal `MUL (1/127.5)` + `ADD (-1.0)`
  /// preprocessing operators as `op[0]` and `op[1]`.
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

    final squareCrop = centerCropSquare(oriented);
    final modelImage = img.copyResize(
      squareCrop,
      width: modelInputSize,
      height: modelInputSize,
      interpolation: img.Interpolation.linear,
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

  /// Crops the largest centered square without stretching leaf proportions.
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
  /// Do NOT divide by 255 or 127.5 here: verified inside `mobilenet_int8.tflite`
  /// that `op[0]` multiplies by `1/127.5` and `op[1]` adds `-1.0`.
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
    final luma = Float32List(w * h);
    var sumLuma = 0.0;

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final p = image224.getPixel(x, y);
        final yVal = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
        luma[y * w + x] = yVal;
        sumLuma += yVal;
      }
    }
    final meanLuma = sumLuma / (w * h);

    // 3x3 discrete Laplacian variance on interior pixels.
    var count = 0;
    var sum = 0.0;
    var sumSq = 0.0;
    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final center = luma[y * w + x];
        final lap =
            luma[(y - 1) * w + x] +
            luma[(y + 1) * w + x] +
            luma[y * w + (x - 1)] +
            luma[y * w + (x + 1)] -
            4.0 * center;
        sum += lap;
        sumSq += lap * lap;
        count++;
      }
    }
    final meanLap = count > 0 ? sum / count : 0.0;
    final variance = count > 0 ? (sumSq / count) - (meanLap * meanLap) : 0.0;

    return ImageQualityReport(
      width: originalWidth,
      height: originalHeight,
      meanLuminance: meanLuma,
      laplacianVariance: variance,
      isTooDark: meanLuma < darkThreshold,
      isOverexposed: meanLuma > overexposedThreshold,
      isBlurry: variance < blurVarianceThreshold,
    );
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
