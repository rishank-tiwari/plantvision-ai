// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plantvision_ai_client/plantvision_ai_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/theme/app_theme.dart';

/// Snapshot of the user's real Serverpod scan history.
/// Never contains fabricated or placeholder scan entries.
class ScanHistorySnapshot {
  const ScanHistorySnapshot({
    required this.isAuthenticated,
    required this.scans,
    this.errorMessage,
  });

  final bool isAuthenticated;
  final List<ScanResultDto> scans;
  final String? errorMessage;

  int get totalCount => scans.length;

  int get healthyCount => scans
      .where(
        (s) =>
            s.scan.healthStatus == HealthStatus.healthy ||
            s.scan.healthStatus == HealthStatus.thriving,
      )
      .length;

  int get attentionCount => scans
      .where(
        (s) =>
            s.scan.healthStatus == HealthStatus.needsAttention ||
            s.scan.healthStatus == HealthStatus.critical,
      )
      .length;

  /// Returns average health score only from real scans that have one.
  double? get averageHealthScore {
    final scores = scans
        .map((s) => s.scan.healthScore)
        .whereType<int>()
        .toList(growable: false);
    if (scores.isEmpty) return null;
    final sum = scores.reduce((a, b) => a + b);
    return sum / scores.length;
  }
}

/// Optional override hook for widget testing without an initialized Client.
final scanHistoryLoaderProvider =
    Provider<Future<ScanHistorySnapshot> Function()>((ref) {
      return () async {
        bool isAuth = false;
        try {
          isAuth = client.auth.isAuthenticated;
        } catch (_) {
          return const ScanHistorySnapshot(isAuthenticated: false, scans: []);
        }

        if (!isAuth) {
          return const ScanHistorySnapshot(isAuthenticated: false, scans: []);
        }

        try {
          final scans = await client.scanner.getScanHistory(
            limit: 20,
            offset: 0,
          );
          return ScanHistorySnapshot(isAuthenticated: true, scans: scans);
        } catch (e) {
          debugPrint('Failed to load scan history: $e');
          return const ScanHistorySnapshot(
            isAuthenticated: true,
            scans: [],
            errorMessage: 'Could not load scan history from server.',
          );
        }
      };
    });

final scanHistoryProvider = FutureProvider.autoDispose<ScanHistorySnapshot>((
  ref,
) async {
  final loader = ref.read(scanHistoryLoaderProvider);
  return loader();
});

String formatScanTimestamp(DateTime dt) {
  final local = dt.toLocal();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final month = months[local.month - 1];
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${local.day} $month ${local.year}, $hour:$minute';
}

String formatHealthStatusLabel(HealthStatus status) {
  switch (status) {
    case HealthStatus.thriving:
      return 'Thriving';
    case HealthStatus.healthy:
      return 'Healthy';
    case HealthStatus.needsAttention:
      return 'Needs attention';
    case HealthStatus.critical:
      return 'Critical';
    case HealthStatus.unknown:
      return 'Unknown';
  }
}

Color healthStatusColor(HealthStatus status) {
  switch (status) {
    case HealthStatus.thriving:
    case HealthStatus.healthy:
      return AppTheme.emerald;
    case HealthStatus.needsAttention:
      return AppTheme.warning;
    case HealthStatus.critical:
      return AppTheme.error;
    case HealthStatus.unknown:
      return AppTheme.secondaryText;
  }
}

String displayTitleForScan(ScanResultDto dto) {
  final scan = dto.scan;
  if (scan.commonName != null && scan.commonName!.trim().isNotEmpty) {
    return scan.commonName!;
  }
  if (scan.mlTopLabel != null && scan.mlTopLabel!.trim().isNotEmpty) {
    return scan.mlTopLabel!.replaceAll('___', ' • ').replaceAll('_', ' ');
  }
  return 'Plant Scan #${scan.id ?? '-'}';
}
