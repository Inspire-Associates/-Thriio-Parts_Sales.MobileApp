import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Guest-friendly shopping cart.
///
/// Anyone can add parts without logging in. The cart is kept in memory
/// for now; it will be saved and synced with the backend at checkout.
///
/// State: part id -> quantity.
class CartController extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  void add(String partId) {
    state = {...state, partId: (state[partId] ?? 0) + 1};
  }

  void clear() {
    state = const {};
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
