import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass/glass.dart';
import '../../shared/widgets/offline_report_view.dart';
import '../scanner/offline_scan_history_store.dart';

/// Displays a saved offline scan record with original local photo,
/// complete disease report, Top-1/Top-3 predictions, and delete action.
class OfflineScanDetailPage extends ConsumerStatefulWidget {
  const OfflineScanDetailPage({super.key, required this.record});

  final OfflineScanRecord record;

  @override
  ConsumerState<OfflineScanDetailPage> createState() =>
      _OfflineScanDetailPageState();
}

class _OfflineScanDetailPageState extends ConsumerState<OfflineScanDetailPage> {
  Uint8List? _imageBytes;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final store = ref.read(offlineScanHistoryStoreProvider);
    final bytes = await store.readImageBytes(widget.record);
    if (mounted) {
      setState(() => _imageBytes = bytes);
    }
  }

  Future<void> _confirmAndDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete saved scan?'),
        content: const Text(
          'This removes the local report and saved photo from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _deleting = true);
    await ref
        .read(offlineScanHistoryStoreProvider)
        .deleteById(widget.record.id);
    ref.invalidate(offlineScanHistoryProvider);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight + 12;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        titleText: 'Saved Offline Report',
        actions: [
          IconButton(
            tooltip: 'Delete scan',
            onPressed: _deleting ? null : _confirmAndDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: BotanicalBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final vp = Responsive.classForWidth(constraints.maxWidth);
            final padH = Responsive.horizontalPadding(vp);
            final maxW = vp == ViewportClass.desktop
                ? Responsive.desktopMaxContentWidth
                : (vp == ViewportClass.tablet
                      ? Responsive.tabletMaxContentWidth
                      : double.infinity);

            return ResponsiveContentFrame(
              maxWidth: maxW,
              child: ListView(
                padding: EdgeInsets.fromLTRB(padH, topInset, padH, 32),
                children: [
                  OfflineReportView(
                    report: widget.record.report,
                    imageBytes: _imageBytes,
                    qualityWarning: widget.record.qualityWarning,
                    footerActions: GlassButton(
                      label: _deleting ? 'Deleting...' : 'Delete Saved Report',
                      icon: Icons.delete_outline_rounded,
                      variant: GlassButtonVariant.secondary,
                      expand: true,
                      onPressed: _deleting ? null : _confirmAndDelete,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
