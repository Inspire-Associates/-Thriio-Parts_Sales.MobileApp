import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/device_store.dart';
import '../../../common/auth/presentation/providers/current_user_provider.dart';

/// The shopping cart, kept on the phone so it survives closing the app.
///
/// Guests fill it too: signing in or registering (at checkout or from the
/// login screen) keeps it for the account. It is emptied when a signed-in
/// account logs out or another account signs in, so the next person on the
/// phone doesn't see it.
///
/// Only part ids and quantities are stored: prices and stock are checked
/// again when the order is placed.
///
/// State: part id -> quantity, in the order the parts were added.
class CartController extends Notifier<Map<String, int>> {
  static const int maxQuantity = 99;
  static const String storageKey = 'thriio_cart';

  @override
  Map<String, int> build() {
    ref.listen(currentUserProvider.select((user) => user?.email), (
      previous,
      next,
    ) {
      if (previous != null && previous != next) _save(const {});
    });
    unawaited(_restore());
    return const {};
  }

  Future<void> _restore() async {
    final saved = await ref.read(deviceStoreProvider).read(storageKey);
    if (!ref.mounted || saved is! Map) return;

    final restored = <String, int>{
      for (final MapEntry(:key, :value) in saved.entries)
        if (key is String && value is int && value > 0)
          key: value.clamp(1, maxQuantity),
    };
    if (restored.isEmpty) return;

    // Parts added while the saved cart was loading are kept too.
    for (final MapEntry(:key, :value) in state.entries) {
      restored[key] = ((restored[key] ?? 0) + value).clamp(1, maxQuantity);
    }
    _save(restored);
  }

  void add(String partId) => setQuantity(partId, (state[partId] ?? 0) + 1);

  /// 0 removes the part.
  void setQuantity(String partId, int quantity) {
    if (quantity <= 0) return remove(partId);
    _save({...state, partId: quantity.clamp(1, maxQuantity)});
  }

  void remove(String partId) => _save({...state}..remove(partId));

  void clear() => _save(const {});

  void _save(Map<String, int> cart) {
    state = cart;
    unawaited(
      ref
          .read(deviceStoreProvider)
          .write(storageKey, cart.isEmpty ? null : cart),
    );
  }
}

final cartProvider = NotifierProvider<CartController, Map<String, int>>(
  CartController.new,
);

/// Total number of items in the cart, used by the cart badge.
final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);

  return cart.values.fold(0, (total, quantity) => total + quantity);
});
