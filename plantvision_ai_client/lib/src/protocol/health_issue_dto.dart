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

/// Structured visual plant health issue identified by Gemini Vision analysis.
abstract class HealthIssueDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  HealthIssueDto._({
    required this.name,
    required this.category,
    required this.severity,
    required this.confidence,
    required this.symptoms,
    required this.treatment,
  });

  factory HealthIssueDto({
    required String name,
    required String category,
    required String severity,
    required double confidence,
    required String symptoms,
    required String treatment,
  }) = _HealthIssueDtoImpl;

  factory HealthIssueDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return HealthIssueDto(
      name: jsonSerialization['name'] as String,
      category: jsonSerialization['category'] as String,
      severity: jsonSerialization['severity'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
      symptoms: jsonSerialization['symptoms'] as String,
      treatment: jsonSerialization['treatment'] as String,
    );
  }

  /// Concise issue title (e.g., "Possible chlorosis" or "Leaf spot lesions").
  String name;

  /// Issue category (disease, pest, nutrient, watering, light, physical, unknown).
  String category;

  /// Severity hint ("low", "moderate", "high").
  String severity;

  /// Visual confidence estimate (0.0-1.0).
  double confidence;

  /// Observed visual symptoms described from the photo.
  String symptoms;

  /// Safe, practical next steps for the user.
  String treatment;

  /// Returns a shallow copy of this [HealthIssueDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HealthIssueDto copyWith({
    String? name,
    String? category,
    String? severity,
    double? confidence,
    String? symptoms,
    String? treatment,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HealthIssueDto',
      'name': name,
      'category': category,
      'severity': severity,
      'confidence': confidence,
      'symptoms': symptoms,
      'treatment': treatment,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HealthIssueDto',
      'name': name,
      'category': category,
      'severity': severity,
      'confidence': confidence,
      'symptoms': symptoms,
      'treatment': treatment,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _HealthIssueDtoImpl extends HealthIssueDto {
  _HealthIssueDtoImpl({
    required String name,
    required String category,
    required String severity,
    required double confidence,
    required String symptoms,
    required String treatment,
  }) : super._(
         name: name,
         category: category,
         severity: severity,
         confidence: confidence,
         symptoms: symptoms,
         treatment: treatment,
       );

  /// Returns a shallow copy of this [HealthIssueDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HealthIssueDto copyWith({
    String? name,
    String? category,
    String? severity,
    double? confidence,
    String? symptoms,
    String? treatment,
  }) {
    return HealthIssueDto(
      name: name ?? this.name,
      category: category ?? this.category,
      severity: severity ?? this.severity,
      confidence: confidence ?? this.confidence,
      symptoms: symptoms ?? this.symptoms,
      treatment: treatment ?? this.treatment,
    );
  }
}
