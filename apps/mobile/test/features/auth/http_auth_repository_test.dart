import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thriio/core/security/secure_token_storage.dart';
import 'package:thriio/features/common/auth/data/repositories/http_auth_repository.dart';
import 'package:thriio/features/common/auth/data/services/google_auth_service.dart';
import 'package:thriio/features/common/auth/domain/entities/workshop_registration.dart';
import 'package:thriio/features/common/auth/domain/repositories/auth_repository.dart';

/// Answers requests from a table and records what was sent.
class _FakeApi implements HttpClientAdapter {
  final Map<String, (int, Object?)> routes = {};

  /// Answers used once, in order, before [routes].
  final Map<String, List<(int, Object?)>> once = {};
  final List<(String, Map<String, dynamic>)> sent = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = options.data is Map<String, Object?>
        ? Map<String, dynamic>.from(options.data as Map)
        : <String, dynamic>{};
    sent.add((options.path, body));

    final queued = once[options.path];
    final (status, data) = (queued != null && queued.isNotEmpty)
        ? queued.removeAt(0)
        : routes[options.path] ?? (404, {'code': 'NOT_FOUND'});
    return ResponseBody.fromString(
      data == null ? '' : jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeTokens implements SecureTokenStorage {
  String? access;
  String? refresh;
  String? user;

  @override
  Future<void> saveUser(String json) async => user = json;

  @override
  Future<String?> readUser() async => user;

  @override
  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
  }) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<void> clear() async => access = refresh = user = null;
}

class _FakeGoogle implements GoogleAuthService {
  AuthFailure? failure;

  @override
  Future<GoogleAccountResult> pickAccount() async {
    if (failure != null) throw failure!;
    return const GoogleAccountResult(
      idToken: 'google-id-token',
      email: 'marie@gmail.com',
      fullName: 'Marie Dupont',
    );
  }
}

const _session = {
  'accessToken': 'access-1',
  'refreshToken': 'refresh-1',
  'expiresIn': 900,
  'user': {'id': 'u1', 'email': 'a@b.fr', 'fullName': 'A', 'role': 'WORKSHOP'},
};

