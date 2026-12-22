import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../data/part_search_repository.dart';

/// Part search: the API when there is one, else the offline samples. Tests
/// can override it.
final partSearchRepositoryProvider = Provider<PartSearchRepository>((ref) {
  if (!AppConfig.hasApi) return FakePartSearchRepository();
  return HttpPartSearchRepository(createApiClient(AppConfig.apiBaseUrl));
});
