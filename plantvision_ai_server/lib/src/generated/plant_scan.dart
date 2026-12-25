/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:plantvision_ai_server/src/generated/protocol.dart' as _iiix0863;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'ai_status.dart' as _idsjcs1s;
import 'health_status.dart' as _iobfad41;
import 'ml_status.dart' as _iq8r87im;
import 'scan_status.dart' as _ihifvmta;

/// A plant scan combining on-device ML identification and Gemini Vision analysis.
abstract class PlantScan
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
    required _is.UuidValue authUserId,
    _iacs.AuthUser? authUser,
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
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _iiix0863.Protocol().deserialize<_iacs.AuthUser>(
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
          : _is.BoolJsonExtension.fromJson(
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
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = PlantScanTable();

  static const db = PlantScanRepository._();

  @override
  int? id;

  _is.UuidValue authUserId;

  /// The authenticated user who submitted this scan.
  _iacs.AuthUser? authUser;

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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PlantScan]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PlantScan copyWith({
    int? id,
    _is.UuidValue? authUserId,
    _iacs.AuthUser? authUser = const _UndefinedPlantScan$authUser(),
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

  static PlantScanInclude include({_iacs.AuthUserInclude? authUser}) {
    return PlantScanInclude._(authUser: authUser);
  }

  static PlantScanIncludeList includeList({
    _is.WhereExpressionBuilder<PlantScanTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlantScanTable>? orderBy,
    _is.OrderByListBuilder<PlantScanTable>? orderByList,
    PlantScanInclude? include,
  }) {
    return PlantScanIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PlantScan.t),
      orderByList: orderByList?.call(PlantScan.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPlantScan$authUser extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedPlantScan$authUser();
}

class _PlantScanImpl extends PlantScan {
  _PlantScanImpl({
    int? id,
    required _is.UuidValue authUserId,
    _iacs.AuthUser? authUser,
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
  @_is.useResult
  @override
  PlantScan copyWith({
    Object? id = _Undefined,
    _is.UuidValue? authUserId,
    _iacs.AuthUser? authUser = const _UndefinedPlantScan$authUser(),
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
      authUser: authUser is _is.UndefinedSentinel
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

class PlantScanUpdateTable extends _is.UpdateTable<PlantScanTable> {
  PlantScanUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<int, int> plantId(int? value) => _is.ColumnValue(
    table.plantId,
    value,
  );

  _is.ColumnValue<String, String> imageStorageId(String value) =>
      _is.ColumnValue(
        table.imageStorageId,
        value,
      );

  _is.ColumnValue<String, String> imagePath(String value) => _is.ColumnValue(
    table.imagePath,
    value,
  );

  _is.ColumnValue<_iq8r87im.MlStatus, _iq8r87im.MlStatus> mlStatus(
    _iq8r87im.MlStatus value,
  ) => _is.ColumnValue(
    table.mlStatus,
    value,
  );

  _is.ColumnValue<String, String> mlModelName(String? value) => _is.ColumnValue(
    table.mlModelName,
    value,
  );

  _is.ColumnValue<String, String> mlModelVersion(String? value) =>
      _is.ColumnValue(
        table.mlModelVersion,
        value,
      );

  _is.ColumnValue<String, String> mlTopLabel(String? value) => _is.ColumnValue(
    table.mlTopLabel,
    value,
  );

  _is.ColumnValue<double, double> mlConfidence(double? value) =>
      _is.ColumnValue(
        table.mlConfidence,
        value,
      );

  _is.ColumnValue<String, String> mlTopPredictionsJson(String? value) =>
      _is.ColumnValue(
        table.mlTopPredictionsJson,
        value,
      );

  _is.ColumnValue<_idsjcs1s.AiStatus, _idsjcs1s.AiStatus> aiStatus(
    _idsjcs1s.AiStatus value,
  ) => _is.ColumnValue(
    table.aiStatus,
    value,
  );

  _is.ColumnValue<String, String> aiModelName(String? value) => _is.ColumnValue(
    table.aiModelName,
    value,
  );

  _is.ColumnValue<String, String> commonName(String? value) => _is.ColumnValue(
    table.commonName,
    value,
  );

  _is.ColumnValue<String, String> scientificName(String? value) =>
      _is.ColumnValue(
        table.scientificName,
        value,
      );

  _is.ColumnValue<String, String> family(String? value) => _is.ColumnValue(
    table.family,
    value,
  );

  _is.ColumnValue<bool, bool> isPlantDetected(bool value) => _is.ColumnValue(
    table.isPlantDetected,
    value,
  );

  _is.ColumnValue<int, int> healthScore(int? value) => _is.ColumnValue(
    table.healthScore,
    value,
  );

  _is.ColumnValue<_iobfad41.HealthStatus, _iobfad41.HealthStatus> healthStatus(
    _iobfad41.HealthStatus value,
  ) => _is.ColumnValue(
    table.healthStatus,
    value,
  );

  _is.ColumnValue<String, String> aiSummary(String? value) => _is.ColumnValue(
    table.aiSummary,
    value,
  );

  _is.ColumnValue<String, String> detectedIssuesJson(String? value) =>
      _is.ColumnValue(
        table.detectedIssuesJson,
        value,
      );

  _is.ColumnValue<String, String> preventionTips(String? value) =>
      _is.ColumnValue(
        table.preventionTips,
        value,
      );

  _is.ColumnValue<String, String> careWatering(String? value) =>
      _is.ColumnValue(
        table.careWatering,
        value,
      );

  _is.ColumnValue<String, String> careLight(String? value) => _is.ColumnValue(
    table.careLight,
    value,
  );

  _is.ColumnValue<String, String> careSoil(String? value) => _is.ColumnValue(
    table.careSoil,
    value,
  );

  _is.ColumnValue<String, String> careHumidity(String? value) =>
      _is.ColumnValue(
        table.careHumidity,
        value,
      );

  _is.ColumnValue<String, String> careToxicity(String? value) =>
      _is.ColumnValue(
        table.careToxicity,
        value,
      );

  _is.ColumnValue<String, String> imageQualityNotes(String? value) =>
      _is.ColumnValue(
        table.imageQualityNotes,
        value,
      );

  _is.ColumnValue<_ihifvmta.ScanStatus, _ihifvmta.ScanStatus> status(
    _ihifvmta.ScanStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class PlantScanTable extends _is.Table<int?> {
  PlantScanTable({super.tableRelation}) : super(tableName: 'plant_scan') {
    updateTable = PlantScanUpdateTable(this);
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    plantId = _is.ColumnInt(
      'plantId',
      this,
    );
    imageStorageId = _is.ColumnString(
      'imageStorageId',
      this,
      hasDefault: true,
    );
    imagePath = _is.ColumnString(
      'imagePath',
      this,
    );
    mlStatus = _is.ColumnEnum(
      'mlStatus',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    mlModelName = _is.ColumnString(
      'mlModelName',
      this,
    );
    mlModelVersion = _is.ColumnString(
      'mlModelVersion',
      this,
    );
    mlTopLabel = _is.ColumnString(
      'mlTopLabel',
      this,
    );
    mlConfidence = _is.ColumnDouble(
      'mlConfidence',
      this,
    );
    mlTopPredictionsJson = _is.ColumnString(
      'mlTopPredictionsJson',
      this,
    );
    aiStatus = _is.ColumnEnum(
      'aiStatus',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    aiModelName = _is.ColumnString(
      'aiModelName',
      this,
    );
    commonName = _is.ColumnString(
      'commonName',
      this,
    );
    scientificName = _is.ColumnString(
      'scientificName',
      this,
    );
    family = _is.ColumnString(
      'family',
      this,
    );
    isPlantDetected = _is.ColumnBool(
      'isPlantDetected',
      this,
      hasDefault: true,
    );
    healthScore = _is.ColumnInt(
      'healthScore',
      this,
    );
    healthStatus = _is.ColumnEnum(
      'healthStatus',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    aiSummary = _is.ColumnString(
      'aiSummary',
      this,
    );
    detectedIssuesJson = _is.ColumnString(
      'detectedIssuesJson',
      this,
    );
    preventionTips = _is.ColumnString(
      'preventionTips',
      this,
    );
    careWatering = _is.ColumnString(
      'careWatering',
      this,
    );
    careLight = _is.ColumnString(
      'careLight',
      this,
    );
    careSoil = _is.ColumnString(
      'careSoil',
      this,
    );
    careHumidity = _is.ColumnString(
      'careHumidity',
      this,
    );
    careToxicity = _is.ColumnString(
      'careToxicity',
      this,
    );
    imageQualityNotes = _is.ColumnString(
      'imageQualityNotes',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final PlantScanUpdateTable updateTable;

  late final _is.ColumnUuid authUserId;

  /// The authenticated user who submitted this scan.
  _iacs.AuthUserTable? _authUser;

  /// Optional link to a tracked plant in the user's journal.
  late final _is.ColumnInt plantId;

  /// Serverpod storage bucket id storing the uploaded image.
  late final _is.ColumnString imageStorageId;

  /// Server-scoped storage path for the uploaded leaf photo.
  late final _is.ColumnString imagePath;

  /// Status of the on-device pretrained ML classifier.
  late final _is.ColumnEnum<_iq8r87im.MlStatus> mlStatus;

  /// Identifier of the on-device ML model (e.g., MobileNetV3 / EfficientNet-Lite).
  late final _is.ColumnString mlModelName;

  /// Version tag of the on-device ML model.
  late final _is.ColumnString mlModelVersion;

  /// Top predicted label from the on-device ML classifier (null if unavailable).
  late final _is.ColumnString mlTopLabel;

  /// Top predicted softmax probability (0.0-1.0) from on-device ML.
  late final _is.ColumnDouble mlConfidence;

  /// JSON array of top real ML predictions [{label, confidence}].
  late final _is.ColumnString mlTopPredictionsJson;

  /// Status of the server-side Gemini Vision visual analysis.
  late final _is.ColumnEnum<_idsjcs1s.AiStatus> aiStatus;

  /// Gemini model id used for visual explanation (e.g., gemini-3.8-flash).
  late final _is.ColumnString aiModelName;

  /// Common species name returned or confirmed by AI visual analysis.
  late final _is.ColumnString commonName;

  /// Scientific name returned by AI visual analysis.
  late final _is.ColumnString scientificName;

  /// Botanical family returned by AI visual analysis.
  late final _is.ColumnString family;

  /// Whether a plant was detected in the photo.
  late final _is.ColumnBool isPlantDetected;

  /// Health score (0-100) from AI visual health assessment.
  late final _is.ColumnInt healthScore;

  /// Health classification from AI visual health assessment.
  late final _is.ColumnEnum<_iobfad41.HealthStatus> healthStatus;

  /// Concise AI explanation of the plant and visible condition.
  late final _is.ColumnString aiSummary;

  /// JSON array of structured detected issues [{name, category, severity, confidence, symptoms, treatment}].
  late final _is.ColumnString detectedIssuesJson;

  /// AI-provided prevention and recovery guidance.
  late final _is.ColumnString preventionTips;

  /// Care guide: watering instructions.
  late final _is.ColumnString careWatering;

  /// Care guide: light requirements.
  late final _is.ColumnString careLight;

  /// Care guide: soil preferences.
  late final _is.ColumnString careSoil;

  /// Care guide: humidity guidance.
  late final _is.ColumnString careHumidity;

  /// Care guide: pet/human toxicity note.
  late final _is.ColumnString careToxicity;

  /// Optional note on blur, framing, or lighting quality.
  late final _is.ColumnString imageQualityNotes;

  /// Lifecycle status of this scan.
  late final _is.ColumnEnum<_ihifvmta.ScanStatus> status;

  /// Record creation timestamp.
  late final _is.ColumnDateTime createdAt;

  /// Last modification timestamp.
  late final _is.ColumnDateTime updatedAt;

  _iacs.AuthUserTable get authUser {
    if (_authUser != null) return _authUser!;
    _authUser = _is.createRelationTable(
      relationFieldName: 'authUser',
      field: PlantScan.t.authUserId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _authUser!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    authUserId,
    plantId,
    imageStorageId,
    imagePath,
    mlStatus,
    mlModelName,
    mlModelVersion,
    mlTopLabel,
    mlConfidence,
    mlTopPredictionsJson,
    aiStatus,
    aiModelName,
    commonName,
    scientificName,
    family,
    isPlantDetected,
    healthScore,
    healthStatus,
    aiSummary,
    detectedIssuesJson,
    preventionTips,
    careWatering,
    careLight,
    careSoil,
    careHumidity,
    careToxicity,
    imageQualityNotes,
    status,
    createdAt,
    updatedAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'authUser') {
      return authUser;
    }
    return null;
  }
}

class PlantScanInclude extends _is.IncludeObject {
  PlantScanInclude._({_iacs.AuthUserInclude? authUser}) {
    _authUser = authUser;
  }

  _iacs.AuthUserInclude? _authUser;

  @override
  Map<String, _is.Include?> get includes => {'authUser': _authUser};

  @override
  _is.Table<int?> get table => PlantScan.t;
}

class PlantScanIncludeList extends _is.IncludeList {
  PlantScanIncludeList._({
    _is.WhereExpressionBuilder<PlantScanTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PlantScan.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PlantScan.t;
}

class PlantScanRepository {
  const PlantScanRepository._();

  final attachRow = const PlantScanAttachRowRepository._();

  /// Returns a list of [PlantScan]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<PlantScan>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlantScanTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlantScanTable>? orderBy,
    _is.OrderByListBuilder<PlantScanTable>? orderByList,
    _is.Transaction? transaction,
    PlantScanInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PlantScan>(
      where: where?.call(PlantScan.t),
      orderBy: orderBy?.call(PlantScan.t),
      orderByList: orderByList?.call(PlantScan.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PlantScan]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `PlantScan.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<PlantScan>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlantScanTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlantScanTable>? orderBy,
    _is.OrderByListBuilder<PlantScanTable>? orderByList,
    PlantScanInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PlantScan>(
      where: where?.call(PlantScan.t),
      orderBy: orderBy?.call(PlantScan.t),
      orderByList: orderByList?.call(PlantScan.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PlantScan] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<PlantScan?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlantScanTable>? where,
    int? offset,
    _is.OrderByBuilder<PlantScanTable>? orderBy,
    _is.OrderByListBuilder<PlantScanTable>? orderByList,
    _is.Transaction? transaction,
    PlantScanInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PlantScan>(
      where: where?.call(PlantScan.t),
      orderBy: orderBy?.call(PlantScan.t),
      orderByList: orderByList?.call(PlantScan.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PlantScan] by its [id] or null if no such row exists.
  Future<PlantScan?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    PlantScanInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PlantScan>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PlantScan]s in the list and returns the inserted rows.
  ///
  /// The returned [PlantScan]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlantScan>> insert(
    _is.DatabaseSession session,
    List<PlantScan> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PlantScan>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PlantScan] and returns the inserted row.
  ///
  /// The returned [PlantScan] will have its `id` field set.
  Future<PlantScan> insertRow(
    _is.DatabaseSession session,
    PlantScan row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PlantScan>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PlantScan]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [PlantScan]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlantScan>> upsert(
    _is.DatabaseSession session,
    List<PlantScan> rows, {
    required _is.ColumnSelections<PlantScanTable> conflictColumns,
    _is.ColumnSelections<PlantScanTable>? updateColumns,
    _is.WhereExpressionBuilder<PlantScanTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PlantScan>(
      rows,
      conflictColumns: conflictColumns(PlantScan.t),
      updateColumns: updateColumns?.call(PlantScan.t),
      updateWhere: updateWhere?.call(PlantScan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PlantScan] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [PlantScan] will have its `id` field set.
  Future<PlantScan?> upsertRow(
    _is.DatabaseSession session,
    PlantScan row, {
    required _is.ColumnSelections<PlantScanTable> conflictColumns,
    _is.ColumnSelections<PlantScanTable>? updateColumns,
    _is.WhereExpressionBuilder<PlantScanTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PlantScan>(
      row,
      conflictColumns: conflictColumns(PlantScan.t),
      updateColumns: updateColumns?.call(PlantScan.t),
      updateWhere: updateWhere?.call(PlantScan.t),
      transaction: transaction,
    );
  }

  /// Updates all [PlantScan]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlantScan>> update(
    _is.DatabaseSession session,
    List<PlantScan> rows, {
    _is.ColumnSelections<PlantScanTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PlantScan>(
      rows,
      columns: columns?.call(PlantScan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PlantScan]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PlantScan> updateRow(
    _is.DatabaseSession session,
    PlantScan row, {
    _is.ColumnSelections<PlantScanTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PlantScan>(
      row,
      columns: columns?.call(PlantScan.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PlantScan] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PlantScan?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PlantScanUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PlantScan>(
      id,
      columnValues: columnValues(PlantScan.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PlantScan]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlantScan>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PlantScanUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PlantScanTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlantScanTable>? orderBy,
    _is.OrderByListBuilder<PlantScanTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PlantScan>(
      columnValues: columnValues(PlantScan.t.updateTable),
      where: where(PlantScan.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PlantScan.t),
      orderByList: orderByList?.call(PlantScan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PlantScan]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlantScan>> delete(
    _is.DatabaseSession session,
    List<PlantScan> rows, {
    _is.OrderByBuilder<PlantScanTable>? orderBy,
    _is.OrderByListBuilder<PlantScanTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PlantScan>(
      rows,
      orderBy: orderBy?.call(PlantScan.t),
      orderByList: orderByList?.call(PlantScan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PlantScan].
  Future<PlantScan> deleteRow(
    _is.DatabaseSession session,
    PlantScan row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PlantScan>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlantScan>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlantScanTable> where,
    _is.OrderByBuilder<PlantScanTable>? orderBy,
    _is.OrderByListBuilder<PlantScanTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PlantScan>(
      where: where(PlantScan.t),
      orderBy: orderBy?.call(PlantScan.t),
      orderByList: orderByList?.call(PlantScan.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlantScanTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PlantScan>(
      where: where?.call(PlantScan.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PlantScan] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlantScanTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PlantScan>(
      where: where(PlantScan.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class PlantScanAttachRowRepository {
  const PlantScanAttachRowRepository._();

  /// Creates a relation between the given [PlantScan] and [AuthUser]
  /// by setting the [PlantScan]'s foreign key `authUserId` to refer to the [AuthUser].
  Future<void> authUser(
    _is.DatabaseSession session,
    PlantScan plantScan,
    _iacs.AuthUser authUser, {
    _is.Transaction? transaction,
  }) async {
    if (plantScan.id == null) {
      throw ArgumentError.notNull('plantScan.id');
    }
    if (authUser.id == null) {
      throw ArgumentError.notNull('authUser.id');
    }

    var $plantScan = plantScan.copyWith(authUserId: authUser.id);
    await session.db.updateRow<PlantScan>(
      $plantScan,
      columns: [PlantScan.t.authUserId],
      transaction: transaction,
    );
  }
}
