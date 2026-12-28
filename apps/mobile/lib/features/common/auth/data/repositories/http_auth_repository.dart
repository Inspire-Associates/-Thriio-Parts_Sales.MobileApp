import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../../core/network/api_client.dart';
import '../../../../../core/security/secure_token_storage.dart';
import '../../domain/entities/account_details.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/workshop_registration.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../seller/registration/domain/seller_application.dart';
import '../services/google_auth_service.dart';

/// Talks to the Thriio API (`Thriio-Backend`, NestJS).
///
/// Sessions are saved in [SecureTokenStorage]. API error codes become
/// [AuthFailure]s, so the screens work the same as with the fake.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({
    required this._dio,
    required this._tokens,
    required this._google,
    required this._languageCode,
  });

  final Dio _dio;
  final SecureTokenStorage _tokens;
  final GoogleAuthService _google;

  /// "fr" or "en": the language of the code email.
  final String Function() _languageCode;

  // =========================
  // Session
  // =========================

  final ValueNotifier<AuthUser?> _user = ValueNotifier(null);

  @override
  ValueListenable<AuthUser?> get currentUser => _user;

  @override
  Future<void> restoreSession() async {
    try {
      if (await _tokens.readRefreshToken() == null) return;

      // Show the saved profile straight away, also when offline.
      final saved = await _tokens.readUser();
      if (saved != null) {
        _user.value = AuthUser.fromJson(
          jsonDecode(saved) as Map<String, dynamic>,
        );
      }

      await _refreshSession();
    } catch (error) {
      debugPrint('Could not restore the session: $error');
    }
  }

  Future<void>? _refreshing;

  /// Swaps the refresh token for a new session. A refresh token works once,
  /// so callers that arrive together share the same request.
  Future<void> _refreshSession() {
    return _refreshing ??= _doRefresh().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<void> _doRefresh() async {
    final refreshToken = await _tokens.readRefreshToken();
    if (refreshToken == null) {
      throw const AuthFailure(AuthFailureReason.sessionExpired);
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      // Logged out or signed in again while we were waiting.
      if (await _tokens.readRefreshToken() != refreshToken) return;
      await _saveSession(response.data!);
    } on DioException catch (error) {
      // Only a clear "no" from the server ends the session. Being offline
      // or a server error doesn't.
      if (error.response?.statusCode != 401) {
        throw const AuthFailure(AuthFailureReason.network);
      }
      if (await _tokens.readRefreshToken() != refreshToken) return;
      await _tokens.clear();
      _user.value = null;
      throw const AuthFailure(AuthFailureReason.sessionExpired);
    }
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _tokens.readRefreshToken();

    await _tokens.clear();
    _user.value = null;

    if (refreshToken == null) return;
    try {
      await _post('/auth/logout', {'refreshToken': refreshToken});
    } on AuthFailure {
      // Offline: the phone is signed out anyway.
    }
  }

  // =========================
  // Account
  // =========================

  @override
  Future<AccountDetails> fetchAccount() async {
    final account = AccountDetails.fromJson(
      await authorized('GET', '/users/me/account'),
    );

    // An admin may have approved a new name since the session was saved.
    final user = _user.value;
    if (user != null &&
        user.email == account.email &&
        user.fullName != account.fullName) {
      final renamed = user.copyWith(fullName: account.fullName);
      await _tokens.saveUser(jsonEncode(renamed.toJson()));
      _user.value = renamed;
    }
    return account;
  }

  @override
  Future<void> markDecisionSeen(String id) async {
    await authorized('POST', '/users/me/profile-changes/$id/seen');
  }

  @override
  Future<void> updateWorkshop(WorkshopUpdate update) async {
    await authorized('PATCH', '/users/me/workshop', update.toJson());
  }

  @override
  Future<bool> updateProfile({required String fullName, String? phone}) async {
    final json = await authorized('PATCH', '/users/me', {
      'fullName': fullName,
      'phone': phone,
    });
    final user = AuthUser.fromJson(json)
        .copyWith(sellerVerified: _user.value?.sellerVerified ?? false);

    await _tokens.saveUser(jsonEncode(user.toJson()));
    _user.value = user;
    // A seller's change waits for approval: the server returns it as pending.
    return json['pendingProfileChange'] == null;
  }

  /// The seller's status from the API (see HttpSellerRepository). Kept in
  /// the saved session, so the app opens on the right home.
  Future<void> setSellerVerified(bool verified) async {
    final current = _user.value;
    if (current == null || current.sellerVerified == verified) return;

    final user = current.copyWith(sellerVerified: verified);
    await _tokens.saveUser(jsonEncode(user.toJson()));
    _user.value = user;
  }

  @override
  Future<void> uploadImage(
    AccountImage kind,
    Uint8List bytes, {
    required String filename,
  }) async {
    final data = await authorized(
      'PUT',
      _imagePath(kind),
      // Built per attempt: a FormData can only be sent once.
      () => FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: filename),
      }),
    );
    if (kind == AccountImage.avatar) await _setAvatar(data['url'] as String?);
  }

  @override
  Future<void> removeImage(AccountImage kind) async {
    await authorized('DELETE', _imagePath(kind));
    if (kind == AccountImage.avatar) await _setAvatar(null);
  }

  static String _imagePath(AccountImage kind) => switch (kind) {
    AccountImage.avatar => '/users/me/avatar',
    AccountImage.logo => '/users/me/workshop/logo',
  };

  Future<void> _setAvatar(String? url) async {
    final current = _user.value;
    if (current == null) return;

    final user = AuthUser(
      email: current.email,
      fullName: current.fullName,
      role: current.role,
      avatarUrl: url,
      sellerVerified: current.sellerVerified,
    );
    await _tokens.saveUser(jsonEncode(user.toJson()));
    _user.value = user;
  }

  /// A request as the signed-in user, also used by the seller repository.
  /// An expired access token is renewed once and the request repeated.
  /// [body] is JSON, or a function that builds the body for each attempt.
  Future<Map<String, dynamic>> authorized(
    String method,
    String path, [
    Object? body,
  ]) async {
    final data = await _authorizedRaw(method, path, body);
    // 204 responses have no body.
    return data is Map<String, dynamic> ? data : const {};
  }

  /// Like [authorized], for endpoints that answer with a JSON array.
  Future<List<dynamic>> authorizedList(
    String method,
    String path, [
    Object? body,
  ]) async {
    final data = await _authorizedRaw(method, path, body);
    return data is List<dynamic> ? data : const [];
  }

  Future<Object?> _authorizedRaw(
    String method,
    String path,
    Object? body,
  ) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final token = await _tokens.readAccessToken();

      try {
        final response = await _dio.request<Object?>(
          path,
          data: body is FormData Function() ? body() : body,
          options: Options(
            method: method,
            headers: {'Authorization': 'Bearer $token'},
          ),
        );
        return response.data;
      } on DioException catch (error) {
        if (error.response?.statusCode != 401) {
          final code = apiErrorCode(error);
          throw AuthFailure(_reasonFor(code), code: code);
        }
        if (attempt == 0) await _refreshSession();
      }
    }

    throw const AuthFailure(AuthFailureReason.sessionExpired);
  }

  // =========================
  // Password
  // =========================

  String get _locale => _languageCode() == 'fr' ? 'fr' : 'en';

  @override
  Future<LoginMethod> startLogin(String email) async {
    final data = await _post('/auth/login/start', {
      'email': email.trim(),
      'locale': _locale,
    });
    return data['method'] == 'password'
        ? LoginMethod.password
        : LoginMethod.code;
  }

  @override
  Future<void> loginWithPassword({
    required String email,
    required String password,
  }) async {
    final data = await _post('/auth/password/login', {
      'email': email.trim(),
      'password': password,
    });
    await _saveSession(data);
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    await _post('/auth/password/forgot', {
      'email': email.trim(),
      'locale': _locale,
    });
  }

  @override
  Future<String> verifyResetCode({
    required String email,
    required String code,
  }) async {
    final data = await _post('/auth/password/reset/verify', {
      'email': email.trim(),
      'code': code,
    });
    final token = data['resetToken'];
    if (token is! String) throw const AuthFailure(AuthFailureReason.network);
    return token;
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    final data = await _post('/auth/password/reset', {
      'resetToken': resetToken,
      'newPassword': newPassword,
    });
    await _saveSession(data);
  }

  @override
  Future<void> setPassword({
    required String newPassword,
    String? currentPassword,
  }) async {
    await authorized('PUT', '/auth/password', {
      'newPassword': newPassword,
      'currentPassword': ?currentPassword,
    });
  }

  // =========================
  // Email code
  // =========================

  @override
  Future<void> requestEmailCode(
    String email, {
    EmailCodePurpose purpose = EmailCodePurpose.login,
  }) async {
    await _post('/auth/otp/request', {
      'email': email.trim(),
      'purpose': purpose.name, // "login" | "registration" | "checkout"
      'locale': _locale,
    });
  }

  @override
  Future<void> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    final data = await _post('/auth/otp/verify', {
      'email': email.trim(),
      'code': code,
    });
    await _saveSession(data);
  }

  @override
  Future<RegistrationEmailCheck> verifyRegistrationCode({
    required String email,
    required String code,
  }) async {
    final data = await _post('/auth/register/otp/verify', {
      'email': email.trim(),
      'code': code,
    });

    if (data['status'] == 'accountExists') {
      // The server already signed this account in; "Log In" just closes.
      await _saveSession(data);
      return const RegistrationEmailCheck(
        status: RegistrationEmailStatus.accountExists,
      );
    }

    return RegistrationEmailCheck(
      status: RegistrationEmailStatus.available,
      onboardingToken: data['onboardingToken'] as String,
    );
  }

  // =========================
  // Google / Apple
  // =========================

  @override
  Future<void> signInWithGoogle() async {
    final account = await _google.pickAccount();
    final data = await _post('/auth/google', {'idToken': account.idToken});
    await _saveSession(data);
  }

  /// Registration: the API checks the Google token and returns an
  /// onboarding token, used as the registration's verification token.
  @override
  Future<SocialProfile> fetchGoogleProfile() async {
    final account = await _google.pickAccount();
    final data = await _post('/auth/register/social', {
      'provider': 'google',
      'idToken': account.idToken,
    });

    final fullName = (data['fullName'] as String?) ?? '';

    return SocialProfile(
      fullName: fullName.isEmpty ? account.fullName : fullName,
      email: data['email'] as String,
      idToken: data['onboardingToken'] as String,
    );
  }

  /// Apple comes later (needs an Apple Developer account).
  @override
  Future<void> signInWithApple() async =>
      throw const AuthFailure(AuthFailureReason.notAvailable);

  @override
  Future<SocialProfile> fetchAppleProfile() async =>
      throw const AuthFailure(AuthFailureReason.notAvailable);

  // =========================
  // Workshop registration
  // =========================

  @override
  Future<UploadedAuthorizedId> uploadRegistrationAuthorizedId({
    required String verificationToken,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.put<Object?>(
        '/auth/register/workshop/authorized-id',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: fileName),
        }),
        options: Options(headers: {'X-Verification-Token': verificationToken}),
      );
    } on DioException catch (error) {
      throw AuthFailure(_reasonFor(apiErrorCode(error)));
    }

    final data = response.data;
    if (data is! Map<String, dynamic> || data['authorizedIdToken'] is! String) {
      throw const AuthFailure(AuthFailureReason.network);
    }
    return UploadedAuthorizedId(
      token: data['authorizedIdToken'] as String,
      document: AuthorizedIdDocument.fromJson(data),
    );
  }

  @override
  Future<AuthorizedIdDocument> replaceAuthorizedId(
    Uint8List bytes, {
    required String fileName,
  }) async {
    final data = await authorized(
      'PUT',
      '/users/me/workshop/authorized-id',
      // Built per attempt: a FormData can only be sent once.
      () => FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: fileName),
      }),
    );
    return AuthorizedIdDocument.fromJson(data);
  }

  @override
  Future<void> registerWorkshop(WorkshopRegistration data) async {
    Map<String, Object?> address(PostalAddress a) => a.toJson();

    final session = await _post('/auth/register/workshop', {
      'workshopName': data.workshopName,
      'companyNumber': data.companyNumber,
      'vatNumber': data.vatNumber,
      'fullName': data.fullName,
      'email': data.email,
      'phone': data.phone,
      'billingAddress': address(data.billingAddress),
      'deliveryAddress': address(data.deliveryAddress),
      'acceptedTerms': data.acceptedTerms,
      'verificationToken': data.verificationToken,
      'authorizedIdToken': data.authorizedIdToken,
    });

    await _saveSession(session);
  }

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
    final session = await _post('/auth/register/personal', {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'deliveryAddress': AddressDetails.fromPostal(deliveryAddress).toJson(),
      if (billingAddress != null)
        'billingAddress': AddressDetails.fromPostal(billingAddress).toJson(),
      'acceptedTerms': acceptedTerms,
      'verificationToken': verificationToken,
    });

    await _saveSession(session);
  }

  @override
  Future<void> updateAddresses({
    required PostalAddress deliveryAddress,
    required PostalAddress billingAddress,
  }) async {
    await authorized('PATCH', '/users/me/addresses', {
      'deliveryAddress': AddressDetails.fromPostal(deliveryAddress).toJson(),
      'billingAddress': AddressDetails.fromPostal(billingAddress).toJson(),
    });
  }

  @override
  Future<void> registerSeller({
    required SellerBusinessDetails details,
    required String email,
    required String verificationToken,
  }) async {
    final session = await _post('/auth/register/seller', {
      ...details.toJson(),
      'email': email,
      'verificationToken': verificationToken,
    });

    await _saveSession(session);
  }

  // =========================
  // Helpers
  // =========================

  Future<void> _saveSession(Map<String, dynamic> data) async {
    var user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    // A token refresh keeps the seller status already read. A different
    // account starts unverified until the app reads its status.
    final previous = _user.value;
    if (previous != null && previous.email == user.email) {
      user = user.copyWith(sellerVerified: previous.sellerVerified);
    }

    await _tokens.saveSession(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
    await _tokens.saveUser(jsonEncode(user.toJson()));
    _user.value = user;
  }

  /// POSTs JSON; returns the JSON body (empty for 204).
  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object?> body,
  ) async {
    try {
      final response = await _dio.post<Object?>(path, data: body);
      final data = response.data;
      return data is Map<String, dynamic> ? data : const {};
    } on DioException catch (error) {
      throw AuthFailure(_reasonFor(apiErrorCode(error)));
    }
  }

  static AuthFailureReason _reasonFor(String? code) {
    return switch (code) {
      'INVALID_CODE' => AuthFailureReason.invalidCode,
      'EXPIRED_CODE' => AuthFailureReason.expiredCode,
      'TOO_MANY_ATTEMPTS' ||
      'TOO_MANY_REQUESTS' => AuthFailureReason.tooManyAttempts,
      'EMAIL_ALREADY_USED' => AuthFailureReason.emailAlreadyUsed,
      'COMPANY_NUMBER_ALREADY_USED' =>
        AuthFailureReason.companyNumberAlreadyUsed,
      'REGISTRATION_NUMBER_ALREADY_USED' =>
        AuthFailureReason.registrationNumberAlreadyUsed,
      'ACCOUNT_NOT_FOUND' => AuthFailureReason.accountNotFound,
      'INVALID_CREDENTIALS' => AuthFailureReason.invalidCredentials,
      'WRONG_PASSWORD' => AuthFailureReason.wrongPassword,
      'INVALID_IMAGE' || 'FILE_TOO_LARGE' => AuthFailureReason.invalidImage,
      'INVALID_FILE' => AuthFailureReason.invalidFile,
      'DOCUMENTS_MISSING' => AuthFailureReason.documentsMissing,
      'DOCUMENTS_REJECTED' => AuthFailureReason.documentsRejected,
      'AUTHORIZED_ID_REQUIRED' => AuthFailureReason.authorizedIdRequired,
      'APPLICATION_LOCKED' => AuthFailureReason.applicationLocked,
      'UNKNOWN_PART' => AuthFailureReason.partUnavailable,
      'ADDRESS_REQUIRED' => AuthFailureReason.addressRequired,
      'FORBIDDEN' => AuthFailureReason.notAllowed,
      'PROVIDER_NOT_CONFIGURED' => AuthFailureReason.notAvailable,
      _ => AuthFailureReason.network,
    };
  }
}
