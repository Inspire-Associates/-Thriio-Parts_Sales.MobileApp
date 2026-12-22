import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/orders/data/orders_repository.dart';
import 'package:thriio/features/buyer/orders/domain/order.dart';
import 'package:thriio/features/buyer/orders/presentation/providers/orders_providers.dart';
import 'package:thriio/features/common/account/presentation/screens/details/account_orders_screen.dart';
import 'package:thriio/features/common/auth/domain/entities/account_details.dart';
import 'package:thriio/features/common/auth/domain/entities/auth_user.dart';
import 'package:thriio/features/common/auth/presentation/providers/current_user_provider.dart';
import 'package:thriio/l10n/app_localizations.dart';
import 'package:thriio/l10n/app_localizations_en.dart';
import 'package:thriio/shared/widgets/rating/seller_stars.dart';

const _address = AddressDetails(
  streetNumber: '1',
  line1: 'Rue de la Paix',
  postalCode: '75002',
  city: 'Paris',
  country: 'FR',
);

Order _order({
  OrderStatus status = OrderStatus.delivered,
  String? seller = 'Démo Pièces Lyon',
  OrderReview? review,
}) => Order(
  id: 'o-1',
  orderNumber: 'TH-000001',
  status: status,
  totalCents: 24900,
  createdAt: DateTime(2026, 12, 1),
  items: const [
    OrderLine(
      partId: 'l-1',
      name: 'Alternateur Toyota Corolla',
      vehicle: 'Toyota Corolla',
      unitPriceCents: 24900,
      quantity: 1,
    ),
  ],
  deliveryAddress: _address,
  billingAddress: _address,
  sellerName: seller,
  review: review,
);

class _Orders implements OrdersRepository {
  _Orders(this.order);

  Order order;
  final List<(String, int, String)> reviews = [];

  @override
  Future<List<Order>> fetchOrders() async => [order];

  @override
  Future<Order> reviewSeller(
    String orderId,
    int rating, {
    String comment = '',
  }) async {
    reviews.add((orderId, rating, comment));
    return order = order.copyWith(
      review: OrderReview(rating: rating, comment: comment),
    );
  }

  @override
  Future<Order> placeOrder(
    Map<String, int> items, {
    AddressDetails? deliveryAddress,
    AddressDetails? billingAddress,
  }) => throw UnimplementedError();
}

class _SignedIn extends CurrentUserNotifier {
  @override
  AuthUser? build() =>
      const AuthUser(email: 'marie@example.fr', role: 'CUSTOMER');
}

Future<void> _pump(WidgetTester tester, _Orders orders, {int tab = 4}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentUserProvider.overrideWith(_SignedIn.new),
        ordersRepositoryProvider.overrideWithValue(orders),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: AccountOrdersScreen(title: 'My orders', initialIndex: tab),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final l10n = AppLocalizationsEn();

  test('An order reads its seller and review', () {
    final order = Order.fromJson({
      'id': 'o-1',
      'orderNumber': 'TH-000001',
      'status': 'DELIVERED',
      'totalCents': 4900,
      'createdAt': '2026-12-01T10:00:00Z',
      'deliveryAddress': {
        'line1': 'Rue',
        'postalCode': '75002',
        'city': 'Paris',
        'country': 'FR',
      },
      'billingAddress': {
        'line1': 'Rue',
        'postalCode': '75002',
        'city': 'Paris',
        'country': 'FR',
      },
      'items': <Object>[],
      'seller': {'businessName': 'Démo Pièces Lyon'},
      'review': {'rating': 4, 'comment': 'Rapide'},
    });
    expect(order.sellerName, 'Démo Pièces Lyon');
    expect(order.review?.rating, 4);
    expect(order.canReview, isFalse);
    expect(_order().canReview, isTrue);
    expect(_order(status: OrderStatus.shipped).canReview, isFalse);
    expect(_order(seller: null).canReview, isFalse);
  });

  testWidgets('A delivered order is rated from "To review", once', (
    tester,
  ) async {
    final orders = _Orders(_order());
    await _pump(tester, orders);

    expect(find.text(l10n.orderSoldBy('Démo Pièces Lyon')), findsOneWidget);
    await tester.tap(find.text(l10n.reviewRateSeller));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reviewTitle('Démo Pièces Lyon')), findsOneWidget);

    // No stars, nothing to send.
    final send = find.widgetWithText(FilledButton, l10n.reviewSend);
    expect(tester.widget<FilledButton>(send).onPressed, isNull);

    await tester.tap(
      find
          .descendant(
            of: find.byType(StarPicker),
            matching: find.byIcon(Icons.star_outline_rounded),
          )
          .at(3),
    );
    await tester.enterText(find.byType(TextField), '  Bien emballé ');
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(orders.reviews, [('o-1', 4, '  Bien emballé ')]);
    // Rated: no longer waiting for a review.
    expect(find.text(l10n.reviewRateSeller), findsNothing);
    expect(find.text(l10n.accountEmptyToReview), findsOneWidget);
  });

  testWidgets('A rated order shows its stars', (tester) async {
    await _pump(
      tester,
      _Orders(_order(review: const OrderReview(rating: 5))),
      tab: 0,
    );
    expect(find.text(l10n.reviewYours), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
    expect(find.text(l10n.reviewRateSeller), findsNothing);
  });
}
