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

/// A public plant post visible in the Community Plant Gallery.
abstract class CommunityPost
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  CommunityPost._({
    this.id,
    required this.authUserId,
    this.authUser,
    String? authorName,
    this.sourcePlantId,
    this.sourceScanId,
    String? imageStorageId,
    required this.imagePath,
    required this.title,
    required this.caption,
    required this.speciesName,
    this.healthScore,
    _iobfad41.HealthStatus? healthStatus,
    this.tags,
    int? likeCount,
    int? commentCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : authorName = authorName ?? 'Plant Enthusiast',
       imageStorageId = imageStorageId ?? 'public',
       healthStatus = healthStatus ?? _iobfad41.HealthStatus.unknown,
       likeCount = likeCount ?? 0,
       commentCount = commentCount ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory CommunityPost({
    int? id,
    required _is.UuidValue authUserId,
    _iacs.AuthUser? authUser,
    String? authorName,
    int? sourcePlantId,
    int? sourceScanId,
    String? imageStorageId,
    required String imagePath,
    required String title,
    required String caption,
    required String speciesName,
    int? healthScore,
    _iobfad41.HealthStatus? healthStatus,
    String? tags,
    int? likeCount,
    int? commentCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _CommunityPostImpl;

  factory CommunityPost.fromJson(Map<String, dynamic> jsonSerialization) {
    return CommunityPost(
      id: jsonSerialization['id'] as int?,
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _iiix0863.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['authUser'],
            ),
      authorName: jsonSerialization['authorName'] as String?,
      sourcePlantId: jsonSerialization['sourcePlantId'] as int?,
      sourceScanId: jsonSerialization['sourceScanId'] as int?,
      imageStorageId: jsonSerialization['imageStorageId'] as String?,
      imagePath: jsonSerialization['imagePath'] as String,
      title: jsonSerialization['title'] as String,
      caption: jsonSerialization['caption'] as String,
      speciesName: jsonSerialization['speciesName'] as String,
      healthScore: jsonSerialization['healthScore'] as int?,
      healthStatus: jsonSerialization['healthStatus'] == null
          ? null
          : _iobfad41.HealthStatus.fromJson(
              (jsonSerialization['healthStatus'] as String),
            ),
      tags: jsonSerialization['tags'] as String?,
      likeCount: jsonSerialization['likeCount'] as int?,
      commentCount: jsonSerialization['commentCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = CommunityPostTable();

  static const db = CommunityPostRepository._();

  @override
  int? id;

  _is.UuidValue authUserId;

  /// The authenticated author of this post.
  _iacs.AuthUser? authUser;

  /// Public display name snapshot of the author.
  String authorName;

  /// Optional reference to the source journal plant.
  int? sourcePlantId;

  /// Optional reference to the source plant scan.
  int? sourceScanId;

  /// Serverpod storage bucket id holding the public post photo.
  String imageStorageId;

  /// Public storage path for the post photo.
  String imagePath;

  /// Short title for the post.
  String title;

  /// Post caption/story shared by the author.
  String caption;

  /// Species label for browsing and filtering.
  String speciesName;

  /// Optional shared health score (0-100).
  int? healthScore;

  /// Optional shared health classification.
  _iobfad41.HealthStatus healthStatus;

  /// Optional comma-separated tags (e.g., "indoor,recovery,tomato").
  String? tags;

  /// Cached count of likes on this post.
  int likeCount;

  /// Cached count of comments on this post.
  int commentCount;

  /// Record creation timestamp.
  DateTime createdAt;

  /// Last modification timestamp.
  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [CommunityPost]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CommunityPost copyWith({
    int? id,
    _is.UuidValue? authUserId,
    _iacs.AuthUser? authUser = const _UndefinedCommunityPost$authUser(),
    String? authorName,
    int? sourcePlantId,
    int? sourceScanId,
    String? imageStorageId,
    String? imagePath,
    String? title,
    String? caption,
    String? speciesName,
    int? healthScore,
    _iobfad41.HealthStatus? healthStatus,
    String? tags,
    int? likeCount,
    int? commentCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CommunityPost',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      'authorName': authorName,
      if (sourcePlantId != null) 'sourcePlantId': sourcePlantId,
      if (sourceScanId != null) 'sourceScanId': sourceScanId,
      'imageStorageId': imageStorageId,
      'imagePath': imagePath,
      'title': title,
      'caption': caption,
      'speciesName': speciesName,
      if (healthScore != null) 'healthScore': healthScore,
      'healthStatus': healthStatus.toJson(),
      if (tags != null) 'tags': tags,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CommunityPost',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      'authorName': authorName,
      if (sourcePlantId != null) 'sourcePlantId': sourcePlantId,
      if (sourceScanId != null) 'sourceScanId': sourceScanId,
      'imageStorageId': imageStorageId,
      'imagePath': imagePath,
      'title': title,
      'caption': caption,
      'speciesName': speciesName,
      if (healthScore != null) 'healthScore': healthScore,
      'healthStatus': healthStatus.toJson(),
      if (tags != null) 'tags': tags,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static CommunityPostInclude include({_iacs.AuthUserInclude? authUser}) {
    return CommunityPostInclude._(authUser: authUser);
  }

  static CommunityPostIncludeList includeList({
    _is.WhereExpressionBuilder<CommunityPostTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CommunityPostTable>? orderBy,
    _is.OrderByListBuilder<CommunityPostTable>? orderByList,
    CommunityPostInclude? include,
  }) {
    return CommunityPostIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CommunityPost.t),
      orderByList: orderByList?.call(CommunityPost.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedCommunityPost$authUser extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedCommunityPost$authUser();
}

class _CommunityPostImpl extends CommunityPost {
  _CommunityPostImpl({
    int? id,
    required _is.UuidValue authUserId,
    _iacs.AuthUser? authUser,
    String? authorName,
    int? sourcePlantId,
    int? sourceScanId,
    String? imageStorageId,
    required String imagePath,
    required String title,
    required String caption,
    required String speciesName,
    int? healthScore,
    _iobfad41.HealthStatus? healthStatus,
    String? tags,
    int? likeCount,
    int? commentCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         authUser: authUser,
         authorName: authorName,
         sourcePlantId: sourcePlantId,
         sourceScanId: sourceScanId,
         imageStorageId: imageStorageId,
         imagePath: imagePath,
         title: title,
         caption: caption,
         speciesName: speciesName,
         healthScore: healthScore,
         healthStatus: healthStatus,
         tags: tags,
         likeCount: likeCount,
         commentCount: commentCount,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CommunityPost]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CommunityPost copyWith({
    Object? id = _Undefined,
    _is.UuidValue? authUserId,
    _iacs.AuthUser? authUser = const _UndefinedCommunityPost$authUser(),
    String? authorName,
    Object? sourcePlantId = _Undefined,
    Object? sourceScanId = _Undefined,
    String? imageStorageId,
    String? imagePath,
    String? title,
    String? caption,
    String? speciesName,
    Object? healthScore = _Undefined,
    _iobfad41.HealthStatus? healthStatus,
    Object? tags = _Undefined,
    int? likeCount,
    int? commentCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CommunityPost(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      authUser: authUser is _is.UndefinedSentinel
          ? this.authUser?.copyWith()
          : authUser,
      authorName: authorName ?? this.authorName,
      sourcePlantId: sourcePlantId is int? ? sourcePlantId : this.sourcePlantId,
      sourceScanId: sourceScanId is int? ? sourceScanId : this.sourceScanId,
      imageStorageId: imageStorageId ?? this.imageStorageId,
      imagePath: imagePath ?? this.imagePath,
      title: title ?? this.title,
      caption: caption ?? this.caption,
      speciesName: speciesName ?? this.speciesName,
      healthScore: healthScore is int? ? healthScore : this.healthScore,
      healthStatus: healthStatus ?? this.healthStatus,
      tags: tags is String? ? tags : this.tags,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CommunityPostUpdateTable extends _is.UpdateTable<CommunityPostTable> {
  CommunityPostUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<String, String> authorName(String value) => _is.ColumnValue(
    table.authorName,
    value,
  );

  _is.ColumnValue<int, int> sourcePlantId(int? value) => _is.ColumnValue(
    table.sourcePlantId,
    value,
  );

  _is.ColumnValue<int, int> sourceScanId(int? value) => _is.ColumnValue(
    table.sourceScanId,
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

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> caption(String value) => _is.ColumnValue(
    table.caption,
    value,
  );

  _is.ColumnValue<String, String> speciesName(String value) => _is.ColumnValue(
    table.speciesName,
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

  _is.ColumnValue<String, String> tags(String? value) => _is.ColumnValue(
    table.tags,
    value,
  );

  _is.ColumnValue<int, int> likeCount(int value) => _is.ColumnValue(
    table.likeCount,
    value,
  );

  _is.ColumnValue<int, int> commentCount(int value) => _is.ColumnValue(
    table.commentCount,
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

class CommunityPostTable extends _is.Table<int?> {
  CommunityPostTable({super.tableRelation})
    : super(tableName: 'community_post') {
    updateTable = CommunityPostUpdateTable(this);
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    authorName = _is.ColumnString(
      'authorName',
      this,
      hasDefault: true,
    );
    sourcePlantId = _is.ColumnInt(
      'sourcePlantId',
      this,
    );
    sourceScanId = _is.ColumnInt(
      'sourceScanId',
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
    title = _is.ColumnString(
      'title',
      this,
    );
    caption = _is.ColumnString(
      'caption',
      this,
    );
    speciesName = _is.ColumnString(
      'speciesName',
      this,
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
    tags = _is.ColumnString(
      'tags',
      this,
    );
    likeCount = _is.ColumnInt(
      'likeCount',
      this,
      hasDefault: true,
    );
    commentCount = _is.ColumnInt(
      'commentCount',
      this,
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

  late final CommunityPostUpdateTable updateTable;

  late final _is.ColumnUuid authUserId;

  /// The authenticated author of this post.
  _iacs.AuthUserTable? _authUser;

  /// Public display name snapshot of the author.
  late final _is.ColumnString authorName;

  /// Optional reference to the source journal plant.
  late final _is.ColumnInt sourcePlantId;

  /// Optional reference to the source plant scan.
  late final _is.ColumnInt sourceScanId;

  /// Serverpod storage bucket id holding the public post photo.
  late final _is.ColumnString imageStorageId;

  /// Public storage path for the post photo.
  late final _is.ColumnString imagePath;

  /// Short title for the post.
  late final _is.ColumnString title;

  /// Post caption/story shared by the author.
  late final _is.ColumnString caption;

  /// Species label for browsing and filtering.
  late final _is.ColumnString speciesName;

  /// Optional shared health score (0-100).
  late final _is.ColumnInt healthScore;

  /// Optional shared health classification.
  late final _is.ColumnEnum<_iobfad41.HealthStatus> healthStatus;

  /// Optional comma-separated tags (e.g., "indoor,recovery,tomato").
  late final _is.ColumnString tags;

  /// Cached count of likes on this post.
  late final _is.ColumnInt likeCount;

  /// Cached count of comments on this post.
  late final _is.ColumnInt commentCount;

  /// Record creation timestamp.
  late final _is.ColumnDateTime createdAt;

  /// Last modification timestamp.
  late final _is.ColumnDateTime updatedAt;

  _iacs.AuthUserTable get authUser {
    if (_authUser != null) return _authUser!;
    _authUser = _is.createRelationTable(
      relationFieldName: 'authUser',
      field: CommunityPost.t.authUserId,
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
    authorName,
    sourcePlantId,
    sourceScanId,
    imageStorageId,
    imagePath,
    title,
    caption,
    speciesName,
    healthScore,
    healthStatus,
    tags,
    likeCount,
    commentCount,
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

class CommunityPostInclude extends _is.IncludeObject {
  CommunityPostInclude._({_iacs.AuthUserInclude? authUser}) {
    _authUser = authUser;
  }

  _iacs.AuthUserInclude? _authUser;

  @override
  Map<String, _is.Include?> get includes => {'authUser': _authUser};

  @override
  _is.Table<int?> get table => CommunityPost.t;
}

class CommunityPostIncludeList extends _is.IncludeList {
  CommunityPostIncludeList._({
    _is.WhereExpressionBuilder<CommunityPostTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CommunityPost.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => CommunityPost.t;
}

class CommunityPostRepository {
  const CommunityPostRepository._();

  final attachRow = const CommunityPostAttachRowRepository._();

  /// Returns a list of [CommunityPost]s matching the given query parameters.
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
  Future<List<CommunityPost>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CommunityPostTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CommunityPostTable>? orderBy,
    _is.OrderByListBuilder<CommunityPostTable>? orderByList,
    _is.Transaction? transaction,
    CommunityPostInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CommunityPost>(
      where: where?.call(CommunityPost.t),
      orderBy: orderBy?.call(CommunityPost.t),
      orderByList: orderByList?.call(CommunityPost.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CommunityPost]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CommunityPost.t`.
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
  _ida.Stream<List<CommunityPost>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CommunityPostTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CommunityPostTable>? orderBy,
    _is.OrderByListBuilder<CommunityPostTable>? orderByList,
    CommunityPostInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CommunityPost>(
      where: where?.call(CommunityPost.t),
      orderBy: orderBy?.call(CommunityPost.t),
      orderByList: orderByList?.call(CommunityPost.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CommunityPost] matching the given query parameters.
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
  Future<CommunityPost?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CommunityPostTable>? where,
    int? offset,
    _is.OrderByBuilder<CommunityPostTable>? orderBy,
    _is.OrderByListBuilder<CommunityPostTable>? orderByList,
    _is.Transaction? transaction,
    CommunityPostInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CommunityPost>(
      where: where?.call(CommunityPost.t),
      orderBy: orderBy?.call(CommunityPost.t),
      orderByList: orderByList?.call(CommunityPost.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CommunityPost] by its [id] or null if no such row exists.
  Future<CommunityPost?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    CommunityPostInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CommunityPost>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CommunityPost]s in the list and returns the inserted rows.
  ///
  /// The returned [CommunityPost]s will have their `id` fields set.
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
  Future<List<CommunityPost>> insert(
    _is.DatabaseSession session,
    List<CommunityPost> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CommunityPost>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CommunityPost] and returns the inserted row.
  ///
  /// The returned [CommunityPost] will have its `id` field set.
  Future<CommunityPost> insertRow(
    _is.DatabaseSession session,
    CommunityPost row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CommunityPost>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CommunityPost]s in the list and returns the resulting rows.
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
  /// The returned [CommunityPost]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CommunityPost>> upsert(
    _is.DatabaseSession session,
    List<CommunityPost> rows, {
    required _is.ColumnSelections<CommunityPostTable> conflictColumns,
    _is.ColumnSelections<CommunityPostTable>? updateColumns,
    _is.WhereExpressionBuilder<CommunityPostTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CommunityPost>(
      rows,
      conflictColumns: conflictColumns(CommunityPost.t),
      updateColumns: updateColumns?.call(CommunityPost.t),
      updateWhere: updateWhere?.call(CommunityPost.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CommunityPost] and returns the resulting row.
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
  /// The returned [CommunityPost] will have its `id` field set.
  Future<CommunityPost?> upsertRow(
    _is.DatabaseSession session,
    CommunityPost row, {
    required _is.ColumnSelections<CommunityPostTable> conflictColumns,
    _is.ColumnSelections<CommunityPostTable>? updateColumns,
    _is.WhereExpressionBuilder<CommunityPostTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CommunityPost>(
      row,
      conflictColumns: conflictColumns(CommunityPost.t),
      updateColumns: updateColumns?.call(CommunityPost.t),
      updateWhere: updateWhere?.call(CommunityPost.t),
      transaction: transaction,
    );
  }

  /// Updates all [CommunityPost]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CommunityPost>> update(
    _is.DatabaseSession session,
    List<CommunityPost> rows, {
    _is.ColumnSelections<CommunityPostTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CommunityPost>(
      rows,
      columns: columns?.call(CommunityPost.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CommunityPost]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CommunityPost> updateRow(
    _is.DatabaseSession session,
    CommunityPost row, {
    _is.ColumnSelections<CommunityPostTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CommunityPost>(
      row,
      columns: columns?.call(CommunityPost.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CommunityPost] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CommunityPost?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CommunityPostUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CommunityPost>(
      id,
      columnValues: columnValues(CommunityPost.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CommunityPost]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CommunityPost>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CommunityPostUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CommunityPostTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CommunityPostTable>? orderBy,
    _is.OrderByListBuilder<CommunityPostTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CommunityPost>(
      columnValues: columnValues(CommunityPost.t.updateTable),
      where: where(CommunityPost.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CommunityPost.t),
      orderByList: orderByList?.call(CommunityPost.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CommunityPost]s in the list and returns the deleted rows.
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
  Future<List<CommunityPost>> delete(
    _is.DatabaseSession session,
    List<CommunityPost> rows, {
    _is.OrderByBuilder<CommunityPostTable>? orderBy,
    _is.OrderByListBuilder<CommunityPostTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CommunityPost>(
      rows,
      orderBy: orderBy?.call(CommunityPost.t),
      orderByList: orderByList?.call(CommunityPost.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CommunityPost].
  Future<CommunityPost> deleteRow(
    _is.DatabaseSession session,
    CommunityPost row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CommunityPost>(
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
  Future<List<CommunityPost>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CommunityPostTable> where,
    _is.OrderByBuilder<CommunityPostTable>? orderBy,
    _is.OrderByListBuilder<CommunityPostTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CommunityPost>(
      where: where(CommunityPost.t),
      orderBy: orderBy?.call(CommunityPost.t),
      orderByList: orderByList?.call(CommunityPost.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CommunityPostTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CommunityPost>(
      where: where?.call(CommunityPost.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CommunityPost] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CommunityPostTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CommunityPost>(
      where: where(CommunityPost.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class CommunityPostAttachRowRepository {
  const CommunityPostAttachRowRepository._();

  /// Creates a relation between the given [CommunityPost] and [AuthUser]
  /// by setting the [CommunityPost]'s foreign key `authUserId` to refer to the [AuthUser].
  Future<void> authUser(
    _is.DatabaseSession session,
    CommunityPost communityPost,
    _iacs.AuthUser authUser, {
    _is.Transaction? transaction,
  }) async {
    if (communityPost.id == null) {
      throw ArgumentError.notNull('communityPost.id');
    }
    if (authUser.id == null) {
      throw ArgumentError.notNull('authUser.id');
    }

    var $communityPost = communityPost.copyWith(authUserId: authUser.id);
    await session.db.updateRow<CommunityPost>(
      $communityPost,
      columns: [CommunityPost.t.authUserId],
      transaction: transaction,
    );
  }
}
