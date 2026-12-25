/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Upload metadata issued by the server for direct Serverpod File Storage uploads.
abstract class UploadTicket
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UploadTicket._({
    this.scanId,
    required this.uploadDescription,
    required this.storageId,
    required this.path,
    required this.maxFileSizeBytes,
    required this.allowedMimeTypes,
  });

  factory UploadTicket({
    int? scanId,
    required String uploadDescription,
    required String storageId,
    required String path,
    required int maxFileSizeBytes,
    required String allowedMimeTypes,
  }) = _UploadTicketImpl;

  factory UploadTicket.fromJson(Map<String, dynamic> jsonSerialization) {
    return UploadTicket(
      scanId: jsonSerialization['scanId'] as int?,
      uploadDescription: jsonSerialization['uploadDescription'] as String,
      storageId: jsonSerialization['storageId'] as String,
      path: jsonSerialization['path'] as String,
      maxFileSizeBytes: jsonSerialization['maxFileSizeBytes'] as int,
      allowedMimeTypes: jsonSerialization['allowedMimeTypes'] as String,
    );
  }

  /// Database id of the created pending PlantScan row.
  int? scanId;

  /// Signed upload description consumed by Serverpod FileUploader on the client.
  String uploadDescription;

  /// Serverpod storage bucket id (e.g., "private").
  String storageId;

  /// Server-generated object path scoped to the authenticated user.
  String path;

  /// Maximum permitted upload size in bytes.
  int maxFileSizeBytes;

  /// Comma-separated allowed MIME types.
  String allowedMimeTypes;

  /// Returns a shallow copy of this [UploadTicket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UploadTicket copyWith({
    int? scanId,
    String? uploadDescription,
    String? storageId,
    String? path,
    int? maxFileSizeBytes,
    String? allowedMimeTypes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UploadTicket',
      if (scanId != null) 'scanId': scanId,
      'uploadDescription': uploadDescription,
      'storageId': storageId,
      'path': path,
      'maxFileSizeBytes': maxFileSizeBytes,
      'allowedMimeTypes': allowedMimeTypes,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UploadTicket',
      if (scanId != null) 'scanId': scanId,
      'uploadDescription': uploadDescription,
      'storageId': storageId,
      'path': path,
      'maxFileSizeBytes': maxFileSizeBytes,
      'allowedMimeTypes': allowedMimeTypes,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UploadTicketImpl extends UploadTicket {
  _UploadTicketImpl({
    int? scanId,
    required String uploadDescription,
    required String storageId,
    required String path,
    required int maxFileSizeBytes,
    required String allowedMimeTypes,
  }) : super._(
         scanId: scanId,
         uploadDescription: uploadDescription,
         storageId: storageId,
         path: path,
         maxFileSizeBytes: maxFileSizeBytes,
         allowedMimeTypes: allowedMimeTypes,
       );

  /// Returns a shallow copy of this [UploadTicket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UploadTicket copyWith({
    Object? scanId = _Undefined,
    String? uploadDescription,
    String? storageId,
    String? path,
    int? maxFileSizeBytes,
    String? allowedMimeTypes,
  }) {
    return UploadTicket(
      scanId: scanId is int? ? scanId : this.scanId,
      uploadDescription: uploadDescription ?? this.uploadDescription,
      storageId: storageId ?? this.storageId,
      path: path ?? this.path,
      maxFileSizeBytes: maxFileSizeBytes ?? this.maxFileSizeBytes,
      allowedMimeTypes: allowedMimeTypes ?? this.allowedMimeTypes,
    );
  }
}
