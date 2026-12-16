import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/entities/account_details.dart';
import '../../auth/presentation/providers/auth_repository_provider.dart';
import '../../auth/presentation/providers/current_user_provider.dart';

/// The signed-in user's details, loaded when a screen needs them and again
/// whenever the user changes (for example after editing the profile).
final accountDetailsProvider = FutureProvider.autoDispose<AccountDetails>((
  ref,
) {
  ref.watch(currentUserProvider);
  return ref.watch(authRepositoryProvider).fetchAccount();
}, retry: (retryCount, error) => null);
