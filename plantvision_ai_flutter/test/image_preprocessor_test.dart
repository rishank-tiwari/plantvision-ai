import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:plantvision_ai/core/services/image_preprocessor.dart';

Uint8List _encodeTestImage({
  required int width,
  required int height,
  required int r,
  required int g,
  required int b,
  bool checkerboard = false,
}) {
  final image = img.Image(width: width, height: height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      if (checkerboard && ((x ~/ 6) + (y ~/ 6)).isEven) {
        image.setPixelRgb(x, y, 20, 40, 20);
      } else {
        image.setPixelRgb(x, y, r, g, b);
      }
    }
  }
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  group('ImagePreprocessor', () {
    test(
      'produces [1, 224, 224, 3] raw float32 RGB in [0..255] without double-normalizing',
      () {
        final bytes = _encodeTestImage(
          width: 400,
          height: 300,
          r: 120,
          g: 180,
          b: 60,
          checkerboard: true,
        );

        final result = ImagePreprocessor.prepare(bytes);
        expect(result.inputWidth, 224);
        expect(result.inputHeight, 224);
        expect(result.modelInput.length, 224 * 224 * 3);

        // Verify raw RGB [0..255] range (FP16 model embeds ImageNet norm internally).
        final maxVal = result.modelInput.reduce((a, b) => a > b ? a : b);
        final minVal = result.modelInput.reduce((a, b) => a < b ? a : b);
        expect(minVal, greaterThanOrEqualTo(0.0));
        expect(maxVal, greaterThan(100.0));
        expect(maxVal, lessThanOrEqualTo(255.0));

        // Verify 4D tensor shape [1][224][224][3].
        final tensor4D = ImagePreprocessor.to4DTensor(result.modelInput);
        expect(tensor4D.length, 1);
        expect(tensor4D[0].length, 224);
        expect(tensor4D[0][0].length, 224);
        expect(tensor4D[0][0][0].length, 3);

        // Verify upload bytes are valid JPEG.
        expect(result.uploadJpegBytes[0], 0xFF);
        expect(result.uploadJpegBytes[1], 0xD8);
        expect(result.uploadJpegBytes[2], 0xFF);
      },
    );

    test('resizes oversized images to <= 1024px for upload', () {
      final bytes = _encodeTestImage(
        width: 1600,
        height: 1200,
        r: 80,
        g: 160,
        b: 70,
        checkerboard: true,
      );

      final result = ImagePreprocessor.prepare(bytes);
      final decodedUpload = img.decodeJpg(result.uploadJpegBytes);
      expect(decodedUpload, isNotNull);
      expect(decodedUpload!.width, lessThanOrEqualTo(1024));
      expect(decodedUpload.height, lessThanOrEqualTo(1024));
    });

    test('flags dark and flat/blurry images honestly', () {
      final darkFlat = _encodeTestImage(
        width: 240,
        height: 240,
        r: 10,
        g: 10,
        b: 10,
      );
      final darkResult = ImagePreprocessor.prepare(darkFlat);
      expect(darkResult.quality.isTooDark, isTrue);
      expect(darkResult.quality.isBlurry, isTrue);
      expect(darkResult.quality.hasQualityWarning, isTrue);
      expect(darkResult.quality.warningMessage, isNotNull);
    });

    test('flags sharp high-contrast image as clear', () {
      final sharp = _encodeTestImage(
        width: 300,
        height: 300,
        r: 90,
        g: 190,
        b: 85,
        checkerboard: true,
      );
      final result = ImagePreprocessor.prepare(sharp);
      expect(result.quality.isTooDark, isFalse);
      expect(result.quality.isOverexposed, isFalse);
      expect(result.quality.isBlurry, isFalse);
    });

    test('rejects invalid, empty, and tiny images', () {
      expect(
        () => ImagePreprocessor.prepare(Uint8List(8)),
        throwsA(isA<InvalidImageException>()),
      );
      expect(
        () => ImagePreprocessor.prepare(
          Uint8List.fromList(
            utf8.encode('<html>not an image file at all</html>'),
          ),
        ),
        throwsA(isA<InvalidImageException>()),
      );
      final tiny = _encodeTestImage(
        width: 32,
        height: 32,
        r: 100,
        g: 150,
        b: 100,
      );
      expect(
        () => ImagePreprocessor.prepare(tiny),
        throwsA(isA<InvalidImageException>()),
      );
    });
  });
}
