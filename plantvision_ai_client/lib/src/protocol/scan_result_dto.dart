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
import 'package:plantvision_ai_client/src/protocol/protocol.dart' as _i41908go;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'health_issue_dto.dart' as _ii3qc46b;
import 'ml_prediction_dto.dart' as _i4op8b4j;
import 'plant_scan.dart' as _ixis1qey;

/// Full structured response for a completed or partial PlantScan.
abstract class ScanResultDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScanResultDto._({
    required this.scan,
    this.imageUrl,
    required this.mlPredictions,
    required this.issues,
    bool? hasMlAiConflict,
    this.conflictNote,
    bool? isLowConfidence,
    this.warningMessage,
  }) : hasMlAiConflict = hasMlAiConflict ?? false,
       isLowConfidence = isLowConfidence ?? false;

  factory ScanResultDto({
    required _ixis1qey.PlantScan scan,
    String? imageUrl,
    required List<_i4op8b4j.MlPredictionDto> mlPredictions,
    required List<_ii3qc46b.HealthIssueDto> issues,
    bool? hasMlAiConflict,
    String? conflictNote,
    bool? isLowConfidence,
    String? warningMessage,
  }) = _ScanResultDtoImpl;

  factory ScanResultDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScanResultDto(
      scan: _i41908go.Protocol().deserialize<_ixis1qey.PlantScan>(
        jsonSerialization['scan'],
      ),
      imageUrl: jsonSerialization['imageUrl'] as String?,
      mlPredictions: _i41908go.Protocol()
          .deserialize<List<_i4op8b4j.MlPredictionDto>>(
            jsonSerialization['mlPredictions'],
          ),
      issues: _i41908go.Protocol().deserialize<List<_ii3qc46b.HealthIssueDto>>(
        jsonSerialization['issues'],
      ),
      hasMlAiConflict: jsonSerialization['hasMlAiConflict'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['hasMlAiConflict'],
            ),
      conflictNote: jsonSerialization['conflictNote'] as String?,
      isLowConfidence: jsonSerialization['isLowConfidence'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['isLowConfidence'],
            ),
      warningMessage: jsonSerialization['warningMessage'] as String?,
    );
  }

  /// Persisted PlantScan record (with separated ML and AI columns).
  _ixis1qey.PlantScan scan;

  /// Temporary download URL for the private uploaded image, if available.
  String? imageUrl;

  /// Parsed real predictions from the on-device ML classifier.
  List<_i4op8b4j.MlPredictionDto> mlPredictions;

  /// Parsed structured visual health issues from Gemini Vision.
  List<_ii3qc46b.HealthIssueDto> issues;

  /// True when real ML and Gemini AI predictions disagree meaningfully.
  bool hasMlAiConflict;

  /// Honest explanation shown when ML and AI disagree.
  String? conflictNote;

  /// True when ML or AI confidence is low, unavailable, or non-plant detected.
  bool isLowConfidence;

  /// Actionable warning banner text (e.g., retake photo or retry AI later).
  String? warningMessage;

  /// Returns a shallow copy of this [ScanResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScanResultDto copyWith({
    _ixis1qey.PlantScan? scan,
    String? imageUrl,
    List<_i4op8b4j.MlPredictionDto>? mlPredictions,
    List<_ii3qc46b.HealthIssueDto>? issues,
    bool? hasMlAiConflict,
    String? conflictNote,
    bool? isLowConfidence,
    String? warningMessage,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScanResultDto',
      'scan': scan.toJson(),
      if (imageUrl != null) 'imageUrl': imageUrl,
      'mlPredictions': mlPredictions.toJson(valueToJson: (v) => v.toJson()),
      'issues': issues.toJson(valueToJson: (v) => v.toJson()),
      'hasMlAiConflict': hasMlAiConflict,
      if (conflictNote != null) 'conflictNote': conflictNote,
      'isLowConfidence': isLowConfidence,
      if (warningMessage != null) 'warningMessage': warningMessage,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScanResultDto',
      'scan': scan.toJsonForProtocol(),
      if (imageUrl != null) 'imageUrl': imageUrl,
      'mlPredictions': mlPredictions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'issues': issues.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'hasMlAiConflict': hasMlAiConflict,
      if (conflictNote != null) 'conflictNote': conflictNote,
      'isLowConfidence': isLowConfidence,
      if (warningMessage != null) 'warningMessage': warningMessage,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ScanResultDtoImpl extends ScanResultDto {
  _ScanResultDtoImpl({
    required _ixis1qey.PlantScan scan,
    String? imageUrl,
    required List<_i4op8b4j.MlPredictionDto> mlPredictions,
    required List<_ii3qc46b.HealthIssueDto> issues,
    bool? hasMlAiConflict,
    String? conflictNote,
    bool? isLowConfidence,
    String? warningMessage,
  }) : super._(
         scan: scan,
         imageUrl: imageUrl,
         mlPredictions: mlPredictions,
         issues: issues,
         hasMlAiConflict: hasMlAiConflict,
         conflictNote: conflictNote,
         isLowConfidence: isLowConfidence,
         warningMessage: warningMessage,
       );

  /// Returns a shallow copy of this [ScanResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScanResultDto copyWith({
    _ixis1qey.PlantScan? scan,
    Object? imageUrl = _Undefined,
    List<_i4op8b4j.MlPredictionDto>? mlPredictions,
    List<_ii3qc46b.HealthIssueDto>? issues,
    bool? hasMlAiConflict,
    Object? conflictNote = _Undefined,
    bool? isLowConfidence,
    Object? warningMessage = _Undefined,
  }) {
    return ScanResultDto(
      scan: scan ?? this.scan.copyWith(),
      imageUrl: imageUrl is String? ? imageUrl : this.imageUrl,
      mlPredictions:
          mlPredictions ??
          this.mlPredictions.map((e0) => e0.copyWith()).toList(),
      issues: issues ?? this.issues.map((e0) => e0.copyWith()).toList(),
      hasMlAiConflict: hasMlAiConflict ?? this.hasMlAiConflict,
      conflictNote: conflictNote is String? ? conflictNote : this.conflictNote,
      isLowConfidence: isLowConfidence ?? this.isLowConfidence,
      warningMessage: warningMessage is String?
          ? warningMessage
          : this.warningMessage,
    );
  }
}
