import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/services/offline_disease_report_service.dart';

/// Complete offline scan record saved locally on the device (no cloud required).
class OfflineScanRecord {
  const OfflineScanRecord({
    required this.id,
    required this.createdAt,
    required this.report,
    this.localImagePath,
    this.qualityWarning,
  });

  final String id;
  final DateTime createdAt;
  final OfflineDiseaseReport report;
  final String? localImagePath;
  final String? qualityWarning;

  bool get isHealthy => report.isHealthy;
  bool get isUncertain => report.isUncertain;

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'localImagePath': localImagePath,
    'qualityWarning': qualityWarning,
    'report': report.toJson(),
  };

  factory OfflineScanRecord.fromJson(Map<String, dynamic> json) {
    final rawReport = json['report'];
    return OfflineScanRecord(
      id: (json['id'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now().toUtc(),
      localImagePath: json['localImagePath'] as String?,
      qualityWarning: json['qualityWarning'] as String?,
      report: rawReport is Map<String, dynamic>
          ? OfflineDiseaseReport.fromJson(rawReport)
          : OfflineDiseaseReport.fromJson(
              Map<String, dynamic>.from(rawReport as Map),
            ),
    );
  }
}

/// Abstract local store so unit/widget tests run cleanly in memory.
abstract class OfflineScanHistoryStore {
  Future<List<OfflineScanRecord>> loadAll();
  Future<OfflineScanRecord> saveScan({
    required OfflineDiseaseReport report,
    Uint8List? imageBytes,
    String? qualityWarning,
  });
  Future<void> deleteById(String id);
  Future<void> clearAll();
  Future<Uint8List?> readImageBytes(OfflineScanRecord record);
}

/// Persistent file-backed store using the app's private documents directory.
/// Works 100% offline across app restarts without external servers or SQLite setup.
class FileOfflineScanHistoryStore implements OfflineScanHistoryStore {
  FileOfflineScanHistoryStore({Future<Directory> Function()? baseDirProvider})
    : _baseDirProvider = baseDirProvider ?? _defaultBaseDir;

  static const String _folderName = 'plantvision_offline_history';
  static const String _indexFileName = 'scans_index.json';
  static const String _imagesDirName = 'images';
  static const int maxSavedScans = 100;

  final Future<Directory> Function() _baseDirProvider;

  static Future<Directory> _defaultBaseDir() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, _folderName));
  }

  Future<File> _indexFile() async {
    final base = await _baseDirProvider();
    if (!base.existsSync()) {
      await base.create(recursive: true);
    }
    return File(p.join(base.path, _indexFileName));
  }

  Future<Directory> _imagesDir() async {
    final base = await _baseDirProvider();
    final dir = Directory(p.join(base.path, _imagesDirName));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<void> _writeRecords(List<OfflineScanRecord> records) async {
    final file = await _indexFile();
    final tmp = File('${file.path}.tmp');
    final encoded = jsonEncode(
      records.map((r) => r.toJson()).toList(growable: false),
    );
    await tmp.writeAsString(encoded, flush: true);
    try {
      await tmp.rename(file.path);
    } on FileSystemException {
      if (file.existsSync()) {
        await file.delete();
      }
      await tmp.rename(file.path);
    }
  }

  @override
  Future<List<OfflineScanRecord>> loadAll() async {
    if (kIsWeb) return const [];
    try {
      final file = await _indexFile();
      if (!file.existsSync()) return const [];
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final records = <OfflineScanRecord>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          records.add(OfflineScanRecord.fromJson(item));
        } else if (item is Map) {
          records.add(
            OfflineScanRecord.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
      records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return records;
    } catch (e) {
      debugPrint('Failed to load offline scan history: $e');
      return const [];
    }
  }

  @override
  Future<OfflineScanRecord> saveScan({
    required OfflineDiseaseReport report,
    Uint8List? imageBytes,
    String? qualityWarning,
  }) async {
    final now = DateTime.now().toUtc();
    final id = 'scan_${now.microsecondsSinceEpoch}';
    if (kIsWeb) {
      return OfflineScanRecord(
        id: id,
        createdAt: now,
        report: report,
        qualityWarning: qualityWarning,
      );
    }

    String? imagePath;
    if (imageBytes != null && imageBytes.isNotEmpty) {
      final imgDir = await _imagesDir();
      final imgFile = File(p.join(imgDir.path, '$id.jpg'));
      await imgFile.writeAsBytes(imageBytes, flush: true);
      imagePath = imgFile.path;
    }

    final record = OfflineScanRecord(
      id: id,
      createdAt: now,
      report: report,
      localImagePath: imagePath,
      qualityWarning: qualityWarning,
    );

    final existing = await loadAll();
    final updated = <OfflineScanRecord>[record, ...existing];
    if (updated.length > maxSavedScans) {
      final removed = updated.sublist(maxSavedScans);
      for (final old in removed) {
        await _tryDeleteImage(old.localImagePath);
      }
      updated.removeRange(maxSavedScans, updated.length);
    }
    await _writeRecords(updated);
    return record;
  }

  @override
  Future<void> deleteById(String id) async {
    if (kIsWeb) return;
    final existing = await loadAll();
    OfflineScanRecord? target;
    final remaining = <OfflineScanRecord>[];
    for (final rec in existing) {
      if (rec.id == id) {
        target = rec;
      } else {
        remaining.add(rec);
      }
    }
    await _writeRecords(remaining);
    if (target != null) {
      await _tryDeleteImage(target.localImagePath);
    }
  }

  @override
  Future<void> clearAll() async {
    if (kIsWeb) return;
    final existing = await loadAll();
    for (final rec in existing) {
      await _tryDeleteImage(rec.localImagePath);
    }
    await _writeRecords(const []);
  }

  @override
  Future<Uint8List?> readImageBytes(OfflineScanRecord record) async {
    if (kIsWeb) return null;
    final path = record.localImagePath;
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!file.existsSync()) return null;
    return file.readAsBytes();
  }

  Future<void> _tryDeleteImage(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final f = File(path);
      if (f.existsSync()) {
        await f.delete();
      }
    } catch (_) {}
  }
}

final offlineScanHistoryStoreProvider = Provider<OfflineScanHistoryStore>(
  (ref) => FileOfflineScanHistoryStore(),
);

final offlineScanHistoryProvider =
    FutureProvider.autoDispose<List<OfflineScanRecord>>((ref) async {
      final store = ref.read(offlineScanHistoryStoreProvider);
      return store.loadAll();
    });
