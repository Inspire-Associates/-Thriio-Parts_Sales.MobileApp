import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../../core/network/api_client.dart';
import '../../../../../core/security/secure_token_storage.dart';
import '../../domain/entities/account_details.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/workshop_registration.dart';
import '../../domain/repositories/auth_repository.dart';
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
    return AccountDetails.fromJson(
      await _authorized('GET', '/users/me/account'),
    );
  }

  @override
  Future<void> updateWorkshop(WorkshopUpdate update) async {
    await _authorized('PATCH', '/users/me/workshop', update.toJson());
  }

  @override
  Future<void> updateProfile({required String fullName, String? phone}) async {
    final user = AuthUser.fromJson(
      await _authorized('PATCH', '/users/me', {
        'fullName': fullName,
        'phone': phone,
      }),
    );

    await _tokens.saveUser(jsonEncode(user.toJson()));
    _user.value = user;
  }

  /// A request as the signed-in user. An expired access token is renewed
  /// once and the request repeated.
  Future<Map<String, dynamic>> _authorized(
    String method,
    String path, [
    Map<String, Object?>? body,
  ]) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final token = await _tokens.readAccessToken();

      try {
        final response = await _dio.request<Map<String, dynamic>>(
          path,
          data: body,
          options: Options(
            method: method,
            headers: {'Authorization': 'Bearer $token'},
          ),
        );
        return response.data!;
      } on DioException catch (error) {
        if (error.response?.statusCode != 401) {
          throw AuthFailure(_reasonFor(apiErrorCode(error)));
        }
        if (attempt == 0) await _refreshSession();
      }
    }

    throw const AuthFailure(AuthFailureReason.sessionExpired);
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
      'purpose': purpose.name, // "login" | "registration"
      'locale': _languageCode() == 'fr' ? 'fr' : 'en',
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
  Future<void> registerWorkshop(WorkshopRegistration data) async {
    Map<String, Object?> address(PostalAddress a) => {
      'line1': a.line1,
      'line2': a.line2,
      'postalCode': a.postalCode,
      'city': a.city,
      'country': a.country.isoCode,
    };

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
    });

    await _saveSession(session);
  }

  // =========================
  // Helpers
  // =========================

  Future<void> _saveSession(Map<String, dynamic> data) async {
    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);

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
      'ACCOUNT_NOT_FOUND' => AuthFailureReason.accountNotFound,
      'PROVIDER_NOT_CONFIGURED' => AuthFailureReason.notAvailable,
      _ => AuthFailureReason.network,
    };
  }
}
