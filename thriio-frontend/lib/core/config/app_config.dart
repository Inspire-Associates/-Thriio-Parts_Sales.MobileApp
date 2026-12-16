/// Build-time settings, passed with `--dart-define` (no secrets here):
///
/// ```
/// flutter run \
///   --dart-define=API_BASE_URL=http://10.0.2.2:3000 \
///   --dart-define=GOOGLE_SERVER_CLIENT_ID=xxxx-web.apps.googleusercontent.com \
///   --dart-define=GOOGLE_IOS_CLIENT_ID=xxxx-ios.apps.googleusercontent.com
/// ```
///
/// Without API_BASE_URL the app uses the offline fake (code 123456).
class AppConfig {
  AppConfig._();

  /// Android emulator: http://10.0.2.2:3000, iOS simulator:
  /// http://localhost:3000, phone on Wi-Fi: `http://<PC LAN IP>:3000`.
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Google OAuth "Web application" client ID. The backend accepts ID tokens
  /// issued for it (GOOGLE_CLIENT_IDS).
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// Google OAuth "iOS" client ID (iOS only).
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  static bool get hasApi => apiBaseUrl.isNotEmpty;

  static bool get hasGoogle => googleServerClientId.isNotEmpty;
}
