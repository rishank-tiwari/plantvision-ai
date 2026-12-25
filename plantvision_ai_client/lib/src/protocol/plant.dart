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
import 'health_status.dart' as _iobfad41;

/// A plant tracked in a user's Smart Plant Journal.
abstract class Plant
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Plant._({
    this.id,
    required this.authUserId,
    this.authUser,
    required this.nickname,
    required this.commonName,
    this.scientificName,
    this.location,
    String? coverImageStorageId,
    this.coverImagePath,
    this.latestHealthScore,
    _iobfad41.HealthStatus? latestHealthStatus,
    int? wateringIntervalDays,
    this.lastWateredAt,
    this.nextWaterDueAt,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : coverImageStorageId = coverImageStorageId ?? 'private',
       latestHealthStatus =
           latestHealthStatus ?? _iobfad41.HealthStatus.unknown,
       wateringIntervalDays = wateringIntervalDays ?? 7,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Plant({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    required String nickname,
    required String commonName,
    String? scientificName,
    String? location,
    String? coverImageStorageId,
    String? coverImagePath,
    int? latestHealthScore,
    _iobfad41.HealthStatus? latestHealthStatus,
    int? wateringIntervalDays,
    DateTime? lastWateredAt,
    DateTime? nextWaterDueAt,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _PlantImpl;

  factory Plant.fromJson(Map<String, dynamic> jsonSerialization) {
    return Plant(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _i41908go.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['authUser'],
            ),
      nickname: jsonSerialization['nickname'] as String,
      commonName: jsonSerialization['commonName'] as String,
      scientificName: jsonSerialization['scientificName'] as String?,
      location: jsonSerialization['location'] as String?,
      coverImageStorageId: jsonSerialization['coverImageStorageId'] as String?,
      coverImagePath: jsonSerialization['coverImagePath'] as String?,
      latestHealthScore: jsonSerialization['latestHealthScore'] as int?,
      latestHealthStatus: jsonSerialization['latestHealthStatus'] == null
          ? null
          : _iobfad41.HealthStatus.fromJson(
              (jsonSerialization['latestHealthStatus'] as String),
            ),
      wateringIntervalDays: jsonSerialization['wateringIntervalDays'] as int?,
      lastWateredAt: jsonSerialization['lastWateredAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastWateredAt'],
            ),
      nextWaterDueAt: jsonSerialization['nextWaterDueAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['nextWaterDueAt'],
            ),
      notes: jsonSerialization['notes'] as String?,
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

  /// The authenticated owner of this plant.
  _iacc.AuthUser? authUser;

  /// User-assigned display nickname (e.g., "Kitchen Basil").
  String nickname;

  /// Common plant species name.
  String commonName;

  /// Optional scientific/botanical name.
  String? scientificName;

  /// Optional location label (e.g., "Balcony", "Living Room").
  String? location;

  /// Serverpod storage bucket id holding the cover image.
  String coverImageStorageId;

  /// Storage path for the plant's cover image, if set.
  String? coverImagePath;

  /// Most recent health score (0-100) from a linked scan.
  int? latestHealthScore;

  /// Most recent health classification from a linked scan.
  _iobfad41.HealthStatus latestHealthStatus;

  /// Target interval in days between waterings.
  int wateringIntervalDays;

  /// Timestamp when the plant was last watered.
  DateTime? lastWateredAt;

  /// Next scheduled watering timestamp.
  DateTime? nextWaterDueAt;

  /// Optional user care notes.
  String? notes;

  /// Record creation timestamp.
  DateTime createdAt;

  /// Last modification timestamp.
  DateTime updatedAt;

  /// Returns a shallow copy of this [Plant]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Plant copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedPlant$authUser(),
    String? nickname,
    String? commonName,
    String? scientificName,
    String? location,
    String? coverImageStorageId,
    String? coverImagePath,
    int? latestHealthScore,
    _iobfad41.HealthStatus? latestHealthStatus,
    int? wateringIntervalDays,
    DateTime? lastWateredAt = const _isc.$UndefinedDateTime(),
    DateTime? nextWaterDueAt = const _isc.$UndefinedDateTime(),
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Plant',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      'nickname': nickname,
      'commonName': commonName,
      if (scientificName != null) 'scientificName': scientificName,
      if (location != null) 'location': location,
      'coverImageStorageId': coverImageStorageId,
      if (coverImagePath != null) 'coverImagePath': coverImagePath,
      if (latestHealthScore != null) 'latestHealthScore': latestHealthScore,
      'latestHealthStatus': latestHealthStatus.toJson(),
      'wateringIntervalDays': wateringIntervalDays,
      if (lastWateredAt != null) 'lastWateredAt': lastWateredAt?.toJson(),
      if (nextWaterDueAt != null) 'nextWaterDueAt': nextWaterDueAt?.toJson(),
      if (notes != null) 'notes': notes,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Plant',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      'nickname': nickname,
      'commonName': commonName,
      if (scientificName != null) 'scientificName': scientificName,
      if (location != null) 'location': location,
      'coverImageStorageId': coverImageStorageId,
      if (coverImagePath != null) 'coverImagePath': coverImagePath,
      if (latestHealthScore != null) 'latestHealthScore': latestHealthScore,
      'latestHealthStatus': latestHealthStatus.toJson(),
      'wateringIntervalDays': wateringIntervalDays,
      if (lastWateredAt != null) 'lastWateredAt': lastWateredAt?.toJson(),
      if (nextWaterDueAt != null) 'nextWaterDueAt': nextWaterDueAt?.toJson(),
      if (notes != null) 'notes': notes,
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

class _UndefinedPlant$authUser extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedPlant$authUser();
}

class _PlantImpl extends Plant {
  _PlantImpl({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    required String nickname,
    required String commonName,
    String? scientificName,
    String? location,
    String? coverImageStorageId,
    String? coverImagePath,
    int? latestHealthScore,
    _iobfad41.HealthStatus? latestHealthStatus,
    int? wateringIntervalDays,
    DateTime? lastWateredAt,
    DateTime? nextWaterDueAt,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         authUser: authUser,
         nickname: nickname,
         commonName: commonName,
         scientificName: scientificName,
         location: location,
         coverImageStorageId: coverImageStorageId,
         coverImagePath: coverImagePath,
         latestHealthScore: latestHealthScore,
         latestHealthStatus: latestHealthStatus,
         wateringIntervalDays: wateringIntervalDays,
         lastWateredAt: lastWateredAt,
         nextWaterDueAt: nextWaterDueAt,
         notes: notes,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Plant]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Plant copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedPlant$authUser(),
    String? nickname,
    String? commonName,
    Object? scientificName = _Undefined,
    Object? location = _Undefined,
    String? coverImageStorageId,
    Object? coverImagePath = _Undefined,
    Object? latestHealthScore = _Undefined,
    _iobfad41.HealthStatus? latestHealthStatus,
    int? wateringIntervalDays,
    DateTime? lastWateredAt = const _isc.$UndefinedDateTime(),
    DateTime? nextWaterDueAt = const _isc.$UndefinedDateTime(),
    Object? notes = _Undefined,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Plant(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      authUser: authUser is _isc.UndefinedSentinel
          ? this.authUser?.copyWith()
          : authUser,
      nickname: nickname ?? this.nickname,
      commonName: commonName ?? this.commonName,
      scientificName: scientificName is String?
          ? scientificName
          : this.scientificName,
      location: location is String? ? location : this.location,
      coverImageStorageId: coverImageStorageId ?? this.coverImageStorageId,
      coverImagePath: coverImagePath is String?
          ? coverImagePath
          : this.coverImagePath,
      latestHealthScore: latestHealthScore is int?
          ? latestHealthScore
          : this.latestHealthScore,
      latestHealthStatus: latestHealthStatus ?? this.latestHealthStatus,
      wateringIntervalDays: wateringIntervalDays ?? this.wateringIntervalDays,
      lastWateredAt: lastWateredAt is _isc.UndefinedSentinel
          ? this.lastWateredAt
          : lastWateredAt,
      nextWaterDueAt: nextWaterDueAt is _isc.UndefinedSentinel
          ? this.nextWaterDueAt
          : nextWaterDueAt,
      notes: notes is String? ? notes : this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
