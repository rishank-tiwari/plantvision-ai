/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:plantvision_ai_server/src/generated/ml_prediction_dto.dart'
    as _i6ml6p23;
import 'package:plantvision_ai_server/src/generated/scan_result_dto.dart'
    as _irsgkj1a;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'ai_status.dart' as _idsjcs1s;
import 'app_exception.dart' as _it4z223c;
import 'community_post.dart' as _itvhuiq9;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'health_issue_dto.dart' as _ii3qc46b;
import 'health_status.dart' as _iobfad41;
import 'ml_prediction_dto.dart' as _i4op8b4j;
import 'ml_status.dart' as _iq8r87im;
import 'plant.dart' as _iupcbmr2;
import 'plant_scan.dart' as _ixis1qey;
import 'scan_result_dto.dart' as _i6b3xmmu;
import 'scan_status.dart' as _ihifvmta;
import 'upload_ticket.dart' as _in1yelte;
export 'ai_status.dart';
export 'app_exception.dart';
export 'community_post.dart';
export 'greetings/greeting.dart';
export 'health_issue_dto.dart';
export 'health_status.dart';
export 'ml_prediction_dto.dart';
export 'ml_status.dart';
export 'plant.dart';
export 'plant_scan.dart';
export 'scan_result_dto.dart';
export 'scan_status.dart';
export 'upload_ticket.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_idsjcs1s.AiStatus>,
          _is.getType<_it4z223c.AppException>,
          _is.getType<_itvhuiq9.CommunityPost>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_ii3qc46b.HealthIssueDto>,
          _is.getType<_iobfad41.HealthStatus>,
          _is.getType<_i4op8b4j.MlPredictionDto>,
          _is.getType<_iq8r87im.MlStatus>,
          _is.getType<_iupcbmr2.Plant>,
          _is.getType<_ixis1qey.PlantScan>,
          _is.getType<_i6b3xmmu.ScanResultDto>,
          _is.getType<_ihifvmta.ScanStatus>,
          _is.getType<_in1yelte.UploadTicket>,
          _is.getType<_idsjcs1s.AiStatus?>,
          _is.getType<_it4z223c.AppException?>,
          _is.getType<_itvhuiq9.CommunityPost?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_ii3qc46b.HealthIssueDto?>,
          _is.getType<_iobfad41.HealthStatus?>,
          _is.getType<_i4op8b4j.MlPredictionDto?>,
          _is.getType<_iq8r87im.MlStatus?>,
          _is.getType<_iupcbmr2.Plant?>,
          _is.getType<_ixis1qey.PlantScan?>,
          _is.getType<_i6b3xmmu.ScanResultDto?>,
          _is.getType<_ihifvmta.ScanStatus?>,
          _is.getType<_in1yelte.UploadTicket?>,
          _is.getType<List<_i4op8b4j.MlPredictionDto>>,
          _is.getType<List<_ii3qc46b.HealthIssueDto>>,
          _is.getType<List<_i6ml6p23.MlPredictionDto>>,
          _is.getType<List<_i6ml6p23.MlPredictionDto>?>,
          _is.getType<List<_irsgkj1a.ScanResultDto>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'AiStatus',
          'AppException',
          'CommunityPost',
          'Greeting',
          'HealthIssueDto',
          'HealthStatus',
          'MlPredictionDto',
          'MlStatus',
          'Plant',
          'PlantScan',
          'ScanResultDto',
          'ScanStatus',
          'UploadTicket',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'community_post',
      dartName: 'CommunityPost',
      schema: 'public',
      module: 'plantvision_ai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'authorName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'Plant Enthusiast\'',
        ),
        _isp.ColumnDefinition(
          name: 'sourcePlantId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'sourceScanId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'imageStorageId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'public\'',
        ),
        _isp.ColumnDefinition(
          name: 'imagePath',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'caption',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'speciesName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'healthScore',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'healthStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:HealthStatus',
          columnDefault: '\'unknown\'',
        ),
        _isp.ColumnDefinition(
          name: 'tags',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'likeCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'commentCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'community_post_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'community_post_fk_1',
          columns: ['sourcePlantId'],
          referenceTable: 'plant',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'community_post_fk_2',
          columns: ['sourceScanId'],
          referenceTable: 'plant_scan',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'community_post_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'community_post_species_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'speciesName',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'community_post_auth_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'plant',
      dartName: 'Plant',
      schema: 'public',
      module: 'plantvision_ai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'nickname',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'commonName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'scientificName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'location',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'coverImageStorageId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'private\'',
        ),
        _isp.ColumnDefinition(
          name: 'coverImagePath',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'latestHealthScore',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'latestHealthStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:HealthStatus',
          columnDefault: '\'unknown\'',
        ),
        _isp.ColumnDefinition(
          name: 'wateringIntervalDays',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '7',
        ),
        _isp.ColumnDefinition(
          name: 'lastWateredAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'nextWaterDueAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'notes',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'plant_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'plant_auth_user_updated_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'updatedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'plant_scan',
      dartName: 'PlantScan',
      schema: 'public',
      module: 'plantvision_ai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'plantId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'imageStorageId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'private\'',
        ),
        _isp.ColumnDefinition(
          name: 'imagePath',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'mlStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MlStatus',
          columnDefault: '\'unavailable\'',
        ),
        _isp.ColumnDefinition(
          name: 'mlModelName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'mlModelVersion',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'mlTopLabel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'mlConfidence',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'mlTopPredictionsJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'aiStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AiStatus',
          columnDefault: '\'unavailable\'',
        ),
        _isp.ColumnDefinition(
          name: 'aiModelName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'commonName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'scientificName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'family',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isPlantDetected',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'healthScore',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'healthStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:HealthStatus',
          columnDefault: '\'unknown\'',
        ),
        _isp.ColumnDefinition(
          name: 'aiSummary',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'detectedIssuesJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'preventionTips',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'careWatering',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'careLight',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'careSoil',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'careHumidity',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'careToxicity',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'imageQualityNotes',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ScanStatus',
          columnDefault: '\'pendingUpload\'',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'plant_scan_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'plant_scan_fk_1',
          columns: ['plantId'],
          referenceTable: 'plant',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'plant_scan_auth_user_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'plant_scan_plant_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'plantId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _idsjcs1s.AiStatus) {
      return _idsjcs1s.AiStatus.fromJson(data) as T;
    }
    if (t == _it4z223c.AppException) {
      return _it4z223c.AppException.fromJson(data) as T;
    }
    if (t == _itvhuiq9.CommunityPost) {
      return _itvhuiq9.CommunityPost.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ii3qc46b.HealthIssueDto) {
      return _ii3qc46b.HealthIssueDto.fromJson(data) as T;
    }
    if (t == _iobfad41.HealthStatus) {
      return _iobfad41.HealthStatus.fromJson(data) as T;
    }
    if (t == _i4op8b4j.MlPredictionDto) {
      return _i4op8b4j.MlPredictionDto.fromJson(data) as T;
    }
    if (t == _iq8r87im.MlStatus) {
      return _iq8r87im.MlStatus.fromJson(data) as T;
    }
    if (t == _iupcbmr2.Plant) {
      return _iupcbmr2.Plant.fromJson(data) as T;
    }
    if (t == _ixis1qey.PlantScan) {
      return _ixis1qey.PlantScan.fromJson(data) as T;
    }
    if (t == _i6b3xmmu.ScanResultDto) {
      return _i6b3xmmu.ScanResultDto.fromJson(data) as T;
    }
    if (t == _ihifvmta.ScanStatus) {
      return _ihifvmta.ScanStatus.fromJson(data) as T;
    }
    if (t == _in1yelte.UploadTicket) {
      return _in1yelte.UploadTicket.fromJson(data) as T;
    }
    if (t == _is.getType<_idsjcs1s.AiStatus?>()) {
      return (data != null ? _idsjcs1s.AiStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_it4z223c.AppException?>()) {
      return (data != null ? _it4z223c.AppException.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_itvhuiq9.CommunityPost?>()) {
      return (data != null ? _itvhuiq9.CommunityPost.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ii3qc46b.HealthIssueDto?>()) {
      return (data != null ? _ii3qc46b.HealthIssueDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iobfad41.HealthStatus?>()) {
      return (data != null ? _iobfad41.HealthStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4op8b4j.MlPredictionDto?>()) {
      return (data != null ? _i4op8b4j.MlPredictionDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iq8r87im.MlStatus?>()) {
      return (data != null ? _iq8r87im.MlStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iupcbmr2.Plant?>()) {
      return (data != null ? _iupcbmr2.Plant.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ixis1qey.PlantScan?>()) {
      return (data != null ? _ixis1qey.PlantScan.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i6b3xmmu.ScanResultDto?>()) {
      return (data != null ? _i6b3xmmu.ScanResultDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ihifvmta.ScanStatus?>()) {
      return (data != null ? _ihifvmta.ScanStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_in1yelte.UploadTicket?>()) {
      return (data != null ? _in1yelte.UploadTicket.fromJson(data) : null) as T;
    }
    if (t == List<_i4op8b4j.MlPredictionDto>) {
      return (data as List)
              .map((e) => deserialize<_i4op8b4j.MlPredictionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_ii3qc46b.HealthIssueDto>) {
      return (data as List)
              .map((e) => deserialize<_ii3qc46b.HealthIssueDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i6ml6p23.MlPredictionDto>) {
      return (data as List)
              .map((e) => deserialize<_i6ml6p23.MlPredictionDto>(e))
              .toList()
          as T;
    }
    if (t == _is.getType<List<_i6ml6p23.MlPredictionDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i6ml6p23.MlPredictionDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_irsgkj1a.ScanResultDto>) {
      return (data as List)
              .map((e) => deserialize<_irsgkj1a.ScanResultDto>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _idsjcs1s.AiStatus => 'AiStatus',
      _it4z223c.AppException => 'AppException',
      _itvhuiq9.CommunityPost => 'CommunityPost',
      _izw8z7ou.Greeting => 'Greeting',
      _ii3qc46b.HealthIssueDto => 'HealthIssueDto',
      _iobfad41.HealthStatus => 'HealthStatus',
      _i4op8b4j.MlPredictionDto => 'MlPredictionDto',
      _iq8r87im.MlStatus => 'MlStatus',
      _iupcbmr2.Plant => 'Plant',
      _ixis1qey.PlantScan => 'PlantScan',
      _i6b3xmmu.ScanResultDto => 'ScanResultDto',
      _ihifvmta.ScanStatus => 'ScanStatus',
      _in1yelte.UploadTicket => 'UploadTicket',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'plantvision_ai.',
        '',
      );
    }

    switch (data) {
      case _idsjcs1s.AiStatus():
        return 'AiStatus';
      case _it4z223c.AppException():
        return 'AppException';
      case _itvhuiq9.CommunityPost():
        return 'CommunityPost';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ii3qc46b.HealthIssueDto():
        return 'HealthIssueDto';
      case _iobfad41.HealthStatus():
        return 'HealthStatus';
      case _i4op8b4j.MlPredictionDto():
        return 'MlPredictionDto';
      case _iq8r87im.MlStatus():
        return 'MlStatus';
      case _iupcbmr2.Plant():
        return 'Plant';
      case _ixis1qey.PlantScan():
        return 'PlantScan';
      case _i6b3xmmu.ScanResultDto():
        return 'ScanResultDto';
      case _ihifvmta.ScanStatus():
        return 'ScanStatus';
      case _in1yelte.UploadTicket():
        return 'UploadTicket';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AiStatus') {
      return deserialize<_idsjcs1s.AiStatus>(data['data']);
    }
    if (dataClassName == 'AppException') {
      return deserialize<_it4z223c.AppException>(data['data']);
    }
    if (dataClassName == 'CommunityPost') {
      return deserialize<_itvhuiq9.CommunityPost>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'HealthIssueDto') {
      return deserialize<_ii3qc46b.HealthIssueDto>(data['data']);
    }
    if (dataClassName == 'HealthStatus') {
      return deserialize<_iobfad41.HealthStatus>(data['data']);
    }
    if (dataClassName == 'MlPredictionDto') {
      return deserialize<_i4op8b4j.MlPredictionDto>(data['data']);
    }
    if (dataClassName == 'MlStatus') {
      return deserialize<_iq8r87im.MlStatus>(data['data']);
    }
    if (dataClassName == 'Plant') {
      return deserialize<_iupcbmr2.Plant>(data['data']);
    }
    if (dataClassName == 'PlantScan') {
      return deserialize<_ixis1qey.PlantScan>(data['data']);
    }
    if (dataClassName == 'ScanResultDto') {
      return deserialize<_i6b3xmmu.ScanResultDto>(data['data']);
    }
    if (dataClassName == 'ScanStatus') {
      return deserialize<_ihifvmta.ScanStatus>(data['data']);
    }
    if (dataClassName == 'UploadTicket') {
      return deserialize<_in1yelte.UploadTicket>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('plantvision_ai', this);
    _iacs.Protocol().registerHostProtocol('plantvision_ai', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _itvhuiq9.CommunityPost:
        return _itvhuiq9.CommunityPost.t;
      case _iupcbmr2.Plant:
        return _iupcbmr2.Plant.t;
      case _ixis1qey.PlantScan:
        return _ixis1qey.PlantScan.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'plantvision_ai';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
