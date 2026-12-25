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
import 'health_status.dart' as _iobfad41;

/// A plant tracked in a user's Smart Plant Journal.
abstract class Plant implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
    required _is.UuidValue authUserId,
    _iacs.AuthUser? authUser,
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
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _iiix0863.Protocol().deserialize<_iacs.AuthUser>(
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
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastWateredAt'],
            ),
      nextWaterDueAt: jsonSerialization['nextWaterDueAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['nextWaterDueAt'],
            ),
      notes: jsonSerialization['notes'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = PlantTable();

  static const db = PlantRepository._();

  @override
  int? id;

  _is.UuidValue authUserId;

  /// The authenticated owner of this plant.
  _iacs.AuthUser? authUser;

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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Plant]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Plant copyWith({
    int? id,
    _is.UuidValue? authUserId,
    _iacs.AuthUser? authUser = const _UndefinedPlant$authUser(),
    String? nickname,
    String? commonName,
    String? scientificName,
    String? location,
    String? coverImageStorageId,
    String? coverImagePath,
    int? latestHealthScore,
    _iobfad41.HealthStatus? latestHealthStatus,
    int? wateringIntervalDays,
    DateTime? lastWateredAt = const _is.$UndefinedDateTime(),
    DateTime? nextWaterDueAt = const _is.$UndefinedDateTime(),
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

  static PlantInclude include({_iacs.AuthUserInclude? authUser}) {
    return PlantInclude._(authUser: authUser);
  }

  static PlantIncludeList includeList({
    _is.WhereExpressionBuilder<PlantTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlantTable>? orderBy,
    _is.OrderByListBuilder<PlantTable>? orderByList,
    PlantInclude? include,
  }) {
    return PlantIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Plant.t),
      orderByList: orderByList?.call(Plant.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPlant$authUser extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedPlant$authUser();
}

class _PlantImpl extends Plant {
  _PlantImpl({
    int? id,
    required _is.UuidValue authUserId,
    _iacs.AuthUser? authUser,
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
  @_is.useResult
  @override
  Plant copyWith({
    Object? id = _Undefined,
    _is.UuidValue? authUserId,
    _iacs.AuthUser? authUser = const _UndefinedPlant$authUser(),
    String? nickname,
    String? commonName,
    Object? scientificName = _Undefined,
    Object? location = _Undefined,
    String? coverImageStorageId,
    Object? coverImagePath = _Undefined,
    Object? latestHealthScore = _Undefined,
    _iobfad41.HealthStatus? latestHealthStatus,
    int? wateringIntervalDays,
    DateTime? lastWateredAt = const _is.$UndefinedDateTime(),
    DateTime? nextWaterDueAt = const _is.$UndefinedDateTime(),
    Object? notes = _Undefined,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Plant(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      authUser: authUser is _is.UndefinedSentinel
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
      lastWateredAt: lastWateredAt is _is.UndefinedSentinel
          ? this.lastWateredAt
          : lastWateredAt,
      nextWaterDueAt: nextWaterDueAt is _is.UndefinedSentinel
          ? this.nextWaterDueAt
          : nextWaterDueAt,
      notes: notes is String? ? notes : this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PlantUpdateTable extends _is.UpdateTable<PlantTable> {
  PlantUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<String, String> nickname(String value) => _is.ColumnValue(
    table.nickname,
    value,
  );

  _is.ColumnValue<String, String> commonName(String value) => _is.ColumnValue(
    table.commonName,
    value,
  );

  _is.ColumnValue<String, String> scientificName(String? value) =>
      _is.ColumnValue(
        table.scientificName,
        value,
      );

  _is.ColumnValue<String, String> location(String? value) => _is.ColumnValue(
    table.location,
    value,
  );

  _is.ColumnValue<String, String> coverImageStorageId(String value) =>
      _is.ColumnValue(
        table.coverImageStorageId,
        value,
      );

  _is.ColumnValue<String, String> coverImagePath(String? value) =>
      _is.ColumnValue(
        table.coverImagePath,
        value,
      );

  _is.ColumnValue<int, int> latestHealthScore(int? value) => _is.ColumnValue(
    table.latestHealthScore,
    value,
  );

  _is.ColumnValue<_iobfad41.HealthStatus, _iobfad41.HealthStatus>
  latestHealthStatus(_iobfad41.HealthStatus value) => _is.ColumnValue(
    table.latestHealthStatus,
    value,
  );

  _is.ColumnValue<int, int> wateringIntervalDays(int value) => _is.ColumnValue(
    table.wateringIntervalDays,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> lastWateredAt(DateTime? value) =>
      _is.ColumnValue(
        table.lastWateredAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> nextWaterDueAt(DateTime? value) =>
      _is.ColumnValue(
        table.nextWaterDueAt,
        value,
      );

  _is.ColumnValue<String, String> notes(String? value) => _is.ColumnValue(
    table.notes,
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

class PlantTable extends _is.Table<int?> {
  PlantTable({super.tableRelation}) : super(tableName: 'plant') {
    updateTable = PlantUpdateTable(this);
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    nickname = _is.ColumnString(
      'nickname',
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
    location = _is.ColumnString(
      'location',
      this,
    );
    coverImageStorageId = _is.ColumnString(
      'coverImageStorageId',
      this,
      hasDefault: true,
    );
    coverImagePath = _is.ColumnString(
      'coverImagePath',
      this,
    );
    latestHealthScore = _is.ColumnInt(
      'latestHealthScore',
      this,
    );
    latestHealthStatus = _is.ColumnEnum(
      'latestHealthStatus',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    wateringIntervalDays = _is.ColumnInt(
      'wateringIntervalDays',
      this,
      hasDefault: true,
    );
    lastWateredAt = _is.ColumnDateTime(
      'lastWateredAt',
      this,
    );
    nextWaterDueAt = _is.ColumnDateTime(
      'nextWaterDueAt',
      this,
    );
    notes = _is.ColumnString(
      'notes',
      this,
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

  late final PlantUpdateTable updateTable;

  late final _is.ColumnUuid authUserId;

  /// The authenticated owner of this plant.
  _iacs.AuthUserTable? _authUser;

  /// User-assigned display nickname (e.g., "Kitchen Basil").
  late final _is.ColumnString nickname;

  /// Common plant species name.
  late final _is.ColumnString commonName;

  /// Optional scientific/botanical name.
  late final _is.ColumnString scientificName;

  /// Optional location label (e.g., "Balcony", "Living Room").
  late final _is.ColumnString location;

  /// Serverpod storage bucket id holding the cover image.
  late final _is.ColumnString coverImageStorageId;

  /// Storage path for the plant's cover image, if set.
  late final _is.ColumnString coverImagePath;

  /// Most recent health score (0-100) from a linked scan.
  late final _is.ColumnInt latestHealthScore;

  /// Most recent health classification from a linked scan.
  late final _is.ColumnEnum<_iobfad41.HealthStatus> latestHealthStatus;

  /// Target interval in days between waterings.
  late final _is.ColumnInt wateringIntervalDays;

  /// Timestamp when the plant was last watered.
  late final _is.ColumnDateTime lastWateredAt;

  /// Next scheduled watering timestamp.
  late final _is.ColumnDateTime nextWaterDueAt;

  /// Optional user care notes.
  late final _is.ColumnString notes;

  /// Record creation timestamp.
  late final _is.ColumnDateTime createdAt;

  /// Last modification timestamp.
  late final _is.ColumnDateTime updatedAt;

  _iacs.AuthUserTable get authUser {
    if (_authUser != null) return _authUser!;
    _authUser = _is.createRelationTable(
      relationFieldName: 'authUser',
      field: Plant.t.authUserId,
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
    nickname,
    commonName,
    scientificName,
    location,
    coverImageStorageId,
    coverImagePath,
    latestHealthScore,
    latestHealthStatus,
    wateringIntervalDays,
    lastWateredAt,
    nextWaterDueAt,
    notes,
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

class PlantInclude extends _is.IncludeObject {
  PlantInclude._({_iacs.AuthUserInclude? authUser}) {
    _authUser = authUser;
  }

  _iacs.AuthUserInclude? _authUser;

  @override
  Map<String, _is.Include?> get includes => {'authUser': _authUser};

  @override
  _is.Table<int?> get table => Plant.t;
}

class PlantIncludeList extends _is.IncludeList {
  PlantIncludeList._({
    _is.WhereExpressionBuilder<PlantTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Plant.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Plant.t;
}

class PlantRepository {
  const PlantRepository._();

  final attachRow = const PlantAttachRowRepository._();

  /// Returns a list of [Plant]s matching the given query parameters.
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
  Future<List<Plant>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlantTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlantTable>? orderBy,
    _is.OrderByListBuilder<PlantTable>? orderByList,
    _is.Transaction? transaction,
    PlantInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Plant>(
      where: where?.call(Plant.t),
      orderBy: orderBy?.call(Plant.t),
      orderByList: orderByList?.call(Plant.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Plant]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Plant.t`.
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
  _ida.Stream<List<Plant>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlantTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlantTable>? orderBy,
    _is.OrderByListBuilder<PlantTable>? orderByList,
    PlantInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Plant>(
      where: where?.call(Plant.t),
      orderBy: orderBy?.call(Plant.t),
      orderByList: orderByList?.call(Plant.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Plant] matching the given query parameters.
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
  Future<Plant?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlantTable>? where,
    int? offset,
    _is.OrderByBuilder<PlantTable>? orderBy,
    _is.OrderByListBuilder<PlantTable>? orderByList,
    _is.Transaction? transaction,
    PlantInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Plant>(
      where: where?.call(Plant.t),
      orderBy: orderBy?.call(Plant.t),
      orderByList: orderByList?.call(Plant.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Plant] by its [id] or null if no such row exists.
  Future<Plant?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    PlantInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Plant>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Plant]s in the list and returns the inserted rows.
  ///
  /// The returned [Plant]s will have their `id` fields set.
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
  Future<List<Plant>> insert(
    _is.DatabaseSession session,
    List<Plant> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Plant>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Plant] and returns the inserted row.
  ///
  /// The returned [Plant] will have its `id` field set.
  Future<Plant> insertRow(
    _is.DatabaseSession session,
    Plant row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Plant>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Plant]s in the list and returns the resulting rows.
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
  /// The returned [Plant]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Plant>> upsert(
    _is.DatabaseSession session,
    List<Plant> rows, {
    required _is.ColumnSelections<PlantTable> conflictColumns,
    _is.ColumnSelections<PlantTable>? updateColumns,
    _is.WhereExpressionBuilder<PlantTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Plant>(
      rows,
      conflictColumns: conflictColumns(Plant.t),
      updateColumns: updateColumns?.call(Plant.t),
      updateWhere: updateWhere?.call(Plant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Plant] and returns the resulting row.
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
  /// The returned [Plant] will have its `id` field set.
  Future<Plant?> upsertRow(
    _is.DatabaseSession session,
    Plant row, {
    required _is.ColumnSelections<PlantTable> conflictColumns,
    _is.ColumnSelections<PlantTable>? updateColumns,
    _is.WhereExpressionBuilder<PlantTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Plant>(
      row,
      conflictColumns: conflictColumns(Plant.t),
      updateColumns: updateColumns?.call(Plant.t),
      updateWhere: updateWhere?.call(Plant.t),
      transaction: transaction,
    );
  }

  /// Updates all [Plant]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Plant>> update(
    _is.DatabaseSession session,
    List<Plant> rows, {
    _is.ColumnSelections<PlantTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Plant>(
      rows,
      columns: columns?.call(Plant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Plant]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Plant> updateRow(
    _is.DatabaseSession session,
    Plant row, {
    _is.ColumnSelections<PlantTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Plant>(
      row,
      columns: columns?.call(Plant.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Plant] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Plant?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PlantUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Plant>(
      id,
      columnValues: columnValues(Plant.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Plant]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Plant>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PlantUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PlantTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlantTable>? orderBy,
    _is.OrderByListBuilder<PlantTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Plant>(
      columnValues: columnValues(Plant.t.updateTable),
      where: where(Plant.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Plant.t),
      orderByList: orderByList?.call(Plant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Plant]s in the list and returns the deleted rows.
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
  Future<List<Plant>> delete(
    _is.DatabaseSession session,
    List<Plant> rows, {
    _is.OrderByBuilder<PlantTable>? orderBy,
    _is.OrderByListBuilder<PlantTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Plant>(
      rows,
      orderBy: orderBy?.call(Plant.t),
      orderByList: orderByList?.call(Plant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Plant].
  Future<Plant> deleteRow(
    _is.DatabaseSession session,
    Plant row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Plant>(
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
  Future<List<Plant>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlantTable> where,
    _is.OrderByBuilder<PlantTable>? orderBy,
    _is.OrderByListBuilder<PlantTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Plant>(
      where: where(Plant.t),
      orderBy: orderBy?.call(Plant.t),
      orderByList: orderByList?.call(Plant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlantTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Plant>(
      where: where?.call(Plant.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Plant] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlantTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Plant>(
      where: where(Plant.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class PlantAttachRowRepository {
  const PlantAttachRowRepository._();

  /// Creates a relation between the given [Plant] and [AuthUser]
  /// by setting the [Plant]'s foreign key `authUserId` to refer to the [AuthUser].
  Future<void> authUser(
    _is.DatabaseSession session,
    Plant plant,
    _iacs.AuthUser authUser, {
    _is.Transaction? transaction,
  }) async {
    if (plant.id == null) {
      throw ArgumentError.notNull('plant.id');
    }
    if (authUser.id == null) {
      throw ArgumentError.notNull('authUser.id');
    }

    var $plant = plant.copyWith(authUserId: authUser.id);
    await session.db.updateRow<Plant>(
      $plant,
      columns: [Plant.t.authUserId],
      transaction: transaction,
    );
  }
}
