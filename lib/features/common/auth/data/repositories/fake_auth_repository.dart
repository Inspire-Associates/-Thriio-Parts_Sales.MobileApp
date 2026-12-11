import '../../domain/repositories/auth_repository.dart';

/// Stand-in until the NestJS auth API exists.
///
/// Endpoints planned: `POST /auth/otp/request`, `POST /auth/otp/verify`,
/// `POST /auth/google`, `POST /auth/apple`.
///
/// The fake accepts [testCode] for any email. Google and Apple report
/// [AuthFailureReason.notAvailable].
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(milliseconds: 600)});

  static const String testCode = '123456';

  final Duration delay;

  @override
  Future<void> requestEmailCode(String email) => Future<void>.delayed(delay);

  @override
  Future<void> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    await Future<void>.delayed(delay);

    if (code != testCode) {
      throw const AuthFailure(AuthFailureReason.invalidCode);
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    throw const AuthFailure(AuthFailureReason.notAvailable);
  }

  @override
  Future<void> signInWithApple() async {
    throw const AuthFailure(AuthFailureReason.notAvailable);
  }
}
