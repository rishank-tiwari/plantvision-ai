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
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'ai_status.dart' as _idsjcs1s;
import 'health_status.dart' as _iobfad41;
import 'ml_status.dart' as _iq8r87im;
import 'scan_status.dart' as _ihifvmta;

/// A plant scan combining on-device ML identification and Gemini Vision analysis.
abstract class PlantScan
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PlantScan._({
    this.id,
    required this.authUserId,
    this.authUser,
    this.plantId,
    String? imageStorageId,
    required this.imagePath,
    _iq8r87im.MlStatus? mlStatus,
    this.mlModelName,
    this.mlModelVersion,
    this.mlTopLabel,
    this.mlConfidence,
    this.mlTopPredictionsJson,
    _idsjcs1s.AiStatus? aiStatus,
    this.aiModelName,
    this.commonName,
    this.scientificName,
    this.family,
    bool? isPlantDetected,
    this.healthScore,
    _iobfad41.HealthStatus? healthStatus,
    this.aiSummary,
    this.detectedIssuesJson,
    this.preventionTips,
    this.careWatering,
    this.careLight,
    this.careSoil,
    this.careHumidity,
    this.careToxicity,
    this.imageQualityNotes,
    _ihifvmta.ScanStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : imageStorageId = imageStorageId ?? 'private',
       mlStatus = mlStatus ?? _iq8r87im.MlStatus.unavailable,
       aiStatus = aiStatus ?? _idsjcs1s.AiStatus.unavailable,
       isPlantDetected = isPlantDetected ?? true,
       healthStatus = healthStatus ?? _iobfad41.HealthStatus.unknown,
       status = status ?? _ihifvmta.ScanStatus.pendingUpload,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory PlantScan({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    int? plantId,
    String? imageStorageId,
    required String imagePath,
    _iq8r87im.MlStatus? mlStatus,
    String? mlModelName,
    String? mlModelVersion,
    String? mlTopLabel,
    double? mlConfidence,
    String? mlTopPredictionsJson,
    _idsjcs1s.AiStatus? aiStatus,
    String? aiModelName,
    String? commonName,
    String? scientificName,
    String? family,
    bool? isPlantDetected,
    int? healthScore,
    _iobfad41.HealthStatus? healthStatus,
    String? aiSummary,
    String? detectedIssuesJson,
    String? preventionTips,
    String? careWatering,
    String? careLight,
    String? careSoil,
    String? careHumidity,
    String? careToxicity,
    String? imageQualityNotes,
    _ihifvmta.ScanStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _PlantScanImpl;

  factory PlantScan.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlantScan(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _i41908go.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['authUser'],
            ),
      plantId: jsonSerialization['plantId'] as int?,
      imageStorageId: jsonSerialization['imageStorageId'] as String?,
      imagePath: jsonSerialization['imagePath'] as String,
      mlStatus: jsonSerialization['mlStatus'] == null
          ? null
          : _iq8r87im.MlStatus.fromJson(
              (jsonSerialization['mlStatus'] as String),
            ),
      mlModelName: jsonSerialization['mlModelName'] as String?,
      mlModelVersion: jsonSerialization['mlModelVersion'] as String?,
      mlTopLabel: jsonSerialization['mlTopLabel'] as String?,
      mlConfidence: (jsonSerialization['mlConfidence'] as num?)?.toDouble(),
      mlTopPredictionsJson:
          jsonSerialization['mlTopPredictionsJson'] as String?,
      aiStatus: jsonSerialization['aiStatus'] == null
          ? null
          : _idsjcs1s.AiStatus.fromJson(
              (jsonSerialization['aiStatus'] as String),
            ),
      aiModelName: jsonSerialization['aiModelName'] as String?,
      commonName: jsonSerialization['commonName'] as String?,
      scientificName: jsonSerialization['scientificName'] as String?,
      family: jsonSerialization['family'] as String?,
      isPlantDetected: jsonSerialization['isPlantDetected'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['isPlantDetected'],
            ),
      healthScore: jsonSerialization['healthScore'] as int?,
      healthStatus: jsonSerialization['healthStatus'] == null
          ? null
          : _iobfad41.HealthStatus.fromJson(
              (jsonSerialization['healthStatus'] as String),
            ),
      aiSummary: jsonSerialization['aiSummary'] as String?,
      detectedIssuesJson: jsonSerialization['detectedIssuesJson'] as String?,
      preventionTips: jsonSerialization['preventionTips'] as String?,
      careWatering: jsonSerialization['careWatering'] as String?,
      careLight: jsonSerialization['careLight'] as String?,
      careSoil: jsonSerialization['careSoil'] as String?,
      careHumidity: jsonSerialization['careHumidity'] as String?,
      careToxicity: jsonSerialization['careToxicity'] as String?,
      imageQualityNotes: jsonSerialization['imageQualityNotes'] as String?,
      status: jsonSerialization['status'] == null
          ? null
          : _ihifvmta.ScanStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  /// The authenticated user who submitted this scan.
  _iacc.AuthUser? authUser;

  /// Optional link to a tracked plant in the user's journal.
  int? plantId;

  /// Serverpod storage bucket id storing the uploaded image.
  String imageStorageId;

  /// Server-scoped storage path for the uploaded leaf photo.
  String imagePath;

  /// Status of the on-device pretrained ML classifier.
  _iq8r87im.MlStatus mlStatus;

  /// Identifier of the on-device ML model (e.g., MobileNetV3 / EfficientNet-Lite).
  String? mlModelName;

  /// Version tag of the on-device ML model.
  String? mlModelVersion;

  /// Top predicted label from the on-device ML classifier (null if unavailable).
  String? mlTopLabel;

  /// Top predicted softmax probability (0.0-1.0) from on-device ML.
  double? mlConfidence;

  /// JSON array of top real ML predictions [{label, confidence}].
  String? mlTopPredictionsJson;

  /// Status of the server-side Gemini Vision visual analysis.
  _idsjcs1s.AiStatus aiStatus;

  /// Gemini model id used for visual explanation (e.g., gemini-3.8-flash).
  String? aiModelName;

  /// Common species name returned or confirmed by AI visual analysis.
  String? commonName;

  /// Scientific name returned by AI visual analysis.
  String? scientificName;

  /// Botanical family returned by AI visual analysis.
  String? family;

  /// Whether a plant was detected in the photo.
  bool isPlantDetected;

  /// Health score (0-100) from AI visual health assessment.
  int? healthScore;

  /// Health classification from AI visual health assessment.
  _iobfad41.HealthStatus healthStatus;

  /// Concise AI explanation of the plant and visible condition.
  String? aiSummary;

  /// JSON array of structured detected issues [{name, category, severity, confidence, symptoms, treatment}].
  String? detectedIssuesJson;

  /// AI-provided prevention and recovery guidance.
  String? preventionTips;

  /// Care guide: watering instructions.
  String? careWatering;

  /// Care guide: light requirements.
  String? careLight;

  /// Care guide: soil preferences.
  String? careSoil;

  /// Care guide: humidity guidance.
  String? careHumidity;

  /// Care guide: pet/human toxicity note.
  String? careToxicity;

  /// Optional note on blur, framing, or lighting quality.
  String? imageQualityNotes;

  /// Lifecycle status of this scan.
  _ihifvmta.ScanStatus status;

  /// Record creation timestamp.
  DateTime createdAt;

  /// Last modification timestamp.
  DateTime updatedAt;

  /// Returns a shallow copy of this [PlantScan]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PlantScan copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedPlantScan$authUser(),
    int? plantId,
    String? imageStorageId,
    String? imagePath,
    _iq8r87im.MlStatus? mlStatus,
    String? mlModelName,
    String? mlModelVersion,
    String? mlTopLabel,
    double? mlConfidence,
    String? mlTopPredictionsJson,
    _idsjcs1s.AiStatus? aiStatus,
    String? aiModelName,
    String? commonName,
    String? scientificName,
    String? family,
    bool? isPlantDetected,
    int? healthScore,
    _iobfad41.HealthStatus? healthStatus,
    String? aiSummary,
    String? detectedIssuesJson,
    String? preventionTips,
    String? careWatering,
    String? careLight,
    String? careSoil,
    String? careHumidity,
    String? careToxicity,
    String? imageQualityNotes,
    _ihifvmta.ScanStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlantScan',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      if (plantId != null) 'plantId': plantId,
      'imageStorageId': imageStorageId,
      'imagePath': imagePath,
      'mlStatus': mlStatus.toJson(),
      if (mlModelName != null) 'mlModelName': mlModelName,
      if (mlModelVersion != null) 'mlModelVersion': mlModelVersion,
      if (mlTopLabel != null) 'mlTopLabel': mlTopLabel,
      if (mlConfidence != null) 'mlConfidence': mlConfidence,
      if (mlTopPredictionsJson != null)
        'mlTopPredictionsJson': mlTopPredictionsJson,
      'aiStatus': aiStatus.toJson(),
      if (aiModelName != null) 'aiModelName': aiModelName,
      if (commonName != null) 'commonName': commonName,
      if (scientificName != null) 'scientificName': scientificName,
      if (family != null) 'family': family,
      'isPlantDetected': isPlantDetected,
      if (healthScore != null) 'healthScore': healthScore,
      'healthStatus': healthStatus.toJson(),
      if (aiSummary != null) 'aiSummary': aiSummary,
      if (detectedIssuesJson != null) 'detectedIssuesJson': detectedIssuesJson,
      if (preventionTips != null) 'preventionTips': preventionTips,
      if (careWatering != null) 'careWatering': careWatering,
      if (careLight != null) 'careLight': careLight,
      if (careSoil != null) 'careSoil': careSoil,
      if (careHumidity != null) 'careHumidity': careHumidity,
      if (careToxicity != null) 'careToxicity': careToxicity,
      if (imageQualityNotes != null) 'imageQualityNotes': imageQualityNotes,
      'status': status.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlantScan',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      if (plantId != null) 'plantId': plantId,
      'imageStorageId': imageStorageId,
      'imagePath': imagePath,
      'mlStatus': mlStatus.toJson(),
      if (mlModelName != null) 'mlModelName': mlModelName,
      if (mlModelVersion != null) 'mlModelVersion': mlModelVersion,
      if (mlTopLabel != null) 'mlTopLabel': mlTopLabel,
      if (mlConfidence != null) 'mlConfidence': mlConfidence,
      if (mlTopPredictionsJson != null)
        'mlTopPredictionsJson': mlTopPredictionsJson,
      'aiStatus': aiStatus.toJson(),
      if (aiModelName != null) 'aiModelName': aiModelName,
      if (commonName != null) 'commonName': commonName,
      if (scientificName != null) 'scientificName': scientificName,
      if (family != null) 'family': family,
      'isPlantDetected': isPlantDetected,
      if (healthScore != null) 'healthScore': healthScore,
      'healthStatus': healthStatus.toJson(),
      if (aiSummary != null) 'aiSummary': aiSummary,
      if (detectedIssuesJson != null) 'detectedIssuesJson': detectedIssuesJson,
      if (preventionTips != null) 'preventionTips': preventionTips,
      if (careWatering != null) 'careWatering': careWatering,
      if (careLight != null) 'careLight': careLight,
      if (careSoil != null) 'careSoil': careSoil,
      if (careHumidity != null) 'careHumidity': careHumidity,
      if (careToxicity != null) 'careToxicity': careToxicity,
      if (imageQualityNotes != null) 'imageQualityNotes': imageQualityNotes,
      'status': status.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPlantScan$authUser extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedPlantScan$authUser();
}

class _PlantScanImpl extends PlantScan {
  _PlantScanImpl({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    int? plantId,
    String? imageStorageId,
    required String imagePath,
    _iq8r87im.MlStatus? mlStatus,
    String? mlModelName,
    String? mlModelVersion,
    String? mlTopLabel,
    double? mlConfidence,
    String? mlTopPredictionsJson,
    _idsjcs1s.AiStatus? aiStatus,
    String? aiModelName,
    String? commonName,
    String? scientificName,
    String? family,
    bool? isPlantDetected,
    int? healthScore,
    _iobfad41.HealthStatus? healthStatus,
    String? aiSummary,
    String? detectedIssuesJson,
    String? preventionTips,
    String? careWatering,
    String? careLight,
    String? careSoil,
    String? careHumidity,
    String? careToxicity,
    String? imageQualityNotes,
    _ihifvmta.ScanStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         authUser: authUser,
         plantId: plantId,
         imageStorageId: imageStorageId,
         imagePath: imagePath,
         mlStatus: mlStatus,
         mlModelName: mlModelName,
         mlModelVersion: mlModelVersion,
         mlTopLabel: mlTopLabel,
         mlConfidence: mlConfidence,
         mlTopPredictionsJson: mlTopPredictionsJson,
         aiStatus: aiStatus,
         aiModelName: aiModelName,
         commonName: commonName,
         scientificName: scientificName,
         family: family,
         isPlantDetected: isPlantDetected,
         healthScore: healthScore,
         healthStatus: healthStatus,
         aiSummary: aiSummary,
         detectedIssuesJson: detectedIssuesJson,
         preventionTips: preventionTips,
         careWatering: careWatering,
         careLight: careLight,
         careSoil: careSoil,
         careHumidity: careHumidity,
         careToxicity: careToxicity,
         imageQualityNotes: imageQualityNotes,
         status: status,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [PlantScan]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PlantScan copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedPlantScan$authUser(),
    Object? plantId = _Undefined,
    String? imageStorageId,
    String? imagePath,
    _iq8r87im.MlStatus? mlStatus,
    Object? mlModelName = _Undefined,
    Object? mlModelVersion = _Undefined,
    Object? mlTopLabel = _Undefined,
    Object? mlConfidence = _Undefined,
    Object? mlTopPredictionsJson = _Undefined,
    _idsjcs1s.AiStatus? aiStatus,
    Object? aiModelName = _Undefined,
    Object? commonName = _Undefined,
    Object? scientificName = _Undefined,
    Object? family = _Undefined,
    bool? isPlantDetected,
    Object? healthScore = _Undefined,
    _iobfad41.HealthStatus? healthStatus,
    Object? aiSummary = _Undefined,
    Object? detectedIssuesJson = _Undefined,
    Object? preventionTips = _Undefined,
    Object? careWatering = _Undefined,
    Object? careLight = _Undefined,
    Object? careSoil = _Undefined,
    Object? careHumidity = _Undefined,
    Object? careToxicity = _Undefined,
    Object? imageQualityNotes = _Undefined,
    _ihifvmta.ScanStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PlantScan(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      authUser: authUser is _isc.UndefinedSentinel
          ? this.authUser?.copyWith()
          : authUser,
      plantId: plantId is int? ? plantId : this.plantId,
      imageStorageId: imageStorageId ?? this.imageStorageId,
      imagePath: imagePath ?? this.imagePath,
      mlStatus: mlStatus ?? this.mlStatus,
      mlModelName: mlModelName is String? ? mlModelName : this.mlModelName,
      mlModelVersion: mlModelVersion is String?
          ? mlModelVersion
          : this.mlModelVersion,
      mlTopLabel: mlTopLabel is String? ? mlTopLabel : this.mlTopLabel,
      mlConfidence: mlConfidence is double? ? mlConfidence : this.mlConfidence,
      mlTopPredictionsJson: mlTopPredictionsJson is String?
          ? mlTopPredictionsJson
          : this.mlTopPredictionsJson,
      aiStatus: aiStatus ?? this.aiStatus,
      aiModelName: aiModelName is String? ? aiModelName : this.aiModelName,
      commonName: commonName is String? ? commonName : this.commonName,
      scientificName: scientificName is String?
          ? scientificName
          : this.scientificName,
      family: family is String? ? family : this.family,
      isPlantDetected: isPlantDetected ?? this.isPlantDetected,
      healthScore: healthScore is int? ? healthScore : this.healthScore,
      healthStatus: healthStatus ?? this.healthStatus,
      aiSummary: aiSummary is String? ? aiSummary : this.aiSummary,
      detectedIssuesJson: detectedIssuesJson is String?
          ? detectedIssuesJson
          : this.detectedIssuesJson,
      preventionTips: preventionTips is String?
          ? preventionTips
          : this.preventionTips,
      careWatering: careWatering is String? ? careWatering : this.careWatering,
      careLight: careLight is String? ? careLight : this.careLight,
      careSoil: careSoil is String? ? careSoil : this.careSoil,
      careHumidity: careHumidity is String? ? careHumidity : this.careHumidity,
      careToxicity: careToxicity is String? ? careToxicity : this.careToxicity,
      imageQualityNotes: imageQualityNotes is String?
          ? imageQualityNotes
          : this.imageQualityNotes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
