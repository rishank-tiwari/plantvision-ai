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

/// Single real prediction emitted by the on-device pretrained ML classifier.
abstract class MlPredictionDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MlPredictionDto._({
    required this.label,
    required this.confidence,
  });

  factory MlPredictionDto({
    required String label,
    required double confidence,
  }) = _MlPredictionDtoImpl;

  factory MlPredictionDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return MlPredictionDto(
      label: jsonSerialization['label'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
    );
  }

  /// Model label from the bundled labels.txt (never fabricated).
  String label;

  /// Softmax probability in range 0.0-1.0.
  double confidence;

  /// Returns a shallow copy of this [MlPredictionDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MlPredictionDto copyWith({
    String? label,
    double? confidence,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MlPredictionDto',
      'label': label,
      'confidence': confidence,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MlPredictionDto',
      'label': label,
      'confidence': confidence,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _MlPredictionDtoImpl extends MlPredictionDto {
  _MlPredictionDtoImpl({
    required String label,
    required double confidence,
  }) : super._(
         label: label,
         confidence: confidence,
       );

  /// Returns a shallow copy of this [MlPredictionDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MlPredictionDto copyWith({
    String? label,
    double? confidence,
  }) {
    return MlPredictionDto(
      label: label ?? this.label,
      confidence: confidence ?? this.confidence,
    );
  }
}
