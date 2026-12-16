import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/config/app_config.dart';
import '../../../../../core/localization/app_language_controller.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../../core/security/secure_token_storage.dart';
import '../../data/repositories/fake_auth_repository.dart';
import '../../data/repositories/http_auth_repository.dart';
import '../../data/services/google_auth_service.dart';
import '../../domain/repositories/auth_repository.dart';

/// The real API when the app is started with `--dart-define=API_BASE_URL=...`,
/// otherwise the offline fake (code 123456). Tests override this provider.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!AppConfig.hasApi) return FakeAuthRepository();

  return HttpAuthRepository(
    dio: createApiClient(AppConfig.apiBaseUrl),
    tokens: SecureTokenStorage(),
    google: GoogleAuthService(),
    languageCode: () => AppLanguageController.instance.languageCode,
  );
});
