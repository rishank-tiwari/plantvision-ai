import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Server-side helper for validating and managing PlantVision AI image uploads
/// in Serverpod File Storage.
class UploadService {
  static const String privateStorageId = 'private';
  static const String publicStorageId = 'public';
  static const int maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const int minFileSizeBytes = 32;

  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};
  static const String allowedMimeTypesHeader =
      'image/jpeg,image/png,image/webp';

  static const Uuid _uuid = Uuid();

  /// Normalizes and validates a requested file extension.
  static String normalizeExtension(String rawExtension) {
    final cleaned = rawExtension.trim().toLowerCase().replaceFirst('.', '');
    if (!allowedExtensions.contains(cleaned)) {
      throw AppException(
        code: 'INVALID_FILE_TYPE',
        message:
            'Unsupported image format. Allowed formats: JPG, JPEG, PNG, WebP.',
      );
    }
    return cleaned == 'jpeg' ? 'jpg' : cleaned;
  }

  /// Generates a trusted, user-scoped object path. Never accepts client paths.
  static String buildPrivateScanPath(UuidValue authUserId, String extension) {
    final normalized = normalizeExtension(extension);
    final fileId = _uuid.v7();
    return 'scans/$authUserId/$fileId.$normalized';
  }

  /// Inspects magic bytes to confirm actual image MIME type and enforce size bounds.
  static String validateImageBytes(Uint8List bytes) {
    if (bytes.length < minFileSizeBytes) {
      throw AppException(
        code: 'INVALID_IMAGE',
        message: 'The uploaded image is empty or corrupted.',
      );
    }
    if (bytes.length > maxFileSizeBytes) {
      throw AppException(
        code: 'IMAGE_TOO_LARGE',
        message:
            'Image exceeds the 5 MB limit. Please capture a smaller photo.',
      );
    }

    final mimeType = detectImageMimeType(bytes);
    if (mimeType == null) {
      throw AppException(
        code: 'INVALID_IMAGE',
        message: 'The uploaded file is not a valid JPEG, PNG, or WebP image.',
      );
    }
    return mimeType;
  }

  /// Detects JPEG, PNG, or WebP format solely from file magic bytes.
  static String? detectImageMimeType(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return 'image/png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    return null;
  }

  /// Issues a direct upload description for the private bucket.
  static Future<String> createPrivateUploadDescription(
    Session session,
    String path,
  ) async {
    final description = await session.storage.createUploadDescription(
      storageId: privateStorageId,
      path: path,
    );
    if (description.isEmpty) {
      throw AppException(
        code: 'UPLOAD_INIT_FAILED',
        message: 'Could not initialize image upload. Please try again.',
      );
    }
    return description;
  }

  /// Verifies upload completion and retrieves raw bytes from storage.
  static Future<Uint8List> verifyAndReadPrivateImage(
    Session session,
    String path,
  ) async {
    var verified = await session.storage.verifyUpload(
      storageId: privateStorageId,
      path: path,
    );
    if (!verified) {
      // Allow already-verified files (e.g., retrying analysis after transient AI failure).
      verified = await session.storage.fileExists(
        storageId: privateStorageId,
        path: path,
      );
    }
    if (!verified) {
      throw AppException(
        code: 'UPLOAD_NOT_FOUND',
        message:
            'Uploaded image could not be verified. Please upload the photo again.',
      );
    }

    final byteData = await session.storage.retrieveFile(
      storageId: privateStorageId,
      path: path,
    );

    return byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
  }

  /// Returns a temporary signed URL for a private scan image, or null on failure.
  static Future<String?> tryGetTemporaryImageUrl(
    Session session,
    String storageId,
    String path,
  ) async {
    try {
      final uri = await session.storage.temporaryDownloadUrl(
        storageId: storageId,
        path: path,
      );
      return uri.toString();
    } catch (e, st) {
      session.log(
        'Failed to create temporary download URL for path=$path: $e',
        level: LogLevel.warning,
        stackTrace: st,
      );
      return null;
    }
  }

  /// Best-effort deletion of a stored image (never throws).
  static Future<void> tryDeleteFile(
    Session session,
    String storageId,
    String path,
  ) async {
    try {
      await session.storage.deleteFile(
        storageId: storageId,
        path: path,
      );
    } catch (e, st) {
      session.log(
        'Failed to delete stored file ($storageId/$path): $e',
        level: LogLevel.warning,
        stackTrace: st,
      );
    }
  }
}
