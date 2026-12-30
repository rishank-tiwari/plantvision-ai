import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';

import 'plant_ml_service.dart';

/// Confidence & diagnostic safety state for an offline report.
enum OfflineReportState {
  confident,
  lowConfidence,
  ambiguous,
  unsupported,
  unavailable,
}

/// Scientifically grounded offline disease record for one of the 38 classes.
class DiseaseKnowledgeEntry {
  const DiseaseKnowledgeEntry({
    required this.classIndex,
    required this.className,
    required this.cropName,
    required this.diseaseName,
    required this.diseaseStatus,
    required this.overview,
    required this.commonSymptoms,
    required this.commonCauses,
    required this.pathogenInformation,
    required this.favorableConditions,
    required this.spreadInformation,
    required this.immediateManagement,
    required this.preventiveMeasures,
    required this.longTermManagement,
    required this.monitoringGuidance,
    required this.whenToConsultExperts,
    required this.sourceReferences,
  });

  final int classIndex;
  final String className;
  final String cropName;
  final String diseaseName;
  final String diseaseStatus; // 'healthy' | 'diseased'
  final String overview;
  final List<String> commonSymptoms;
  final List<String> commonCauses;
  final String pathogenInformation;
  final String favorableConditions;
  final String spreadInformation;
  final List<String> immediateManagement;
  final List<String> preventiveMeasures;
  final List<String> longTermManagement;
  final String monitoringGuidance;
  final String whenToConsultExperts;
  final List<String> sourceReferences;

  bool get isHealthy => diseaseStatus.toLowerCase() == 'healthy';

  factory DiseaseKnowledgeEntry.fromJson(Map<String, dynamic> json) {
    List<String> strList(String key) {
      final raw = json[key];
      if (raw is List) {
        return raw.whereType<String>().toList(growable: false);
      }
      return const [];
    }

    return DiseaseKnowledgeEntry(
      classIndex: (json['class_index'] as num).toInt(),
      className: json['class_name'] as String,
      cropName: json['crop_name'] as String,
      diseaseName: json['disease_name'] as String,
      diseaseStatus: json['disease_status'] as String,
      overview: json['overview'] as String,
      commonSymptoms: strList('common_symptoms'),
      commonCauses: strList('common_causes'),
      pathogenInformation: json['pathogen_information'] as String,
      favorableConditions: json['favorable_conditions'] as String,
      spreadInformation: json['spread_information'] as String,
      immediateManagement: strList('immediate_management'),
      preventiveMeasures: strList('preventive_measures'),
      longTermManagement: strList('long_term_management'),
      monitoringGuidance: json['monitoring_guidance'] as String,
      whenToConsultExperts: json['when_to_consult_experts'] as String,
      sourceReferences: strList('source_references'),
    );
  }
}

/// Complete locally generated plant disease report (zero cloud/Gemini dependency).
class OfflineDiseaseReport {
  const OfflineDiseaseReport({
    required this.reportState,
    required this.classIndex,
    required this.className,
    required this.cropName,
    required this.diseaseName,
    required this.diseaseStatus,
    required this.predictionConfidence,
    required this.topPredictions,
    required this.diseaseOverview,
    required this.symptoms,
    required this.possibleCauses,
    required this.pathogenInformation,
    required this.favorableConditions,
    required this.spreadInformation,
    required this.immediateManagement,
    required this.managementRecommendations,
    required this.prevention,
    required this.longTermManagement,
    required this.monitoringGuidance,
    required this.expertAdvice,
    required this.sourceReferences,
    required this.diagnosisLimitations,
    required this.uncertaintyNote,
    required this.modelName,
    required this.modelVersion,
    required this.knowledgeBaseVersion,
    required this.generatedAt,
  });

