import 'package:flutter/foundation.dart';

import '../entities/account_details.dart';
import '../entities/auth_user.dart';
import '../entities/workshop_registration.dart';

/// Why a 6-digit code is sent. The UI is shared; the server keeps the
/// challenges apart.
enum EmailCodePurpose { login, registration }

/// Passwordless sign-in.
///
/// Every account is identified by a verified email.
/// The server determines the account type.
abstract interface class AuthRepository {
  /// The signed-in user, or null. Changes on login, registration and logout.
  ValueListenable<AuthUser?> get currentUser;

  /// Restores the session saved on the phone, if the server still accepts it.
  Future<void> restoreSession();

  /// Ends the session, on the phone and on the server.
  Future<void> logout();

  /// The signed-in user's details, including the workshop's.
  Future<AccountDetails> fetchAccount();

  /// Saves changes to the signed-in user's workshop.
  Future<void> updateWorkshop(WorkshopUpdate update);

  /// Saves the user's name and phone number. A null [phone] clears it.
  Future<void> updateProfile({required String fullName, String? phone});

  /// Emails a 6-digit code (valid 5 minutes, max 5 attempts).
  Future<void> requestEmailCode(
    String email, {
    EmailCodePurpose purpose = EmailCodePurpose.login,
  });

  /// Login: verifies the code and opens a session.
  Future<void> verifyEmailCode({required String email, required String code});

  /// Registration: verifies the code sent with [EmailCodePurpose.registration]
  /// right after step 1, and says whether the email is free.
  Future<RegistrationEmailCheck> verifyRegistrationCode({
    required String email,
    required String code,
  });

  Future<void> signInWithGoogle();

  Future<void> signInWithApple();

  /// Name + verified email from Google / Apple, used to pre-fill sign-up.
  Future<SocialProfile> fetchGoogleProfile();

  Future<SocialProfile> fetchAppleProfile();

  /// Creates the workshop account and signs the user in.
  ///
  /// Throws [AuthFailureReason.emailAlreadyUsed] if the email already
  /// belongs to any Thriio account.
  Future<void> registerWorkshop(WorkshopRegistration data);
}

enum AuthFailureReason {
  invalidCode,
  expiredCode,
  tooManyAttempts,
  emailAlreadyUsed,

  /// Registration: another workshop already uses this SIRET / company number.
  companyNumberAlreadyUsed,

  /// Login: no Thriio account uses this (verified) email.
  accountNotFound,

  network,
  notAvailable,

  /// The saved session is no longer valid: the user must log in again.
  sessionExpired,

  /// The user closed the Google / Apple sheet: show nothing.
  cancelled,
}

class AuthFailure implements Exception {
  const AuthFailure(this.reason);

  final AuthFailureReason reason;

  @override
  String toString() => 'AuthFailure($reason)';
}
