import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/config/app_config.dart';
import '../../../../../core/network/api_client.dart';
import '../../data/address_search_repository.dart';
import '../../data/postal_code_directory.dart';

/// Postal codes from `assets/data/postal_codes/*.csv`, loaded once.
final postalCodeDirectoryProvider = FutureProvider<PostalCodeDirectory>(
  (ref) => PostalCodeDirectory.loadFromAssets(rootBundle),
);

/// Address suggestions while typing: the API when there is one, else the
/// offline samples. Tests can override it.
final addressSearchRepositoryProvider = Provider<AddressSearchRepository>((
  ref,
) {
  if (!AppConfig.hasApi) return FakeAddressSearchRepository();
  return HttpAddressSearchRepository(createApiClient(AppConfig.apiBaseUrl));
});