  final OfflineReportState reportState;
  final int? classIndex;
  final String? className;
  final String cropName;
  final String diseaseName;
  final String diseaseStatus; // 'healthy' | 'diseased' | 'uncertain' | 'unavailable'
  final double? predictionConfidence;
  final List<MlPredictionDto> topPredictions;
  final String diseaseOverview;
  final List<String> symptoms;
  final List<String> possibleCauses;
  final String pathogenInformation;
  final String favorableConditions;
  final String spreadInformation;
  final List<String> immediateManagement;
  final List<String> managementRecommendations;
  final List<String> prevention;
  final List<String> longTermManagement;
  final String monitoringGuidance;
  final String expertAdvice;
  final List<String> sourceReferences;
  final List<String> diagnosisLimitations;
  final String? uncertaintyNote;
  final String modelName;
  final String modelVersion;
  final String knowledgeBaseVersion;
  final DateTime generatedAt;

  bool get isHealthy =>
      reportState == OfflineReportState.confident &&
      diseaseStatus.toLowerCase() == 'healthy';

  bool get isUnsupported => reportState == OfflineReportState.unsupported;

  bool get isUncertain =>
      reportState == OfflineReportState.lowConfidence ||
      reportState == OfflineReportState.ambiguous ||
      reportState == OfflineReportState.unsupported;

  Map<String, dynamic> toJson() => {
    'reportState': reportState.name,
    'classIndex': classIndex,
    'className': className,
    'cropName': cropName,
    'diseaseName': diseaseName,
    'diseaseStatus': diseaseStatus,
    'predictionConfidence': predictionConfidence,
    'topPredictions': topPredictions
        .map((p) => {'label': p.label, 'confidence': p.confidence})
        .toList(growable: false),
    'diseaseOverview': diseaseOverview,
    'symptoms': symptoms,
    'possibleCauses': possibleCauses,
    'pathogenInformation': pathogenInformation,
    'favorableConditions': favorableConditions,
    'spreadInformation': spreadInformation,
    'immediateManagement': immediateManagement,
    'managementRecommendations': managementRecommendations,
    'prevention': prevention,
    'longTermManagement': longTermManagement,
    'monitoringGuidance': monitoringGuidance,
    'expertAdvice': expertAdvice,
    'sourceReferences': sourceReferences,
    'diagnosisLimitations': diagnosisLimitations,
    'uncertaintyNote': uncertaintyNote,
    'modelName': modelName,
    'modelVersion': modelVersion,
    'knowledgeBaseVersion': knowledgeBaseVersion,
    'generatedAt': generatedAt.toUtc().toIso8601String(),
  };

  factory OfflineDiseaseReport.fromJson(Map<String, dynamic> json) {
    List<String> strList(String key) {
      final raw = json[key];
      if (raw is List) {
        return raw.whereType<String>().toList(growable: false);
      }
      return const [];
    }

    final rawPreds = json['topPredictions'];
    final preds = <MlPredictionDto>[];
    if (rawPreds is List) {
      for (final item in rawPreds) {
        if (item is Map) {
          preds.add(
            MlPredictionDto(
              label: (item['label'] ?? '').toString(),
              confidence: ((item['confidence'] ?? 0.0) as num).toDouble(),
            ),
          );
        }
      }
    }

    final stateName = (json['reportState'] ?? 'unavailable').toString();
    final state = OfflineReportState.values.firstWhere(
      (s) => s.name == stateName,
      orElse: () => OfflineReportState.unavailable,
    );

    return OfflineDiseaseReport(
      reportState: state,
      classIndex: (json['classIndex'] as num?)?.toInt(),
      className: json['className'] as String?,
      cropName: (json['cropName'] ?? 'Unknown').toString(),
      diseaseName: (json['diseaseName'] ?? 'Unknown').toString(),
      diseaseStatus: (json['diseaseStatus'] ?? 'uncertain').toString(),
      predictionConfidence: (json['predictionConfidence'] as num?)?.toDouble(),
      topPredictions: preds,
      diseaseOverview: (json['diseaseOverview'] ?? '').toString(),
      symptoms: strList('symptoms'),
      possibleCauses: strList('possibleCauses'),
      pathogenInformation: (json['pathogenInformation'] ?? '').toString(),
      favorableConditions: (json['favorableConditions'] ?? '').toString(),
      spreadInformation: (json['spreadInformation'] ?? '').toString(),
      immediateManagement: strList('immediateManagement'),
      managementRecommendations: strList('managementRecommendations'),
      prevention: strList('prevention'),
      longTermManagement: strList('longTermManagement'),
      monitoringGuidance: (json['monitoringGuidance'] ?? '').toString(),
      expertAdvice: (json['expertAdvice'] ?? '').toString(),
      sourceReferences: strList('sourceReferences'),
      diagnosisLimitations: strList('diagnosisLimitations'),
      uncertaintyNote: json['uncertaintyNote'] as String?,
      modelName: (json['modelName'] ?? PlantMLService.defaultModelName)
          .toString(),
      modelVersion:
          (json['modelVersion'] ?? PlantMLService.defaultModelVersion)
              .toString(),
      knowledgeBaseVersion: (json['knowledgeBaseVersion'] ?? 'unknown')
          .toString(),
      generatedAt:
          DateTime.tryParse((json['generatedAt'] ?? '').toString()) ??
          DateTime.now().toUtc(),
    );
  }
}

