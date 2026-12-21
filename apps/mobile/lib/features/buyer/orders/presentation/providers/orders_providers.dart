import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/auth/data/repositories/http_auth_repository.dart';
import '../../../../common/auth/presentation/providers/auth_repository_provider.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../data/orders_repository.dart';
import '../../domain/order.dart';

/// The real API when the auth repository is the real one, else the fake.
final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  if (auth is HttpAuthRepository) return HttpOrdersRepository(auth);
  return FakeOrdersRepository(auth);
});

/// The signed-in buyer's orders, newest first; empty for a guest. Reloaded
/// when the account changes.
final ordersProvider = FutureProvider.autoDispose<List<Order>>((ref) async {
  final email = ref.watch(currentUserProvider.select((user) => user?.email));
  if (email == null) return const [];
  return ref.watch(ordersRepositoryProvider).fetchOrders();
}, retry: (retryCount, error) => null);
