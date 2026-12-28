import 'package:flutter/foundation.dart';

import '../../domain/entities/account_details.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/workshop_registration.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../seller/registration/domain/seller_application.dart';

/// What the fake keeps from a seller registration.
class FakeRegisteredSeller {
  const FakeRegisteredSeller(this.email, this.details);

  final String email;
  final SellerBusinessDetails details;
}

/// A personal account the fake remembers across log out / log in.
class FakePersonalAccount {
  FakePersonalAccount({
    required this.fullName,
    required this.deliveryAddress,
    required this.billingAddress,
    this.phone,
  });

  String fullName;
  String? phone;
  AddressDetails deliveryAddress;
  AddressDetails billingAddress;
}

/// Stand-in until the NestJS auth API exists. Development and tests only:
/// the fixed [testCode] must never exist in production.
///
/// Endpoints planned: `POST /auth/otp/request`, `POST /auth/otp/verify`,
/// `POST /auth/register/otp/verify`, `POST /auth/google`, `POST /auth/apple`,
/// `POST /auth/register/workshop`.
///
/// The fake accepts [testCode] for any email, treats [takenEmail] as already
/// registered, and reports Google / Apple as [AuthFailureReason.notAvailable].
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(milliseconds: 600)});

  static const String testCode = '1234';
  static const String takenEmail = 'taken@example.com';

  final Duration delay;

  final ValueNotifier<AuthUser?> _user = ValueNotifier(null);

  @override
  ValueListenable<AuthUser?> get currentUser => _user;

  @override
  Future<void> restoreSession() async {}

  @override
  Future<void> logout() async => _user.value = null;

  String? _phone;
  WorkshopDetails? _workshop;

  /// Personal accounts created at checkout, by lower-case email.
  final Map<String, FakePersonalAccount> personalAccounts = {};

  FakePersonalAccount? _personal(String email) =>
      personalAccounts[email.trim().toLowerCase()];

  /// Signs in [email], as the personal account it belongs to if any.
  void _signIn(String email) {
    final account = _personal(email);
    if (account == null) {
      _user.value = AuthUser(email: email.trim());
      return;
    }
    _workshop = null;
    _phone = account.phone;
    _user.value = AuthUser(
      email: email.trim().toLowerCase(),
      fullName: account.fullName,
      role: 'CUSTOMER',
    );
  }

  @override
  Future<AccountDetails> fetchAccount() async {
    final user = currentUser.value;
    if (user == null) throw const AuthFailure(AuthFailureReason.sessionExpired);

    final personal = _workshop == null ? _personal(user.email) : null;
    return AccountDetails(
      email: user.email,
      fullName: user.fullName,
      phone: _phone,
      workshop: _workshop,
      savedDeliveryAddress: personal?.deliveryAddress,
      savedBillingAddress: personal?.billingAddress,
      hasPassword: passwords.containsKey(_key(user.email)),
    );
  }

  @override
  Future<void> updateAddresses({
    required PostalAddress deliveryAddress,
    required PostalAddress billingAddress,
  }) async {
    await Future<void>.delayed(delay);
    final user = currentUser.value;
    final account = user == null ? null : _personal(user.email);
    if (account == null) {
      throw const AuthFailure(AuthFailureReason.sessionExpired);
    }
    account
      ..deliveryAddress = AddressDetails.fromPostal(deliveryAddress)
      ..billingAddress = AddressDetails.fromPostal(billingAddress);
  }

  @override
  Future<void> updateWorkshop(WorkshopUpdate update) async {
    final current = _workshop;
    if (current == null) throw const AuthFailure(AuthFailureReason.network);

    _workshop = WorkshopDetails(
      name: update.name ?? current.name,
      companyNumber: current.companyNumber,
      vatNumber: current.vatNumber,
      logoUrl: current.logoUrl,
      authorizedId: current.authorizedId,
      country: current.country,
      billingAddress: update.billingAddress ?? current.billingAddress,
      deliveryAddress: update.deliveryAddress ?? current.deliveryAddress,
    );
  }

  @override
  Future<bool> updateProfile({required String fullName, String? phone}) async {
    final user = currentUser.value;
    if (user == null) throw const AuthFailure(AuthFailureReason.sessionExpired);

    _phone = phone;
    _user.value = AuthUser(
      email: user.email,
      fullName: fullName,
      role: user.role,
    );
    return true;
  }

  /// Changes need no approval here, so there are no decisions.
  @override
  Future<void> markDecisionSeen(String id) async {}

  /// Photos need the real API.
  @override
  Future<void> uploadImage(
    AccountImage kind,
    Uint8List bytes, {
    required String filename,
  }) async => throw const AuthFailure(AuthFailureReason.notAvailable);

  @override
  Future<void> removeImage(AccountImage kind) async =>
      throw const AuthFailure(AuthFailureReason.notAvailable);

  @override
  Future<void> registerPersonal({
    required String fullName,
    required String email,
    required String phone,
    required PostalAddress deliveryAddress,
    PostalAddress? billingAddress,
    required bool acceptedTerms,
    required String verificationToken,
  }) async {
    await Future<void>.delayed(delay);

    if (_isTaken(email)) {
      throw const AuthFailure(AuthFailureReason.emailAlreadyUsed);
    }

    final delivery = AddressDetails.fromPostal(deliveryAddress);
    personalAccounts[email.trim().toLowerCase()] = FakePersonalAccount(
      fullName: fullName,
      phone: phone,
      deliveryAddress: delivery,
      billingAddress: billingAddress == null
          ? delivery
          : AddressDetails.fromPostal(billingAddress),
    );
    _signIn(email);
  }

  /// The last seller registered, read by the fake seller repository.
  FakeRegisteredSeller? registeredSeller;

  @override
  Future<void> registerSeller({
    required SellerBusinessDetails details,
    required String email,
    required String verificationToken,
  }) async {
    await Future<void>.delayed(delay);

    if (_isTaken(email)) {
      throw const AuthFailure(AuthFailureReason.emailAlreadyUsed);
    }

    _phone = details.phone;
    _workshop = null;
    registeredSeller = FakeRegisteredSeller(email, details);
    _user.value = AuthUser(
      email: email,
      fullName: details.contactName,
      role: 'SELLER',
    );
  }

  Future<void> _checkCode(String code) async {
    await Future<void>.delayed(delay);

    if (code != testCode) {
      throw const AuthFailure(AuthFailureReason.invalidCode);
    }
  }

  /// Passwords created in the fake, by lower-case email.
  final Map<String, String> passwords = {};

  String _key(String email) => email.trim().toLowerCase();

  @override
  Future<LoginMethod> startLogin(String email) async {
    await Future<void>.delayed(delay);
    return passwords.containsKey(_key(email))
        ? LoginMethod.password
        : LoginMethod.code;
  }

  @override
  Future<void> loginWithPassword({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (passwords[_key(email)] != password) {
      throw const AuthFailure(AuthFailureReason.invalidCredentials);
    }
    _signIn(email);
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    await Future<void>.delayed(delay);
  }

  /// Reset tokens handed out by [verifyResetCode], to their email.
  final Map<String, String> _resetTokens = {};

  @override
  Future<String> verifyResetCode({
    required String email,
    required String code,
  }) async {
    await _checkCode(code);
    final token = 'reset-${_resetTokens.length + 1}';
    _resetTokens[token] = email;
    return token;
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    await Future<void>.delayed(delay);
    // Single use, like the API.
    final email = _resetTokens.remove(resetToken);
    if (email == null) throw const AuthFailure(AuthFailureReason.expiredCode);
    passwords[_key(email)] = newPassword;
    _signIn(email);
  }

  @override
  Future<void> setPassword({
    required String newPassword,
    String? currentPassword,
  }) async {
    await Future<void>.delayed(delay);
    final user = currentUser.value;
    if (user == null) throw const AuthFailure(AuthFailureReason.sessionExpired);
    final current = passwords[_key(user.email)];
    if (current != null && current != currentPassword) {
      throw const AuthFailure(AuthFailureReason.wrongPassword);
    }
    passwords[_key(user.email)] = newPassword;
  }

  bool _isTaken(String email) =>
      email.trim().toLowerCase() == takenEmail || _personal(email) != null;

  @override
  Future<void> requestEmailCode(
    String email, {
    EmailCodePurpose purpose = EmailCodePurpose.login,
  }) async {
    await Future<void>.delayed(delay);
    if (purpose == EmailCodePurpose.registration && _isTaken(email)) {
      throw const AuthFailure(AuthFailureReason.emailAlreadyUsed);
    }
  }

  @override
  Future<void> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    await _checkCode(code);
    _signIn(email);
  }

  @override
  Future<RegistrationEmailCheck> verifyRegistrationCode({
    required String email,
    required String code,
  }) async {
    await _checkCode(code);

    if (_isTaken(email)) {
      _signIn(email);
      return const RegistrationEmailCheck(
        status: RegistrationEmailStatus.accountExists,
      );
    }

    return const RegistrationEmailCheck(
      status: RegistrationEmailStatus.available,
      onboardingToken: 'fake-onboarding-token',
    );
  }

  @override
  Future<void> signInWithGoogle() async {
    throw const AuthFailure(AuthFailureReason.notAvailable);
  }

  @override
  Future<void> signInWithApple() async {
    throw const AuthFailure(AuthFailureReason.notAvailable);
  }

  @override
  Future<SocialProfile> fetchGoogleProfile() async {
    throw const AuthFailure(AuthFailureReason.notAvailable);
  }

  @override
  Future<SocialProfile> fetchAppleProfile() async {
    throw const AuthFailure(AuthFailureReason.notAvailable);
  }

  /// IDs uploaded during a registration, by their token.
  final Map<String, AuthorizedIdDocument> uploadedAuthorizedIds = {};

  @override
  Future<UploadedAuthorizedId> uploadRegistrationAuthorizedId({
    required String verificationToken,
    required Uint8List bytes,
    required String fileName,
  }) async {
    await Future<void>.delayed(delay);
    final document = _fakeDocument(bytes, fileName);
    final token = 'authorized-id-${uploadedAuthorizedIds.length + 1}';
    uploadedAuthorizedIds[token] = document;
    return UploadedAuthorizedId(token: token, document: document);
  }

  @override
  Future<AuthorizedIdDocument> replaceAuthorizedId(
    Uint8List bytes, {
    required String fileName,
  }) async {
    await Future<void>.delayed(delay);
    final current = _workshop;
    if (current == null) throw const AuthFailure(AuthFailureReason.network);

    final document = _fakeDocument(bytes, fileName);
    _workshop = WorkshopDetails(
      name: current.name,
      companyNumber: current.companyNumber,
      vatNumber: current.vatNumber,
      logoUrl: current.logoUrl,
      country: current.country,
      billingAddress: current.billingAddress,
      deliveryAddress: current.deliveryAddress,
      authorizedId: document,
    );
    return document;
  }

  /// PDF, JPG or PNG by name, like the API's content check.
  static AuthorizedIdDocument _fakeDocument(Uint8List bytes, String name) {
    final lower = name.toLowerCase();
    final contentType = lower.endsWith('.pdf')
        ? 'application/pdf'
        : lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.jpg') || lower.endsWith('.jpeg')
        ? 'image/jpeg'
        : null;
    if (contentType == null || bytes.isEmpty) {
      throw const AuthFailure(AuthFailureReason.invalidFile);
    }
    return AuthorizedIdDocument(
      fileName: name,
      contentType: contentType,
      size: bytes.length,
    );
  }

  @override
  Future<void> registerWorkshop(WorkshopRegistration data) async {
    await Future<void>.delayed(delay);

    // Reached with a taken email only via Google / Apple (no code step).
    if (_isTaken(data.email)) {
      throw const AuthFailure(AuthFailureReason.emailAlreadyUsed);
    }
    final authorizedId = uploadedAuthorizedIds[data.authorizedIdToken];
    if (authorizedId == null) {
      throw const AuthFailure(AuthFailureReason.authorizedIdRequired);
    }

    AddressDetails address(PostalAddress a) => AddressDetails.fromPostal(a);

    _phone = data.phone;
    _workshop = WorkshopDetails(
      name: data.workshopName,
      companyNumber: data.companyNumber,
      vatNumber: data.vatNumber,
      country: data.billingAddress.country.isoCode,
      billingAddress: address(data.billingAddress),
      deliveryAddress: address(data.deliveryAddress),
      authorizedId: authorizedId,
    );
    _user.value = AuthUser(email: data.email, fullName: data.fullName);
  }
}