/// Offline report engine reading bundled `assets/ml/plant_disease_knowledge.json`.
/// Never makes any network, Serverpod, or Gemini call.
class OfflineDiseaseReportService {
  OfflineDiseaseReportService({
    AssetBundle? assetBundle,
    this.knowledgeAssetPath = defaultKnowledgeAssetPath,
    this.labelsAssetPath = PlantMLService.defaultLabelsAssetPath,
  }) : _bundle = assetBundle ?? rootBundle;

  static const String defaultKnowledgeAssetPath =
      'assets/ml/plant_disease_knowledge.json';
  static const int expectedClassCount = PlantMLService.expectedClassCount;

  static const List<String> standardLimitations = [
    'This on-device model recognizes only 38 PlantVillage crop/leaf-condition classes and is not a universal plant species identifier.',
    'Non-leaf, blurry, heavily shadowed, or unfamiliar crop photos cannot always be rejected automatically and may still return a class label.',
    'Model confidence reflects relative class probability — it is NOT a guarantee of diagnostic certainty.',
    'This model does NOT measure disease severity, lesion area, or damaged-leaf percentage.',
    'Management guidance is educational and does not guarantee crop recovery or prescribe chemical dosages. Confirm with a local KVK, Horticulture Officer, or agricultural university before applying treatments.',
  ];

  final AssetBundle _bundle;
  final String knowledgeAssetPath;
  final String labelsAssetPath;

  String _knowledgeBaseVersion = 'unknown';
  List<DiseaseKnowledgeEntry> _entries = const [];
  Map<String, DiseaseKnowledgeEntry> _byClassName = const {};
  bool _loaded = false;

  bool get isLoaded => _loaded;
  String get knowledgeBaseVersion => _knowledgeBaseVersion;
  List<DiseaseKnowledgeEntry> get entries =>
      List<DiseaseKnowledgeEntry>.unmodifiable(_entries);

