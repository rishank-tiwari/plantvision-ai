import 'package:flutter/foundation.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../screens/sign_in_screen.dart';
import '../../shared/widgets/glass/glass.dart';
import 'scan_history_provider.dart';
import 'scan_result_screen.dart';
import 'scanner_controller.dart';

/// Design 04 Glassmorphism AI Plant Scanner.
///
/// Offline-first scanning pipeline:
/// Camera/Gallery -> ImagePreprocessor (Resize 224x224 + quality/OOD checks) ->
/// MobileNetV3-Small FP16 (38 classes) -> OfflineDiseaseReportService ->
/// Local Scan History (optional Serverpod/Gemini check remains user-triggered).
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  bool _isSignedIn = false;
  bool _hasClient = false;

  @override
  void initState() {
    super.initState();
    try {
      _isSignedIn = client.auth.isAuthenticated;
      client.auth.authInfoListenable.addListener(_onAuthChanged);
      _hasClient = true;
    } catch (_) {
      _hasClient = false;
      _isSignedIn = false;
    }
  }

  @override
  void dispose() {
    if (_hasClient) {
      client.auth.authInfoListenable.removeListener(_onAuthChanged);
    }
    super.dispose();
  }

  void _onAuthChanged() {
    if (!mounted) return;
    setState(() => _isSignedIn = client.auth.isAuthenticated);
  }

  Future<void> _openSignIn() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (routeContext) => Scaffold(
          extendBodyBehindAppBar: true,
          appBar: const GlassAppBar(titleText: 'Sign In'),
          body: BotanicalBackground(
            child: Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(routeContext).top + kToolbarHeight,
              ),
              child: SignInScreen(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: GlassCard(
                      enableBlur: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 48,
                            color: AppTheme.emerald,
                          ),
                          const SizedBox(height: 12),
                          const Text('Signed in to PlantVision AI.'),
                          const SizedBox(height: 16),
                          GlassButton(
                            label: 'Continue Scanning',
                            expand: true,
                            onPressed: () => Navigator.of(routeContext).pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openResult() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const ScanResultScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(scannerControllerProvider);
    final controller = ref.read(scannerControllerProvider.notifier);

    ref.listen<ScannerState>(scannerControllerProvider, (previous, next) {
      if (!mounted) return;
      if (next.stage == ScanPipelineStage.completed &&
          previous?.stage != ScanPipelineStage.completed) {
        ref.invalidate(scanHistoryProvider);
      }
      final enteredResult =
          next.stage == ScanPipelineStage.completed ||
          next.stage == ScanPipelineStage.readyLocal;
      final wasResult =
          previous?.stage == ScanPipelineStage.completed ||
          previous?.stage == ScanPipelineStage.readyLocal;
      if (enteredResult && !wasResult && next.mlResult != null) {
        _openResult();
      }
    });

    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight + 8;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        titleText: 'AI Plant Scanner',
        actions: [
          if (_isSignedIn)
            TextButton.icon(
              onPressed: () async => client.auth.signOutDevice(),
              icon: const Icon(Icons.logout, size: 17),
              label: const Text('Sign out'),
            )
          else if (_hasClient)
            TextButton.icon(
              onPressed: _openSignIn,
              icon: const Icon(Icons.login, size: 17),
              label: const Text('Sign in'),
            ),
        ],
      ),
      body: BotanicalBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= Responsive.tabletBreakpoint;
            final padH = isWide ? 32.0 : 18.0;
            final maxW = isWide ? 960.0 : double.infinity;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxW),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(padH, topInset, padH, 16),
                        children: [
                          // Viewfinder / captured image preview
                          Container(
                            height: isWide ? 420 : 360,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: AppTheme.emerald.withValues(alpha: 0.42),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.darkForestGreen.withValues(
                                    alpha: 0.14,
                                  ),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(26),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (state.previewBytes != null)
                                    Image.memory(
                                      state.previewBytes!,
                                      fit: BoxFit.cover,
                                    )
                                  else
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            AppTheme.glassSurface.withValues(
                                              alpha: 0.55,
                                            ),
                                            AppTheme.primarySurface.withValues(
                                              alpha: 0.85,
                                            ),
                                          ],
                                        ),
                                      ),
                                      child: Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 84,
                                              height: 84,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: AppTheme.emerald
                                                    .withValues(
                                                      alpha: 0.14,
                                                    ),
                                                border: Border.all(
                                                  color: AppTheme.mint
                                                      .withValues(
                                                        alpha: 0.35,
                                                      ),
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons
                                                    .filter_center_focus_rounded,
                                                size: 42,
                                                color: AppTheme.mint,
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              'Center one leaf in bright light',
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                    color: AppTheme.primaryText,
                                                  ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              'Avoid shadows • JPG, PNG, WebP • Max 5 MB',
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        AppTheme.secondaryText,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  // Viewfinder corner guides
                                  if (!state.isBusy)
                                    const IgnorePointer(
                                      child: CustomPaint(
                                        painter: _CornerFramePainter(),
                                      ),
                                    ),
                                  if (state.isBusy)
                                    Container(
                                      color: AppTheme.primarySurface.withValues(
                                        alpha: 0.72,
                                      ),
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const SizedBox(
                                            width: 44,
                                            height: 44,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 3,
                                              color: AppTheme.emerald,
                                            ),
                                          ),
                                          const SizedBox(height: 18),
                                          Text(
                                            state.stageLabel,
                                            textAlign: TextAlign.center,
                                            style: textTheme.titleSmall
                                                ?.copyWith(
                                                  color: AppTheme.primaryText,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          if (state.errorMessage != null) ...[
                            GlassCard(
                              opacity: 0.42,
                              tintColor: const Color(0xFFF6E1DD),
                              borderColor: AppTheme.error.withValues(
                                alpha: 0.55,
                              ),
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: AppTheme.error,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      state.errorMessage!,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppTheme.primaryText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Model scope card
                          GlassCard(
                            opacity: 0.36,
                            showShadow: false,
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      kIsWeb
                                          ? Icons.phone_android_outlined
                                          : Icons.memory_rounded,
                                      size: 18,
                                      color: AppTheme.mint,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        kIsWeb
                                            ? 'Web Preview • Android Required for ML'
                                            : 'Offline On-Device AI (38 classes)',
                                        style: textTheme.titleSmall?.copyWith(
                                          color: AppTheme.primaryText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  kIsWeb
                                      ? 'Native on-device MobileNetV3-Small inference and the offline disease knowledge base run on Android devices.'
                                      : 'Diagnoses 38 conditions across 14 crops fully offline using your custom MobileNetV3-Small model and bundled ICAR/KVK knowledge base — no internet required.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppTheme.secondaryText,
                                  ),
                                ),
                                if (!_isSignedIn) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    kIsWeb
                                        ? 'Install the Android APK for 100% offline camera, ML diagnosis, reports, and Plant Journal.'
                                        : '100% offline primary workflow: camera, gallery, disease report, and scan history work without signing in or internet.',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppTheme.mint,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Frosted bottom shutter control panel
                    SafeArea(
                      top: false,
                      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: GlassCard(
                        enableBlur: true,
                        blurSigma: 14,
                        opacity: 0.62,
                        borderRadius: 26,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        borderColor: AppTheme.mint.withValues(alpha: 0.24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _ControlIconButton(
                                  icon: Icons.photo_library_outlined,
                                  label: kIsWeb ? 'Upload' : 'Gallery',
                                  enabled: !state.isBusy,
                                  onTap: () => controller.scanFromGallery(),
                                ),
                                GestureDetector(
                                  onTap: state.isBusy
                                      ? null
                                      : () => controller.scanFromCamera(),
                                  child: Container(
                                    width: 72,
                                    height: 72,
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: state.isBusy
                                            ? AppTheme.secondaryText
                                            : AppTheme.mint,
                                        width: 2.5,
                                      ),
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: state.isBusy
                                            ? null
                                            : const LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  AppTheme.emerald,
                                                  AppTheme.emeraldDeep,
                                                ],
                                              ),
                                        color: state.isBusy
                                            ? AppTheme.glassSurface
                                            : null,
                                      ),
                                      child: const Icon(
                                        Icons.photo_camera_rounded,
                                        color: AppTheme.white,
                                        size: 30,
                                      ),
                                    ),
                                  ),
                                ),
                                _ControlIconButton(
                                  icon: Icons.analytics_outlined,
                                  label: 'Results',
                                  enabled:
                                      state.mlResult != null && !state.isBusy,
                                  onTap: _openResult,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ControlIconButton extends StatelessWidget {
  const _ControlIconButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = enabled
        ? AppTheme.primaryText
        : AppTheme.secondaryText.withValues(alpha: 0.45);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.glassSurface.withValues(
                  alpha: enabled ? 0.72 : 0.3,
                ),
                border: Border.all(
                  color: AppTheme.mint.withValues(alpha: enabled ? 0.25 : 0.1),
                ),
              ),
              child: Icon(icon, color: fg, size: 22),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CornerFramePainter extends CustomPainter {
  const _CornerFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.mint.withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const pad = 22.0;
    const len = 26.0;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, pad + len)
        ..lineTo(pad, pad)
        ..lineTo(pad + len, pad),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad - len, pad)
        ..lineTo(size.width - pad, pad)
        ..lineTo(size.width - pad, pad + len),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, size.height - pad - len)
        ..lineTo(pad, size.height - pad)
        ..lineTo(pad + len, size.height - pad),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad - len, size.height - pad)
        ..lineTo(size.width - pad, size.height - pad)
        ..lineTo(size.width - pad, size.height - pad - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
