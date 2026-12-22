import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../data/part_details_repository.dart';
import 'known_parts_controller.dart';

/// The API when there is one, else the parts the phone knows. Tests can
/// override it.
final partDetailsRepositoryProvider = Provider<PartDetailsRepository>((ref) {
  if (!AppConfig.hasApi) {
    return FakePartDetailsRepository((id) => ref.read(knownPartsProvider)[id]);
  }
  return HttpPartDetailsRepository(createApiClient(AppConfig.apiBaseUrl));
});

/// One part's page. Seen parts are remembered, so the cart can show them.
final partDetailsProvider = FutureProvider.autoDispose
    .family<PartDetails, String>((ref, id) async {
      final details = await ref.watch(partDetailsRepositoryProvider).fetch(id);
      ref.read(knownPartsProvider.notifier).remember([details.summary]);
      return details;
    }, retry: (retryCount, error) => null);
