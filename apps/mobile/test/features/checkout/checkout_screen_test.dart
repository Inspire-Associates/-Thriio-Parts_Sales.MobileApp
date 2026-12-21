import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thriio/app/router/app_routes.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/cart/application/cart_controller.dart';
import 'package:thriio/features/buyer/cart/presentation/screens/cart_screen.dart';
import 'package:thriio/features/buyer/checkout/presentation/screens/checkout_screen.dart';
import 'package:thriio/features/common/account/presentation/screens/details/account_orders_screen.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/domain/entities/workshop_registration.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/common/registration/data/postal_code_directory.dart';
import 'package:thriio/features/common/registration/presentation/providers/postal_code_provider.dart';
import 'package:thriio/l10n/app_localizations.dart';

import '../../support/labeled_field.dart';

/// Small in-memory postal list instead of the CSV assets.
final _testPostalCodes = PostalCodeDirectory.fromCsv({
  SupportedCountry.fr:
      'country_code,postal_code,place_name\n'
      'FR,69001,Lyon\nFR,69002,Lyon',
});

const _email = 'marie@example.fr';

Future<(FakeAuthRepository, ProviderContainer)> _pump(
  WidgetTester tester, {
  FakeAuthRepository? auth,
}) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repository = auth ?? FakeAuthRepository(delay: Duration.zero);
  final router = GoRouter(
    initialLocation: AppRoutes.cart,
    routes: [
      GoRoute(
        path: AppRoutes.buyerHome,
        builder: (_, _) => const Scaffold(body: Text('home')),
      ),
      GoRoute(path: AppRoutes.cart, builder: (_, _) => const CartScreen()),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (_, _) => const CheckoutScreen(),
      ),
      GoRoute(
        path: AppRoutes.buyerOrders,
        builder: (_, _) => const AccountOrdersScreen(title: 'My orders'),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const Scaffold(body: Text('login')),
      ),
      GoRoute(
        path: AppRoutes.workshopRegister,
        builder: (_, _) => const Scaffold(body: Text('workshop register')),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        postalCodeDirectoryProvider.overrideWith(
          (ref) async => _testPostalCodes,
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(CartScreen)),
  );
  return (repository, container);
}

Finder _field(WidgetTester tester, String label) => labeledField(tester, label);

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = _field(tester, label);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Cart -> Checkout -> email -> code.
Future<void> _emailAndCode(WidgetTester tester) async {
  await _tap(tester, find.text('Checkout'));
  await _enter(tester, 'Email address', _email);
  await _tap(tester, find.text('Continue'));
  await tester.enterText(
    find.byType(EditableText).last,
    FakeAuthRepository.testCode,
  );
  await tester.pumpAndSettle();
  if (find.textContaining('Verify').evaluate().isNotEmpty) {
    await _tap(tester, find.textContaining('Verify').last);
  }
}

void main() {
  testWidgets('Guest: email + address creates the account and the order', (
    tester,
  ) async {
    final (auth, container) = await _pump(tester);
    container.read(cartProvider.notifier)
      ..add('p-1003')
      ..add('p-1003');
    await tester.pumpAndSettle();

    expect(find.text('Air Filter'), findsOneWidget);
    await _emailAndCode(tester);

    // New email: only the name and the addresses are asked.
    expect(find.text('Delivery details'), findsOneWidget);
    expect(auth.currentUser.value, isNull);

    await _enter(tester, 'Full name', 'Marie Martin');
    await _enter(tester, 'Phone number', '+33 6 12 34 56 78');
    await _enter(tester, 'Street number', '12');
    await _enter(tester, 'Street address', 'Rue de la République');
    await _enter(tester, 'Postal code', '69002');
    await _enter(tester, 'City', 'Lyon');
    await _tap(
      tester,
      find.text('I agree to the Terms of Service and Privacy Policy'),
    );
    await _tap(tester, find.text('Continue to review'));

    // Signed in automatically, as a personal account.
    expect(auth.currentUser.value?.role, 'CUSTOMER');
    expect(auth.personalAccounts[_email]?.deliveryAddress.postalCode, '69002');
    expect(find.text('Place order'), findsOneWidget);
    expect(find.textContaining('12 Rue de la République'), findsWidgets);

    await _tap(tester, find.text('Place order'));

    expect(container.read(cartProvider), isEmpty);
    expect(find.text('TH-000001'), findsOneWidget);
    expect(find.text('2 × Air Filter'), findsOneWidget);
  });

  testWidgets('The terms are needed to create the account', (tester) async {
    final (auth, container) = await _pump(tester);
    container.read(cartProvider.notifier).add('p-1003');
    await tester.pumpAndSettle();

    await _emailAndCode(tester);
    await _enter(tester, 'Full name', 'Marie Martin');
    await _enter(tester, 'Phone number', '+33 6 12 34 56 78');
    await _enter(tester, 'Street number', '12');
    await _enter(tester, 'Street address', 'Rue de la République');
    await _enter(tester, 'Postal code', '69002');
    await _enter(tester, 'City', 'Lyon');
    await _tap(tester, find.text('Continue to review'));

    expect(find.text('Please accept the terms to continue'), findsOneWidget);
    expect(auth.currentUser.value, isNull);
  });

  testWidgets('Returning buyer: the same email logs back in with history', (
    tester,
  ) async {
    final auth = FakeAuthRepository(delay: Duration.zero);
    await tester.runAsync(
      () => auth.registerPersonal(
        fullName: 'Marie Martin',
        email: _email,
        phone: '+33 6 12 34 56 78',
        deliveryAddress: const PostalAddress(
          streetNumber: '12',
          line1: 'Rue de la République',
          postalCode: '69002',
          city: 'Lyon',
          country: SupportedCountry.fr,
        ),
        acceptedTerms: true,
        verificationToken: 'token',
      ),
    );
    await tester.runAsync(auth.logout);

    final (_, container) = await _pump(tester, auth: auth);
    container.read(cartProvider.notifier).add('p-1001');
    await tester.pumpAndSettle();

    await _emailAndCode(tester);

    // No address form: the saved one is used.
    expect(auth.currentUser.value?.role, 'CUSTOMER');
    expect(find.text('Delivery details'), findsNothing);
    expect(find.text('Place order'), findsOneWidget);
    expect(find.textContaining('69002 Lyon'), findsWidgets);

    await _tap(tester, find.text('Place order'));
    expect(find.text('1 × Alternator (Valeo)'), findsOneWidget);
  });

  testWidgets('Workshops are pointed to their account', (tester) async {
    final (_, container) = await _pump(tester);
    container.read(cartProvider.notifier).add('p-1001');
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Checkout'));

    expect(find.text('Buying for a workshop?'), findsOneWidget);
    await _tap(tester, find.text('Register your workshop'));
    expect(find.text('workshop register'), findsOneWidget);
  });
}
