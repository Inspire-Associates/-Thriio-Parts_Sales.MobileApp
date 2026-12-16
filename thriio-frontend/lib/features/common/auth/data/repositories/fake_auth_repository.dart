import 'package:flutter/foundation.dart';

import '../../domain/entities/account_details.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/workshop_registration.dart';
import '../../domain/repositories/auth_repository.dart';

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

  static const String testCode = '123456';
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

  @override
  Future<AccountDetails> fetchAccount() async {
    final user = currentUser.value;
    if (user == null) throw const AuthFailure(AuthFailureReason.sessionExpired);

    return AccountDetails(
      email: user.email,
      fullName: user.fullName,
      phone: _phone,
      workshop: _workshop,
    );
  }

  @override
  Future<void> updateWorkshop(WorkshopUpdate update) async {
    final current = _workshop;
    if (current == null) throw const AuthFailure(AuthFailureReason.network);

    final vat = update.vatNumber;
    _workshop = WorkshopDetails(
      name: update.name ?? current.name,
      companyNumber: update.companyNumber ?? current.companyNumber,
      vatNumber: vat == null ? current.vatNumber : (vat.isEmpty ? null : vat),
      country: current.country,
      billingAddress: update.billingAddress ?? current.billingAddress,
      deliveryAddress: update.deliveryAddress ?? current.deliveryAddress,
    );
  }

  @override
  Future<void> updateProfile({required String fullName, String? phone}) async {
    final user = currentUser.value;
    if (user == null) throw const AuthFailure(AuthFailureReason.sessionExpired);

    _phone = phone;
    _user.value = AuthUser(email: user.email, fullName: fullName);
  }

  Future<void> _checkCode(String code) async {
    await Future<void>.delayed(delay);

    if (code != testCode) {
      throw const AuthFailure(AuthFailureReason.invalidCode);
    }
  }

  bool _isTaken(String email) => email.trim().toLowerCase() == takenEmail;

  @override
  Future<void> requestEmailCode(
    String email, {
    EmailCodePurpose purpose = EmailCodePurpose.login,
  }) => Future<void>.delayed(delay);

  @override
  Future<void> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    await _checkCode(code);
    _user.value = AuthUser(email: email.trim());
  }

  @override
  Future<RegistrationEmailCheck> verifyRegistrationCode({
    required String email,
    required String code,
  }) async {
    await _checkCode(code);

    if (_isTaken(email)) {
      _user.value = AuthUser(email: email.trim());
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

  @override
  Future<void> registerWorkshop(WorkshopRegistration data) async {
    await Future<void>.delayed(delay);

    // Reached with a taken email only via Google / Apple (no code step).
    if (_isTaken(data.email)) {
      throw const AuthFailure(AuthFailureReason.emailAlreadyUsed);
    }

    AddressDetails address(PostalAddress a) => AddressDetails(
      line1: a.line1,
      line2: a.line2,
      postalCode: a.postalCode,
      city: a.city,
      country: a.country.isoCode,
    );

    _phone = data.phone;
    _workshop = WorkshopDetails(
      name: data.workshopName,
      companyNumber: data.companyNumber,
      vatNumber: data.vatNumber,
      country: data.billingAddress.country.isoCode,
      billingAddress: address(data.billingAddress),
      deliveryAddress: address(data.deliveryAddress),
    );
    _user.value = AuthUser(email: data.email, fullName: data.fullName);
  }
}
