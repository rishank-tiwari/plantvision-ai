import 'package:flutter/foundation.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';

class SignInScreen extends StatefulWidget {
  final Widget child;
  const SignInScreen({super.key, required this.child});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    client.auth.authInfoListenable.addListener(_updateSignedInState);
    _isSignedIn = client.auth.isAuthenticated;
  }

  @override
  void dispose() {
    client.auth.authInfoListenable.removeListener(_updateSignedInState);
    super.dispose();
  }

  void _updateSignedInState() {
    setState(() {
      _isSignedIn = client.auth.isAuthenticated;
    });
  }

  String _formatSanitizedError(Object error) {
    if (error is UserFacingException) {
      final cause = error.originalException;
      if (kDebugMode && cause != null) {
        if (cause is ServerpodClientHttpException) {
          debugPrint(
            'Auth error: HTTP ${cause.statusCode} (${cause.runtimeType})',
          );
        } else {
          debugPrint('Auth error: ${cause.runtimeType}');
        }
      }
      if (cause is ServerpodClientNetworkException) {
        return kDebugMode
            ? 'Authentication failed: ${error.message} '
                  '(Verify local server port 8080 and USB adb reverse tcp:8080 tcp:8080.)'
            : 'Authentication failed: ${error.message} '
                  '(Please check your internet connection and try again.)';
      }
      return 'Authentication failed: ${error.message}';
    }
    if (kDebugMode) {
      debugPrint('Auth error: ${error.runtimeType}');
    }
    return 'Authentication failed: $error';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return _isSignedIn
        ? widget.child
        : Center(
            child: SignInWidget(
              client: client,
              onAuthenticated: () {
                context.showSnackBar(
                  message: 'User authenticated.',
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                );
              },
              onError: (error) {
                context.showSnackBar(
                  message: _formatSanitizedError(error),
                  backgroundColor: colors.errorContainer,
                  foregroundColor: colors.onErrorContainer,
                );
              },
            ),
          );
  }
}

extension on BuildContext {
  void showSnackBar({
    required String message,
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: foregroundColor)),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 6),
      ),
    );
  }
}