  /// Loads and strictly validates all 38 knowledge entries against `labels.txt`.
  Future<void> initialize() async {
    if (_loaded) return;

    final rawKb = await _bundle.loadString(knowledgeAssetPath);
    final rawLabels = await _bundle.loadString(labelsAssetPath);
    final labels = PlantMLService.parseLabels(rawLabels);
    if (labels.length != expectedClassCount) {
      throw StateError(
        'Expected $expectedClassCount labels in $labelsAssetPath, found ${labels.length}.',
      );
    }

    final decoded = jsonDecode(rawKb);
    if (decoded is! Map<String, dynamic>) {
      throw StateError('Invalid knowledge base JSON root structure.');
    }
    final rawEntries = decoded['entries'];
    if (rawEntries is! List || rawEntries.length != expectedClassCount) {
      throw StateError(
        'Expected $expectedClassCount knowledge base entries, found ${rawEntries is List ? rawEntries.length : 0}.',
      );
    }

    final parsed = <DiseaseKnowledgeEntry>[];
    final byName = <String, DiseaseKnowledgeEntry>{};
    for (var i = 0; i < rawEntries.length; i++) {
      final item = rawEntries[i];
      if (item is! Map<String, dynamic>) {
        throw StateError('Invalid entry at index $i in knowledge base.');
      }
      final entry = DiseaseKnowledgeEntry.fromJson(item);
      if (entry.classIndex != i || entry.className != labels[i]) {
        throw StateError(
          'Knowledge base mismatch at index $i: '
          'got (${entry.classIndex}, "${entry.className}"), '
          'expected ($i, "${labels[i]}").',
        );
      }
      parsed.add(entry);
      byName[entry.className] = entry;
    }

    _knowledgeBaseVersion =
        (decoded['knowledge_base_version'] ?? '1.0.0').toString();
    _entries = parsed;
    _byClassName = byName;
    _loaded = true;
  }

  DiseaseKnowledgeEntry? entryForClassName(String className) =>
      _byClassName[className];

  DiseaseKnowledgeEntry? entryForIndex(int index) {
    if (index < 0 || index >= _entries.length) return null;
    return _entries[index];
  }

