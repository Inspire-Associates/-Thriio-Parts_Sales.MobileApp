/// Passwordless sign-in.
///
/// Every account is identified by a verified email.
/// The server determines the account type.
abstract interface class AuthRepository {
  Future<void> requestEmailCode(String email);

  Future<void> verifyEmailCode({required String email, required String code});

  Future<void> signInWithGoogle();

  Future<void> signInWithApple();
}

enum AuthFailureReason {
  invalidCode,
  expiredCode,
  tooManyAttempts,
  network,
  notAvailable,
}

class AuthFailure implements Exception {
  const AuthFailure(this.reason);

  final AuthFailureReason reason;

  @override
  String toString() => 'AuthFailure($reason)';
}
