import 'package:google_sign_in/google_sign_in.dart';

import '../../../../../core/config/app_config.dart';
import '../../domain/repositories/auth_repository.dart';

/// What the Google account sheet returns.
class GoogleAccountResult {
  const GoogleAccountResult({
    required this.idToken,
    required this.email,
    required this.fullName,
  });

  /// Sent to the API, which checks it with Google.
  final String idToken;
  final String email;
  final String fullName;
}

/// Opens the native Google account picker.
///
/// Android: Credential Manager bottom sheet. iOS: Google sign-in page.
/// Needs the Google OAuth client IDs (see `AppConfig`).
class GoogleAuthService {
  GoogleAuthService({GoogleSignIn? googleSignIn})
    : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final GoogleSignIn _googleSignIn;
  Future<void>? _initialization;

  /// Throws [AuthFailureReason.cancelled] when the user closes the sheet.
  Future<GoogleAccountResult> pickAccount() async {
    if (!AppConfig.hasGoogle) {
      throw const AuthFailure(AuthFailureReason.notAvailable);
    }

    await (_initialization ??= _googleSignIn.initialize(
      clientId: AppConfig.googleIosClientId.isEmpty
          ? null
          : AppConfig.googleIosClientId,
      serverClientId: AppConfig.googleServerClientId,
    ));

    if (!_googleSignIn.supportsAuthenticate()) {
      throw const AuthFailure(AuthFailureReason.notAvailable);
    }

    try {
      // Sign out first so the picker always shows, letting users switch
      // accounts. Thriio keeps its own session, not Google's.
      await _googleSignIn.signOut();

      final account = await _googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );

      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthFailure(AuthFailureReason.network);
      }

      return GoogleAccountResult(
        idToken: idToken,
        email: account.email,
        fullName: account.displayName ?? '',
      );
    } on GoogleSignInException catch (error) {
      throw AuthFailure(
        error.code == GoogleSignInExceptionCode.canceled
            ? AuthFailureReason.cancelled
            : AuthFailureReason.network,
      );
    }
  }
}
