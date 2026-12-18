import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Photo URLs from the API are either absolute (CDN) or a path on the API.
String resolveMediaUrl(String url) =>
    url.startsWith('/') ? '${AppConfig.apiBaseUrl}$url' : url;

/// HTTP client for the Thriio API. Errors come back as
/// `{ "code": "...", "message": "..." }`; see [apiErrorCode].
Dio createApiClient(String baseUrl) {
  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: {'Accept': 'application/json'},
    ),
  );
}

/// The API's error `code`, or null (no connection, timeout, not our API).
String? apiErrorCode(DioException error) {
  final data = error.response?.data;
  if (data is Map && data['code'] is String) return data['code'] as String;
  return null;
}
