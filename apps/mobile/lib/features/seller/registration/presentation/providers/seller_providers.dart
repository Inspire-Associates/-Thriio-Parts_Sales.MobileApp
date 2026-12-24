import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/auth/data/repositories/fake_auth_repository.dart';
import '../../../../common/auth/data/repositories/http_auth_repository.dart';
import '../../../../common/auth/presentation/providers/auth_repository_provider.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../data/seller_repository.dart';
import '../../domain/seller_application.dart';

/// The real API when the auth repository is the real one, else the fake.
final sellerRepositoryProvider = Provider<SellerRepository>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  if (auth is HttpAuthRepository) return HttpSellerRepository(auth);
  return FakeSellerRepository(auth is FakeAuthRepository ? auth : null);
});

/// Reads the signed-in seller's status from the API, so the app knows
/// whether the admin has verified them. Does nothing for other accounts.
/// Offline, the status saved on the phone stays.
Future<void> refreshSellerStatus(WidgetRef ref) async {
  if (ref.read(currentUserProvider)?.role != 'SELLER') return;
  try {
    await ref.read(sellerRepositoryProvider).fetchApplication();
  } catch (_) {
    // Keep the saved status.
  }
}

/// The signed-in seller's application, reloaded when the account changes.
final sellerApplicationProvider = FutureProvider.autoDispose<SellerApplication>(
  (ref) {
    ref.watch(currentUserProvider.select((user) => user?.email));
    return ref.watch(sellerRepositoryProvider).fetchApplication();
  },
  retry: (retryCount, error) => null,
);
