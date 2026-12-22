import '../../../common/auth/domain/entities/account_details.dart';

enum OrderStatus {
  placed,
  confirmed,
  shipped,
  delivered,
  cancelled;

  static OrderStatus fromApi(String? value) => switch (value) {
    'CONFIRMED' => confirmed,
    'SHIPPED' => shipped,
    'DELIVERED' => delivered,
    'CANCELLED' => cancelled,
    _ => placed,
  };
}

class OrderLine {
  const OrderLine({
    required this.partId,
    required this.name,
    required this.vehicle,
    required this.unitPriceCents,
    required this.quantity,
  });

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    partId: json['partId'] as String,
    name: json['name'] as String,
    vehicle: (json['vehicle'] as String?) ?? '',
    unitPriceCents: (json['unitPriceCents'] as num).toInt(),
    quantity: (json['quantity'] as num).toInt(),
  );

  final String partId;
  final String name;
  final String vehicle;
  final int unitPriceCents;
  final int quantity;

  int get totalCents => unitPriceCents * quantity;
}

/// The buyer's stars for the seller of an order.
class OrderReview {
  const OrderReview({required this.rating, this.comment = ''});

  static OrderReview? fromJson(Object? json) => switch (json) {
    {'rating': final num rating} => OrderReview(
      rating: rating.toInt(),
      comment: json['comment'] as String? ?? '',
    ),
    _ => null,
  };

  /// 1 to 5.
  final int rating;
  final String comment;
}

/// A placed order, as the Orders tab shows it.
class Order {
  const Order({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.totalCents,
    required this.createdAt,
    required this.items,
    required this.deliveryAddress,
    required this.billingAddress,
    this.currency = 'EUR',
    this.sellerName,
    this.review,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    orderNumber: json['orderNumber'] as String,
    status: OrderStatus.fromApi(json['status'] as String?),
    currency: (json['currency'] as String?) ?? 'EUR',
    totalCents: (json['totalCents'] as num).toInt(),
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    deliveryAddress: AddressDetails.fromJson(
      json['deliveryAddress'] as Map<String, dynamic>,
    ),
    billingAddress: AddressDetails.fromJson(
      json['billingAddress'] as Map<String, dynamic>,
    ),
    items: [
      for (final item in (json['items'] as List<dynamic>? ?? const []))
        OrderLine.fromJson(item as Map<String, dynamic>),
    ],
    sellerName: switch (json['seller']) {
      {'businessName': final String name} => name,
      _ => null,
    },
    review: OrderReview.fromJson(json['review']),
  );

  Order copyWith({OrderReview? review}) => Order(
    id: id,
    orderNumber: orderNumber,
    status: status,
    currency: currency,
    totalCents: totalCents,
    createdAt: createdAt,
    items: items,
    deliveryAddress: deliveryAddress,
    billingAddress: billingAddress,
    sellerName: sellerName,
    review: review ?? this.review,
  );

  final String id;

  /// e.g. `TH-000123`.
  final String orderNumber;
  final OrderStatus status;
  final String currency;
  final int totalCents;
  final DateTime createdAt;
  final List<OrderLine> items;
  final AddressDetails deliveryAddress;
  final AddressDetails billingAddress;

  /// Who sold it; null for orders of the app's sample parts.
  final String? sellerName;
  final OrderReview? review;

  /// Arrived, from a seller, and not rated yet.
  bool get canReview =>
      status == OrderStatus.delivered && sellerName != null && review == null;

  int get itemCount => items.fold(0, (total, item) => total + item.quantity);
}
