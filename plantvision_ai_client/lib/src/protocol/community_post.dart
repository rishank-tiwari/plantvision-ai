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

/// A public plant post visible in the Community Plant Gallery.
abstract class CommunityPost
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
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
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _i41908go.Protocol().deserialize<_iacc.AuthUser>(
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

  /// The authenticated author of this post.
  _iacc.AuthUser? authUser;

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

  /// Returns a shallow copy of this [CommunityPost]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CommunityPost copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedCommunityPost$authUser(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedCommunityPost$authUser extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedCommunityPost$authUser();
}

class _CommunityPostImpl extends CommunityPost {
  _CommunityPostImpl({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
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
  @_isc.useResult
  @override
  CommunityPost copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedCommunityPost$authUser(),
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
      authUser: authUser is _isc.UndefinedSentinel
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
