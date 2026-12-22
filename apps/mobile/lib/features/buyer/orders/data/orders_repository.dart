import '../../../common/auth/data/repositories/http_auth_repository.dart';
import '../../../common/auth/domain/entities/account_details.dart';
import '../../../common/auth/domain/repositories/auth_repository.dart';
import '../../../marketplace/home/data/home_sample_data.dart';
import '../domain/order.dart';

/// Checkout and order history of the signed-in buyer. Orders stay with the
/// account, so they are back after logging out and in again.
abstract interface class OrdersRepository {
  /// [items]: part id -> quantity. Prices are set by the server. Without
  /// addresses, the ones saved on the account are used.
  Future<Order> placeOrder(
    Map<String, int> items, {
    AddressDetails? deliveryAddress,
    AddressDetails? billingAddress,
  });

  Future<List<Order>> fetchOrders();

  /// 1 to 5 stars for the seller of a delivered order, once.
  Future<Order> reviewSeller(String orderId, int rating, {String comment});
}

class HttpOrdersRepository implements OrdersRepository {
  HttpOrdersRepository(this._auth);

  final HttpAuthRepository _auth;

  @override
  Future<Order> placeOrder(
    Map<String, int> items, {
    AddressDetails? deliveryAddress,
    AddressDetails? billingAddress,
  }) async {
    final data = await _auth.authorized('POST', '/orders', {
      'items': [
        for (final entry in items.entries)
          {'partId': entry.key, 'quantity': entry.value},
      ],
      'deliveryAddress': ?deliveryAddress?.toJson(),
      'billingAddress': ?billingAddress?.toJson(),
    });
    return Order.fromJson(data);
  }

  @override
  Future<List<Order>> fetchOrders() async {
    final data = await _auth.authorizedList('GET', '/orders');
    return [
      for (final item in data) Order.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<Order> reviewSeller(
    String orderId,
    int rating, {
    String comment = '',
  }) async {
    final data = await _auth.authorized('POST', '/orders/$orderId/review', {
      'rating': rating,
      if (comment.trim().isNotEmpty) 'comment': comment.trim(),
    });
    return Order.fromJson(data);
  }
}

/// Offline stand-in and for tests: keeps orders in memory per email, with
/// the prices of the sample parts.
class FakeOrdersRepository implements OrdersRepository {
  FakeOrdersRepository(this._auth);

  final AuthRepository _auth;
  final Map<String, List<Order>> _orders = {};
  int _next = 1;

  String get _email {
    final user = _auth.currentUser.value;
    if (user == null) throw const AuthFailure(AuthFailureReason.sessionExpired);
    return user.email.toLowerCase();
  }

  @override
  Future<Order> placeOrder(
    Map<String, int> items, {
    AddressDetails? deliveryAddress,
    AddressDetails? billingAddress,
  }) async {
    final email = _email;
    if (_auth.currentUser.value?.role == 'SELLER') {
      throw const AuthFailure(AuthFailureReason.notAllowed);
    }

    final lines = <OrderLine>[];
    for (final entry in items.entries) {
      final part = HomeSampleData.featuredParts
          .where((p) => p.id == entry.key)
          .firstOrNull;
      if (part == null) {
        throw const AuthFailure(AuthFailureReason.partUnavailable);
      }
      lines.add(
        OrderLine(
          partId: part.id,
          name: part.name,
          vehicle: part.vehicle,
          unitPriceCents: part.priceInCents,
          quantity: entry.value,
        ),
      );
    }

    final account = await _auth.fetchAccount();
    final delivery = deliveryAddress ?? account.deliveryAddress;
    final billing = billingAddress ?? account.billingAddress ?? delivery;
    if (delivery == null || billing == null) {
      throw const AuthFailure(AuthFailureReason.addressRequired);
    }

    final order = Order(
      id: 'fake-$_next',
      orderNumber: 'TH-${(_next++).toString().padLeft(6, '0')}',
      status: OrderStatus.placed,
      totalCents: lines.fold(0, (total, line) => total + line.totalCents),
      createdAt: DateTime.now(),
      items: lines,
      deliveryAddress: delivery,
      billingAddress: billing,
    );
    (_orders[email] ??= []).insert(0, order);
    return order;
  }

  @override
  Future<List<Order>> fetchOrders() async => [...?_orders[_email]];

  @override
  Future<Order> reviewSeller(
    String orderId,
    int rating, {
    String comment = '',
  }) async {
    final orders = _orders[_email] ?? [];
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index < 0 || !orders[index].canReview) {
      throw const AuthFailure(AuthFailureReason.notAllowed);
    }
    return orders[index] = orders[index].copyWith(
      review: OrderReview(rating: rating, comment: comment.trim()),
    );
  }
}
