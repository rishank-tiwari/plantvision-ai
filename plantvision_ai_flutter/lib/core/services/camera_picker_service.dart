import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Selected image payload returned by [CameraPickerService].
class PickedLeafImage {
  const PickedLeafImage({
    required this.bytes,
    required this.fileName,
    required this.fileExtension,
    required this.source,
  });

  final Uint8List bytes;
  final String fileName;
  final String fileExtension;
  final ImageSource source;
}

/// User-safe error raised when camera or gallery capture fails.
class CameraPickerException implements Exception {
  const CameraPickerException(this.message, {this.isPermissionDenied = false});

  final String message;
  final bool isPermissionDenied;

  @override
  String toString() => message;
}

/// Android-first camera capture and gallery image selection helper.
class CameraPickerService {
  CameraPickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Captures a new leaf photo using the Android camera.
  ///
  /// Returns `null` if the user cancels capture without taking a photo.
  Future<PickedLeafImage?> captureFromCamera() {
    return _pick(ImageSource.camera);
  }

  /// Selects an existing leaf photo from the Android gallery.
  ///
  /// Returns `null` if the user cancels the gallery picker.
  Future<PickedLeafImage?> pickFromGallery() {
    return _pick(ImageSource.gallery);
  }

  Future<PickedLeafImage?> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 92,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (file == null) return null;

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        throw const CameraPickerException(
          'Captured image was empty. Please try again.',
        );
      }

      final extension = _resolveExtension(file.name, file.mimeType);
      return PickedLeafImage(
        bytes: bytes,
        fileName: file.name,
        fileExtension: extension,
        source: source,
      );
    } on CameraPickerException {
      rethrow;
    } on PlatformException catch (e) {
      throw _mapPlatformException(e, source);
    } catch (_) {
      throw CameraPickerException(
        source == ImageSource.camera
            ? 'Unable to open the camera on this device. Try selecting a photo from your gallery.'
            : 'Unable to open the photo gallery. Please try again.',
      );
    }
  }

  static String _resolveExtension(String fileName, String? mimeType) {
    final dotIdx = fileName.lastIndexOf('.');
    if (dotIdx != -1 && dotIdx < fileName.length - 1) {
      final ext = fileName.substring(dotIdx + 1).toLowerCase();
      if (const {'jpg', 'jpeg', 'png', 'webp'}.contains(ext)) {
        return ext == 'jpeg' ? 'jpg' : ext;
      }
    }
    switch (mimeType?.toLowerCase()) {
      case 'image/png':
        return 'png';
      case 'image/webp':
        return 'webp';
      default:
        return 'jpg';
    }
  }

  static CameraPickerException _mapPlatformException(
    PlatformException e,
    ImageSource source,
  ) {
    final code = e.code.toLowerCase();
    if (code.contains('camera_access_denied')) {
      return const CameraPickerException(
        'Camera permission was denied. Enable Camera access in Android Settings to scan live leaves.',
        isPermissionDenied: true,
      );
    }
    if (code.contains('photo_access_denied') ||
        code.contains('read_external_storage')) {
      return const CameraPickerException(
        'Photo access permission was denied. Enable Photos/Media access in Android Settings.',
        isPermissionDenied: true,
      );
    }
    if (code.contains('no_available_camera')) {
      return const CameraPickerException(
        'No camera was detected on this device. Please select an image from the gallery instead.',
      );
    }
    if (code.contains('already_active')) {
      return const CameraPickerException(
        'Camera or gallery picker is already open.',
      );
    }
    return CameraPickerException(
      source == ImageSource.camera
          ? 'Camera error: ${e.message ?? e.code}.'
          : 'Gallery error: ${e.message ?? e.code}.',
    );
  }
}
