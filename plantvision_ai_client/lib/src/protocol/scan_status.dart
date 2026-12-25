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

/// Lifecycle state of a plant scan request.
enum ScanStatus implements _isc.SerializableModel {
  pendingUpload,
  analyzing,
  completed,
  failed;

  static ScanStatus fromJson(String name) {
    switch (name) {
      case 'pendingUpload':
        return ScanStatus.pendingUpload;
      case 'analyzing':
        return ScanStatus.analyzing;
      case 'completed':
        return ScanStatus.completed;
      case 'failed':
        return ScanStatus.failed;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "ScanStatus"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
