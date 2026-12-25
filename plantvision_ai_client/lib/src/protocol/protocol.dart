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
import 'package:plantvision_ai_client/src/protocol/ml_prediction_dto.dart'
    as _iqnizlc6;
import 'package:plantvision_ai_client/src/protocol/scan_result_dto.dart'
    as _iflnbi8w;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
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
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_idsjcs1s.AiStatus>,
          _isc.getType<_it4z223c.AppException>,
          _isc.getType<_itvhuiq9.CommunityPost>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ii3qc46b.HealthIssueDto>,
          _isc.getType<_iobfad41.HealthStatus>,
          _isc.getType<_i4op8b4j.MlPredictionDto>,
          _isc.getType<_iq8r87im.MlStatus>,
          _isc.getType<_iupcbmr2.Plant>,
          _isc.getType<_ixis1qey.PlantScan>,
          _isc.getType<_i6b3xmmu.ScanResultDto>,
          _isc.getType<_ihifvmta.ScanStatus>,
          _isc.getType<_in1yelte.UploadTicket>,
          _isc.getType<_idsjcs1s.AiStatus?>,
          _isc.getType<_it4z223c.AppException?>,
          _isc.getType<_itvhuiq9.CommunityPost?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_ii3qc46b.HealthIssueDto?>,
          _isc.getType<_iobfad41.HealthStatus?>,
          _isc.getType<_i4op8b4j.MlPredictionDto?>,
          _isc.getType<_iq8r87im.MlStatus?>,
          _isc.getType<_iupcbmr2.Plant?>,
          _isc.getType<_ixis1qey.PlantScan?>,
          _isc.getType<_i6b3xmmu.ScanResultDto?>,
          _isc.getType<_ihifvmta.ScanStatus?>,
          _isc.getType<_in1yelte.UploadTicket?>,
          _isc.getType<List<_i4op8b4j.MlPredictionDto>>,
          _isc.getType<List<_ii3qc46b.HealthIssueDto>>,
          _isc.getType<List<_iqnizlc6.MlPredictionDto>>,
          _isc.getType<List<_iqnizlc6.MlPredictionDto>?>,
          _isc.getType<List<_iflnbi8w.ScanResultDto>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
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

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _isc.getType<_idsjcs1s.AiStatus?>()) {
      return (data != null ? _idsjcs1s.AiStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_it4z223c.AppException?>()) {
      return (data != null ? _it4z223c.AppException.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_itvhuiq9.CommunityPost?>()) {
      return (data != null ? _itvhuiq9.CommunityPost.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ii3qc46b.HealthIssueDto?>()) {
      return (data != null ? _ii3qc46b.HealthIssueDto.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iobfad41.HealthStatus?>()) {
      return (data != null ? _iobfad41.HealthStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i4op8b4j.MlPredictionDto?>()) {
      return (data != null ? _i4op8b4j.MlPredictionDto.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iq8r87im.MlStatus?>()) {
      return (data != null ? _iq8r87im.MlStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iupcbmr2.Plant?>()) {
      return (data != null ? _iupcbmr2.Plant.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixis1qey.PlantScan?>()) {
      return (data != null ? _ixis1qey.PlantScan.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i6b3xmmu.ScanResultDto?>()) {
      return (data != null ? _i6b3xmmu.ScanResultDto.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihifvmta.ScanStatus?>()) {
      return (data != null ? _ihifvmta.ScanStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_in1yelte.UploadTicket?>()) {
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
    if (t == List<_iqnizlc6.MlPredictionDto>) {
      return (data as List)
              .map((e) => deserialize<_iqnizlc6.MlPredictionDto>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iqnizlc6.MlPredictionDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iqnizlc6.MlPredictionDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iflnbi8w.ScanResultDto>) {
      return (data as List)
              .map((e) => deserialize<_iflnbi8w.ScanResultDto>(e))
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
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('plantvision_ai', this);
    _iacc.Protocol().registerHostProtocol('plantvision_ai', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