  /// Generates a complete offline plant disease report from a [PlantMlResult].
  Future<OfflineDiseaseReport> generateReport(
    PlantMlResult mlResult, {
    String? qualityWarning,
    DateTime? timestamp,
  }) async {
    await initialize();
    final now = (timestamp ?? DateTime.now()).toUtc();

    if (mlResult.status == MlStatus.unavailable ||
        mlResult.topPredictions.isEmpty ||
        mlResult.topLabel == null) {
      return OfflineDiseaseReport(
        reportState: OfflineReportState.unavailable,
        classIndex: null,
        className: null,
        cropName: 'Unknown',
        diseaseName: 'On-Device Diagnosis Unavailable',
        diseaseStatus: 'unavailable',
        predictionConfidence: null,
        topPredictions: mlResult.topPredictions,
        diseaseOverview:
            mlResult.message ??
            'No on-device ML prediction was produced for this image.',
        symptoms: const [],
        possibleCauses: const [],
        pathogenInformation: 'Not available.',
        favorableConditions: 'Not available.',
        spreadInformation: 'Not available.',
        immediateManagement: const [
          'Capture a sharp, well-lit photograph of a single leaf on a plain background and try again.',
        ],
        managementRecommendations: const [],
        prevention: const [],
        longTermManagement: const [],
        monitoringGuidance:
            'Re-scan on an Android device with the bundled TFLite model enabled.',
        expertAdvice:
            'If your plant shows visible symptoms, consult your local Krishi Vigyan Kendra (KVK), Horticulture Officer, or agricultural university.',
        sourceReferences: const [],
        diagnosisLimitations: standardLimitations,
        uncertaintyNote: mlResult.message,
        modelName: mlResult.modelName,
        modelVersion: mlResult.modelVersion,
        knowledgeBaseVersion: _knowledgeBaseVersion,
        generatedAt: now,
      );
    }

    if (mlResult.isOutOfDistribution) {
      final reasonsText = mlResult.oodReasons.isNotEmpty
          ? mlResult.oodReasons.join(' ')
          : 'Image or prediction distribution does not match a supported single-leaf photograph.';
      final noteParts = <String>[
        if (qualityWarning != null && qualityWarning.trim().isNotEmpty)
          qualityWarning.trim(),
        'Unsupported or non-leaf image detected. $reasonsText '
        'No disease diagnosis was issued.',
      ];
      return OfflineDiseaseReport(
        reportState: OfflineReportState.unsupported,
        classIndex: null,
        className: null,
        cropName: 'Unsupported / Non-Leaf Image',
        diseaseName: 'No Confirmed Diagnosis',
        diseaseStatus: 'unsupported',
        predictionConfidence: mlResult.topConfidence,
        topPredictions: mlResult.topPredictions,
        diseaseOverview:
            'This image does not appear to be a clear single leaf from one of the 38 supported PlantVillage crop classes. '
            'To prevent misleading advice, PlantVision AI will not treat the raw model match below as a diagnosis.',
        symptoms: const [],
        possibleCauses: const [],
        pathogenInformation: 'Not applicable — input rejected by reliability gate.',
        favorableConditions: 'Not applicable.',
        spreadInformation: 'Not applicable.',
        immediateManagement: const [
          'Place a single leaf from a supported crop against a plain background in bright natural daylight and retake the photo.',
          'Avoid screenshots, whole fruit/produce close-ups, distant field views, or crops outside the supported 38-class list.',
        ],
        managementRecommendations: const [],
        prevention: const [],
        longTermManagement: const [],
        monitoringGuidance:
            'Retake with a single supported leaf filling most of the frame before reviewing disease guidance.',
        expertAdvice:
            'For unsupported crops (such as wheat, rice, cotton, mango, banana, brinjal, or okra), consult your local Krishi Vigyan Kendra (KVK) or agricultural officer.',
        sourceReferences: const [],
        diagnosisLimitations: standardLimitations,
        uncertaintyNote: noteParts.join(' '),
        modelName: mlResult.modelName,
        modelVersion: mlResult.modelVersion,
        knowledgeBaseVersion: _knowledgeBaseVersion,
        generatedAt: now,
      );
    }

    final top1 = mlResult.topPredictions.first;
    final entry = _byClassName[top1.label];
    if (entry == null) {
      return OfflineDiseaseReport(
        reportState: OfflineReportState.unavailable,
        classIndex: null,
        className: top1.label,
        cropName: 'Unknown',
        diseaseName: PlantMLService.formatLabel(top1.label),
        diseaseStatus: 'unavailable',
        predictionConfidence: top1.confidence,
        topPredictions: mlResult.topPredictions,
        diseaseOverview:
            'No local knowledge base record matched predicted label "${top1.label}".',
        symptoms: const [],
        possibleCauses: const [],
        pathogenInformation: 'Not available.',
        favorableConditions: 'Not available.',
        spreadInformation: 'Not available.',
        immediateManagement: const [],
        managementRecommendations: const [],
        prevention: const [],
        longTermManagement: const [],
        monitoringGuidance: 'Verify assets/ml/plant_disease_knowledge.json.',
        expertAdvice: 'Consult a local agricultural expert for confirmation.',
        sourceReferences: const [],
        diagnosisLimitations: standardLimitations,
        uncertaintyNote: 'Label was not found in the local knowledge base.',
        modelName: mlResult.modelName,
        modelVersion: mlResult.modelVersion,
        knowledgeBaseVersion: _knowledgeBaseVersion,
        generatedAt: now,
      );
    }

    final top2Conf = mlResult.topPredictions.length > 1
        ? mlResult.topPredictions[1].confidence
        : 0.0;
    final margin = top1.confidence - top2Conf;
    final entropy = mlResult.normalizedEntropy ??
        PlantMLService.computeNormalizedEntropy(
          mlResult.topPredictions.map((p) => p.confidence).toList(),
        );
    final isHighEntropy =
        mlResult.normalizedEntropy != null &&
        entropy > PlantMLService.maxEntropyForConfident;
    final hasQualityWarning =
        qualityWarning != null && qualityWarning.trim().isNotEmpty;
    final isBimodalAmbiguous =
        top1.confidence >= PlantMLService.confidenceThreshold &&
        margin < PlantMLService.minTopMargin &&
        entropy <= 0.35;
    final isMlFlaggedLowConf =
        mlResult.decisionState == PlantMlDecisionState.lowConfidence ||
        mlResult.decisionState == PlantMlDecisionState.poorQuality;
    final isLowConf =
        top1.confidence < PlantMLService.confidenceThreshold ||
        hasQualityWarning ||
        isMlFlaggedLowConf ||
        (isHighEntropy && !isBimodalAmbiguous);
    final isAmbiguous = !isLowConf && isBimodalAmbiguous;

    final reportState = isLowConf
        ? OfflineReportState.lowConfidence
        : (isAmbiguous
              ? OfflineReportState.ambiguous
              : OfflineReportState.confident);

    final notes = <String>[];
    if (qualityWarning != null && qualityWarning.trim().isNotEmpty) {
      notes.add(qualityWarning.trim());
    }
    if (hasQualityWarning &&
        !isHighEntropy &&
        top1.confidence >= PlantMLService.confidenceThreshold) {
      notes.add(
        'Result downgraded from confident because image quality may distort the prediction. '
        'Please retake a sharp, well-lit single-leaf photo before relying on these notes.',
      );
    } else if (isHighEntropy &&
        top1.confidence >= PlantMLService.confidenceThreshold) {
      notes.add(
        'Uncertain prediction spread across multiple classes '
        '(entropy ${(entropy * 100).toStringAsFixed(0)}%). '
        'This photo may be blurry, off-domain, or from an unsupported crop. '
        'Please retake a sharp single-leaf photo in neutral daylight.',
      );
    } else if (isMlFlaggedLowConf &&
        !hasQualityWarning &&
        top1.confidence >= PlantMLService.confidenceThreshold &&
        mlResult.message != null &&
        mlResult.message!.trim().isNotEmpty) {
      notes.add(mlResult.message!.trim());
    } else if (isLowConf) {
      notes.add(
        'Low confidence (${(top1.confidence * 100).toStringAsFixed(1)}%). '
        'This photo may be unclear, poorly lit, a non-leaf object, or a crop/disease outside the 38 tracked classes. '
        'Please retake a sharp single-leaf photo in bright natural light before relying on the reference notes below.',
      );
    } else if (isAmbiguous) {
      notes.add(
        'Ambiguous prediction: top matches are very close (gap ${(margin * 100).toStringAsFixed(1)}%). '
        'Compare all Top-3 possibilities below and confirm with a KVK or plant pathologist.',
      );
    }

    final mergedManagement = <String>[
      ...entry.immediateManagement,
      ...entry.longTermManagement,
    ];

    return OfflineDiseaseReport(
      reportState: reportState,
      classIndex: entry.classIndex,
      className: entry.className,
      cropName: entry.cropName,
      diseaseName: entry.diseaseName,
      diseaseStatus: entry.diseaseStatus,
      predictionConfidence: top1.confidence,
      topPredictions: mlResult.topPredictions,
      diseaseOverview: entry.overview,
      symptoms: entry.commonSymptoms,
      possibleCauses: entry.commonCauses,
      pathogenInformation: entry.pathogenInformation,
      favorableConditions: entry.favorableConditions,
      spreadInformation: entry.spreadInformation,
      immediateManagement: entry.immediateManagement,
      managementRecommendations: mergedManagement,
      prevention: entry.preventiveMeasures,
      longTermManagement: entry.longTermManagement,
      monitoringGuidance: entry.monitoringGuidance,
      expertAdvice: entry.whenToConsultExperts,
      sourceReferences: entry.sourceReferences,
      diagnosisLimitations: standardLimitations,
      uncertaintyNote: notes.isEmpty ? null : notes.join(' '),
      modelName: mlResult.modelName,
      modelVersion: mlResult.modelVersion,
      knowledgeBaseVersion: _knowledgeBaseVersion,
      generatedAt: now,
    );
  }
}