void main() {
  late _FakeApi api;
  late _FakeTokens tokens;
  late _FakeGoogle google;
  late HttpAuthRepository repository;
  var language = 'fr';

  setUp(() {
    api = _FakeApi();
    tokens = _FakeTokens();
    google = _FakeGoogle();
    language = 'fr';
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = api;
    repository = HttpAuthRepository(
      dio: dio,
      tokens: tokens,
      google: google,
      languageCode: () => language,
    );
  });

  Future<AuthFailureReason?> reasonOf(Future<void> call) async {
    try {
      await call;
      return null;
    } on AuthFailure catch (failure) {
      return failure.reason;
    }
  }

  test('asks for a code with purpose and app language', () async {
    api.routes['/auth/otp/request'] = (204, null);

    await repository.requestEmailCode(
      ' garage@example.fr ',
      purpose: EmailCodePurpose.registration,
    );
    language = 'en';
    await repository.requestEmailCode('garage@example.fr');

    expect(api.sent[0].$2, {
      'email': 'garage@example.fr',
      'purpose': 'registration',
      'locale': 'fr',
    });
    expect(api.sent[1].$2['purpose'], 'login');
    expect(api.sent[1].$2['locale'], 'en');
  });

  test('login code saves the session', () async {
    api.routes['/auth/otp/verify'] = (200, _session);

    await repository.verifyEmailCode(email: 'a@b.fr', code: '1234');

    expect(tokens.access, 'access-1');
    expect(tokens.refresh, 'refresh-1');
  });

  test('API error codes become the reasons the screens show', () async {
    final cases = {
      'INVALID_CODE': AuthFailureReason.invalidCode,
      'EXPIRED_CODE': AuthFailureReason.expiredCode,
      'TOO_MANY_ATTEMPTS': AuthFailureReason.tooManyAttempts,
      'TOO_MANY_REQUESTS': AuthFailureReason.tooManyAttempts,
      'ACCOUNT_NOT_FOUND': AuthFailureReason.accountNotFound,
      'SOMETHING_ELSE': AuthFailureReason.network,
    };

    for (final MapEntry(key: code, value: reason) in cases.entries) {
      api.routes['/auth/otp/verify'] = (400, {'code': code});
      expect(
        await reasonOf(
          repository.verifyEmailCode(email: 'a@b.fr', code: '000000'),
        ),
        reason,
        reason: code,
      );
    }
    expect(tokens.access, isNull);
  });

  test('registration code: free email or existing account', () async {
    api.routes['/auth/register/otp/verify'] = (
      200,
      {'status': 'available', 'onboardingToken': 'onb-1'},
    );
    final free = await repository.verifyRegistrationCode(
      email: 'new@b.fr',
      code: '1234',
    );
    expect(free.status, RegistrationEmailStatus.available);
    expect(free.onboardingToken, 'onb-1');
    expect(tokens.access, isNull);

    api.routes['/auth/register/otp/verify'] = (
      200,
      {'status': 'accountExists', ..._session},
    );
    final existing = await repository.verifyRegistrationCode(
      email: 'old@b.fr',
      code: '1234',
    );
    expect(existing.status, RegistrationEmailStatus.accountExists);
    expect(tokens.access, 'access-1'); // "Log In" needs no second code
  });

  test('Continue with Google sends the Google ID token', () async {
    api.routes['/auth/google'] = (200, _session);

    await repository.signInWithGoogle();

    expect(api.sent.single.$1, '/auth/google');
    expect(api.sent.single.$2, {'idToken': 'google-id-token'});
    expect(tokens.access, 'access-1');
  });

  test('closing the Google sheet calls no API', () async {
    google.failure = const AuthFailure(AuthFailureReason.cancelled);

    expect(
      await reasonOf(repository.signInWithGoogle()),
      AuthFailureReason.cancelled,
    );
    expect(api.sent, isEmpty);
  });

  test('Google on registration returns an onboarding token', () async {
    api.routes['/auth/register/social'] = (
      200,
      {
        'status': 'available',
        'email': 'marie@gmail.com',
        'fullName': 'Marie Dupont',
        'onboardingToken': 'onb-google',
      },
    );

    final profile = await repository.fetchGoogleProfile();

    expect(api.sent.single.$2, {
      'provider': 'google',
      'idToken': 'google-id-token',
    });
    expect(profile.email, 'marie@gmail.com');
    expect(profile.fullName, 'Marie Dupont');
    expect(profile.idToken, 'onb-google');

    api.routes['/auth/register/social'] = (409, {'code': 'EMAIL_ALREADY_USED'});
    expect(
      await reasonOf(repository.fetchGoogleProfile()),
      AuthFailureReason.emailAlreadyUsed,
    );
  });

  test('workshop registration sends the form and saves the session', () async {
    api.routes['/auth/register/workshop'] = (201, _session);

    const address = PostalAddress(
      streetNumber: '12',
      line1: 'Rue de la Paix',
      postalCode: '75002',
      city: 'Paris',
      country: SupportedCountry.fr,
    );

    await repository.registerWorkshop(
      const WorkshopRegistration(
        workshopName: 'Garage Dupont',
        companyNumber: '73282932000074',
        vatNumber: 'FR44732829320',
        fullName: 'Marie Dupont',
        email: 'garage@example.fr',
        phone: '+33 6 12 34 56 78',
        billingAddress: address,
        deliveryAddress: address,
        acceptedTerms: true,
        verificationToken: 'onb-1',
        authorizedIdToken: 'aid-1',
      ),
    );

    final body = api.sent.single.$2;
    expect(body['verificationToken'], 'onb-1');
    expect(body['authorizedIdToken'], 'aid-1');
    expect(body['vatNumber'], 'FR44732829320');
    expect(body['phone'], '+33 6 12 34 56 78');
    expect(body['billingAddress'], {
      'streetNumber': '12',
      'line1': 'Rue de la Paix',
      'line2': null,
      'postalCode': '75002',
      'city': 'Paris',
      'country': 'FR',
    });
    expect(tokens.access, 'access-1');
  });

  test(
    'Continue says password or code; password login saves the session',
    () async {
      api.routes['/auth/login/start'] = (200, {'method': 'password'});
      expect(await repository.startLogin('a@b.fr'), LoginMethod.password);

      api.routes['/auth/login/start'] = (200, {'method': 'code'});
      expect(await repository.startLogin('a@b.fr'), LoginMethod.code);

      api.routes['/auth/password/login'] = (
        401,
        {'code': 'INVALID_CREDENTIALS'},
      );
      expect(
        await reasonOf(
          repository.loginWithPassword(email: 'a@b.fr', password: 'x'),
        ),
        AuthFailureReason.invalidCredentials,
      );

      api.routes['/auth/password/login'] = (200, _session);
      await repository.loginWithPassword(
        email: 'a@b.fr',
        password: 'Pass#2026',
      );
      expect(api.sent.last.$2, {'email': 'a@b.fr', 'password': 'Pass#2026'});
      expect(tokens.access, 'access-1');
    },
  );

  test('password reset: code -> token, then token + new password', () async {
    api.routes['/auth/password/forgot'] = (204, null);
    api.routes['/auth/password/reset/verify'] = (200, {'resetToken': 'rt-1'});
    api.routes['/auth/password/reset'] = (200, _session);

    await repository.requestPasswordReset(' a@b.fr ');
    expect(api.sent.last.$2['email'], 'a@b.fr');

    final token = await repository.verifyResetCode(
      email: 'a@b.fr',
      code: '4821',
    );
    expect(token, 'rt-1');
    expect(api.sent.last.$2, {'email': 'a@b.fr', 'code': '4821'});
    // Checking the code alone doesn't sign in.
    expect(tokens.access, isNull);

    await repository.resetPassword(
      resetToken: token,
      newPassword: 'Reset#2026',
    );
    expect(api.sent.last.$2, {
      'resetToken': 'rt-1',
      'newPassword': 'Reset#2026',
    });
    expect(tokens.access, 'access-1');
  });

  test('login sets the user; logout clears it and tells the API', () async {
    api.routes['/auth/otp/verify'] = (200, _session);
    api.routes['/auth/logout'] = (204, null);

    await repository.verifyEmailCode(email: 'a@b.fr', code: '1234');
    expect(repository.currentUser.value?.email, 'a@b.fr');

    await repository.logout();
    expect(repository.currentUser.value, isNull);
    expect(tokens.refresh, isNull);
    expect(tokens.user, isNull);
    expect(api.sent.last.$1, '/auth/logout');
    expect(api.sent.last.$2, {'refreshToken': 'refresh-1'});
  });

  test('a saved session is restored on the next app start', () async {
    tokens.refresh = 'refresh-0';
    api.routes['/auth/refresh'] = (200, _session);

    await repository.restoreSession();

    expect(repository.currentUser.value?.fullName, 'A');
    expect(tokens.refresh, 'refresh-1');
  });

  test('a session the server rejects is cleared', () async {
    tokens
      ..refresh = 'refresh-0'
      ..user = '{"email":"a@b.fr"}';
    api.routes['/auth/refresh'] = (401, {'code': 'INVALID_TOKEN'});

    await repository.restoreSession();

    expect(repository.currentUser.value, isNull);
    expect(tokens.refresh, isNull);
  });

  test('a server error keeps the saved session', () async {
    tokens
      ..refresh = 'refresh-0'
      ..user = '{"email":"a@b.fr"}';
    api.routes['/auth/refresh'] = (503, null);

    await repository.restoreSession();

    expect(repository.currentUser.value?.email, 'a@b.fr');
    expect(tokens.refresh, 'refresh-0');
  });

  test('a taken SIRET becomes companyNumberAlreadyUsed', () async {
    api.routes['/auth/otp/verify'] = (
      409,
      {'code': 'COMPANY_NUMBER_ALREADY_USED'},
    );

    expect(
      await reasonOf(repository.verifyEmailCode(email: 'a@b.fr', code: '1234')),
      AuthFailureReason.companyNumberAlreadyUsed,
    );
  });

  test(
    "a seller's taken registration number becomes "
    'registrationNumberAlreadyUsed',
    () async {
      api.routes['/auth/otp/verify'] = (
        409,
        {'code': 'REGISTRATION_NUMBER_ALREADY_USED'},
      );

      expect(
        await reasonOf(
          repository.verifyEmailCode(email: 'a@b.fr', code: '1234'),
        ),
        AuthFailureReason.registrationNumberAlreadyUsed,
      );
    },
  );

  test('an expired access token is renewed and the request repeated', () async {
    tokens
      ..access = 'old'
      ..refresh = 'refresh-0';
    api.once['/users/me/account'] = [
      (401, {'code': 'INVALID_TOKEN'}),
    ];
    api.routes['/auth/refresh'] = (200, _session);
    api.routes['/users/me/account'] = (
      200,
      {'email': 'a@b.fr', 'fullName': 'A', 'phone': null, 'workshop': null},
    );

    final account = await repository.fetchAccount();

    expect(account.email, 'a@b.fr');
    expect(api.sent.map((request) => request.$1), [
      '/users/me/account',
      '/auth/refresh',
      '/users/me/account',
    ]);
  });

  test('a session that cannot be renewed asks for a new login', () async {
    tokens
      ..access = 'old'
      ..refresh = 'refresh-0';
    api.routes['/users/me/account'] = (401, {'code': 'INVALID_TOKEN'});
    api.routes['/auth/refresh'] = (401, {'code': 'INVALID_TOKEN'});

    expect(
      await reasonOf(repository.fetchAccount()),
      AuthFailureReason.sessionExpired,
    );
    expect(tokens.refresh, isNull);
  });

  test('editing the profile updates the signed-in user', () async {
    tokens.access = 'access-0';
    api.routes['/users/me'] = (
      200,
      {'email': 'a@b.fr', 'fullName': 'New Name', 'role': 'WORKSHOP'},
    );

    await repository.updateProfile(fullName: 'New Name', phone: '+33612345678');

    expect(api.sent.single.$2, {
      'fullName': 'New Name',
      'phone': '+33612345678',
    });
    expect(repository.currentUser.value?.fullName, 'New Name');
  });

  test('Apple is not available yet', () async {
    expect(
      await reasonOf(repository.signInWithApple()),
      AuthFailureReason.notAvailable,
    );
  });
}
