import 'package:flutter/foundation.dart';

import '../entities/account_details.dart';
import '../entities/auth_user.dart';
import '../entities/workshop_registration.dart';
import '../../../../seller/registration/domain/seller_application.dart';

/// How login continues after the email: the account's password, or a code
/// that was just emailed (accounts without a password).
enum LoginMethod { password, code }

/// Why a 4-digit code is sent. The UI is shared; the server keeps the
/// challenges apart.
/// login: registered emails only. registration: new emails only (an
/// existing one fails with [AuthFailureReason.emailAlreadyUsed]).
/// checkout: either; a known email logs in, a new one registers.
enum EmailCodePurpose { login, registration, checkout }

/// The photos an account can have: the user's own, and a workshop's logo.
enum AccountImage { avatar, logo }

/// Sign-in with an email code, Google / Apple, or an optional password the
/// user creates in Manage profile.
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
  /// Returns false when a seller's change waits for an admin's approval:
  /// the name and phone stay as they were until then.
  Future<bool> updateProfile({required String fullName, String? phone});

  /// The seller has read the decision [id] on their name / phone change.
  Future<void> markDecisionSeen(String id);

  /// Uploads a new profile photo or workshop logo, replacing the old one.
  Future<void> uploadImage(
    AccountImage kind,
    Uint8List bytes, {
    required String filename,
  });

  Future<void> removeImage(AccountImage kind);

  /// Creates a personal (non-workshop) account and signs the user in.
  Future<void> registerPersonal({
    required String fullName,
    required String email,
    required String phone,
    required PostalAddress deliveryAddress,
    PostalAddress? billingAddress,
    required bool acceptedTerms,
    required String verificationToken,
  });

  /// A personal account's saved delivery and billing addresses.
  Future<void> updateAddresses({
    required PostalAddress deliveryAddress,
    required PostalAddress billingAddress,
  });

  /// Creates a seller account from the Business Details screen and signs
  /// the user in. The application starts as a draft.
  Future<void> registerSeller({
    required SellerBusinessDetails details,
    required String email,
    required String verificationToken,
  });

  /// Login "Continue": [LoginMethod.password] when the account has a
  /// password, else a login code is emailed and [LoginMethod.code] returned.
  /// An unknown email fails with [AuthFailureReason.accountNotFound].
  Future<LoginMethod> startLogin(String email);

  /// Opens a session. Wrong email or password:
  /// [AuthFailureReason.invalidCredentials].
  Future<void> loginWithPassword({
    required String email,
    required String password,
  });

  /// "Forgot password?": emails a 4-digit reset code.
  Future<void> requestPasswordReset(String email);

  /// Checks the emailed reset code. Returns a reset token for the
  /// new-password screen; the password doesn't change yet.
  Future<String> verifyResetCode({required String email, required String code});

  /// Sets the new password with the token from [verifyResetCode] and signs
  /// the user in. Other devices are logged out. A token works once and
  /// for 10 minutes ([AuthFailureReason.expiredCode] after).
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  });

  /// Signed in: creates the first password, or changes it. Changing needs
  /// [currentPassword] ([AuthFailureReason.wrongPassword] if wrong).
  Future<void> setPassword({
    required String newPassword,
    String? currentPassword,
  });

  /// Emails a 4-digit code (valid 5 minutes, max 5 attempts).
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

  /// Workshop registration, before the account exists: uploads the ID of
  /// the person authorized to buy (PDF, JPG or PNG under 10 MB) for the
  /// email [verificationToken] proves. [AuthFailureReason.invalidFile] for
  /// another file.
  Future<UploadedAuthorizedId> uploadRegistrationAuthorizedId({
    required String verificationToken,
    required Uint8List bytes,
    required String fileName,
  });

  /// Signed-in workshop: adds or replaces the authorized person's ID.
  Future<AuthorizedIdDocument> replaceAuthorizedId(
    Uint8List bytes, {
    required String fileName,
  });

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

  /// Seller verification: another seller already applied with this SIRET /
  /// registration number. Workshops are not counted.
  registrationNumberAlreadyUsed,

  /// Login: no Thriio account uses this (verified) email.
  accountNotFound,

  /// Password login: wrong email or password.
  invalidCredentials,

  /// Changing the password: the current one is wrong.
  wrongPassword,

  network,
  notAvailable,

  /// The file isn't a JPEG / PNG / WebP image, or is too large.
  invalidImage,

  /// A seller document that isn't a PDF / JPG / PNG under 10 MB.
  invalidFile,

  /// "Submit for Verification" before every document is uploaded.
  documentsMissing,

  /// A document the admin refused is still the old file: upload it again.
  documentsRejected,

  /// Workshop registration: the authorized person's ID is missing or its
  /// upload is too old; upload it again.
  authorizedIdRequired,

  /// The seller application is under review and can't change.
  applicationLocked,

  /// A part in the cart can no longer be bought.
  partUnavailable,

  /// The order has no delivery address.
  addressRequired,

  /// This account may not do that (e.g. a seller buying).
  notAllowed,

  /// The saved session is no longer valid: the user must log in again.
  sessionExpired,

  /// The user closed the Google / Apple sheet: show nothing.
  cancelled,
}

class AuthFailure implements Exception {
  const AuthFailure(this.reason, {this.code});

  final AuthFailureReason reason;

  /// The API's error code ("LISTING_INCOMPLETE"), when the API answered.
  final String? code;

  @override
  String toString() => 'AuthFailure($reason)';
}
