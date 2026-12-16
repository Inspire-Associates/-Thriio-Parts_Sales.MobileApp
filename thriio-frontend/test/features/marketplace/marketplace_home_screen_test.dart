import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thriio/features/common/auth/domain/entities/account_details.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/navigation/buyer_navigation_shell.dart';
import 'package:thriio/features/common/auth/domain/entities/auth_user.dart';
import 'package:thriio/features/buyer/cart/application/cart_controller.dart';
import 'package:thriio/features/common/account/presentation/screens/account_screen.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/marketplace/home/presentation/screens/marketplace_home_screen.dart';
import 'package:thriio/l10n/app_localizations.dart';
import 'package:thriio/shared/widgets/cards/product_card.dart';

/// A repository that starts signed in with the given role.
class _SignedInRepository extends FakeAuthRepository {
  final List<WorkshopUpdate> workshopUpdates = [];

  @override
  Future<void> updateWorkshop(WorkshopUpdate update) async {
    workshopUpdates.add(update);
  }

  _SignedInRepository(String role)
    : _user = ValueNotifier(AuthUser(email: 'test@example.fr', role: role)),
      super(delay: Duration.zero);

  final ValueNotifier<AuthUser?> _user;

  @override
  ValueListenable<AuthUser?> get currentUser => _user;

  @override
  Future<void> logout() async => _user.value = null;

  @override
  Future<AccountDetails> fetchAccount() async => AccountDetails(
    email: 'test@example.fr',
    fullName: _user.value!.fullName,
    phone: '+33 6 12 34 56 78',
    workshop: const WorkshopDetails(
      name: 'Garage Martin',
      companyNumber: '73282932000074',
      vatNumber: 'FR44732829320',
      country: 'FR',
      billingAddress: AddressDetails(
        line1: '12 rue de la Paix',
        postalCode: '75002',
        city: 'Paris',
        country: 'FR',
      ),
      deliveryAddress: AddressDetails(
        line1: '5 avenue Foch',
        postalCode: '69006',
        city: 'Lyon',
        country: 'FR',
      ),
    ),
  );

  @override
  Future<void> updateProfile({required String fullName, String? phone}) async {
    _user.value = AuthUser(email: 'test@example.fr', fullName: fullName);
  }
}

Widget _buildHome({
  Locale locale = const Locale('en'),
  double textScale = 1,
  FakeAuthRepository? repository,
  Widget home = const MarketplaceHomeScreen(),
}) {
  return ProviderScope(
    overrides: [
      if (repository != null)
        authRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
      home: home,
    ),
  );
}

Future<void> _setPhoneSize(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

// The vertical page list (the banner and featured row also scroll).
Finder get _pageScrollable => find.byWidgetPredicate(
  (widget) =>
      widget is Scrollable && widget.axisDirection == AxisDirection.down,
);

void main() {
  testWidgets('Home shows search, vehicle, categories and featured parts', (
    tester,
  ) async {
    await _setPhoneSize(tester);

    await tester.pumpWidget(_buildHome());
    await tester.pump();

    expect(find.text('Select Your Vehicle'), findsOneWidget);
    expect(find.text('Shop by Category'), findsOneWidget);
    expect(find.text('Engine Parts'), findsOneWidget);

    // Featured parts are below the first screen on phones.
    await tester.scrollUntilVisible(
      find.text('Alternator (Valeo)'),
      300,
      scrollable: _pageScrollable,
    );
    expect(find.byType(ProductCard), findsWidgets);

    // Request a Part is at the bottom of the list.
    await tester.scrollUntilVisible(
      find.text('Request a Part'),
      300,
      scrollable: _pageScrollable,
    );
    expect(find.text('Request a Part'), findsOneWidget);
  });

  testWidgets('Add to cart confirms with a message', (tester) async {
    await _setPhoneSize(tester);

    await tester.pumpWidget(_buildHome());
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Alternator (Valeo)'),
      300,
      scrollable: _pageScrollable,
    );

    // Tap the add-to-cart button inside the Alternator card itself,
    // so the test does not depend on the order of featured parts.
    final Finder alternatorCard = find.ancestor(
      of: find.text('Alternator (Valeo)'),
      matching: find.byType(ProductCard),
    );

    final Finder addToCartButton = find.descendant(
      of: alternatorCard,
      matching: find.byIcon(Icons.shopping_cart_outlined),
    );

    await tester.ensureVisible(addToCartButton);
    await tester.pump();

    await tester.tap(addToCartButton);
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
  });

  for (final (role, hasCart) in [
    (null, false),
    ('SELLER', false),
    ('CUSTOMER', true),
    ('WORKSHOP', true),
  ]) {
    testWidgets('Cart icon for ${role ?? 'guest'}: $hasCart', (tester) async {
      await _setPhoneSize(tester);

      await tester.pumpWidget(
        _buildHome(repository: role == null ? null : _SignedInRepository(role)),
      );
      await tester.pump();

      expect(
        find.byIcon(Icons.shopping_cart_outlined).hitTestable(),
        hasCart ? findsWidgets : findsNothing,
      );
      expect(find.byTooltip('Cart'), hasCart ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('Sign-in strip: only for guests, only on the Account tab', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    const prompt = 'Sign in to unlock your experience';

    Widget nav(int index) => Scaffold(
      bottomNavigationBar: BuyerBottomNavigation(
        currentIndex: index,
        onSelected: (_) {},
      ),
    );

    await tester.pumpWidget(_buildHome(home: nav(0)));
    await tester.pumpAndSettle();
    expect(find.text(prompt), findsNothing);

    await tester.pumpWidget(_buildHome(home: nav(4)));
    await tester.pumpAndSettle();
    expect(find.text(prompt), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Log In'), findsOneWidget);

    final repository = _SignedInRepository('WORKSHOP');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_buildHome(repository: repository, home: nav(4)));
    await tester.pumpAndSettle();
    expect(find.text(prompt), findsNothing);

    await repository.logout();
    await tester.pumpAndSettle();
    expect(find.text(prompt), findsOneWidget);
  });

  testWidgets('Header shows language, notifications and cart; no profile', (
    tester,
  ) async {
    await _setPhoneSize(tester);

    await tester.pumpWidget(
      _buildHome(repository: _SignedInRepository('WORKSHOP')),
    );
    await tester.pump();

    expect(find.byIcon(Icons.menu_rounded), findsNothing);
    expect(find.byIcon(Icons.person_outline_rounded), findsNothing);

    final language = tester.getCenter(find.byIcon(Icons.language_rounded));
    final notifications = tester.getCenter(
      find.byIcon(Icons.notifications_none_rounded),
    );
    final cart = tester.getCenter(find.byTooltip('Cart'));

    expect(language.dx, lessThan(notifications.dx));
    expect(notifications.dx, lessThan(cart.dx));
  });

  testWidgets('Cart badge shows the number of items', (tester) async {
    await _setPhoneSize(tester);

    await tester.pumpWidget(
      _buildHome(repository: _SignedInRepository('CUSTOMER')),
    );
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MarketplaceHomeScreen)),
    );
    container.read(cartProvider.notifier)
      ..add('a')
      ..add('a');
    await tester.pump();

    expect(find.byTooltip('Cart, 2 items'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('Guest account: Sign in / Register opens the options', (
    tester,
  ) async {
    await _setPhoneSize(tester);

    await tester.pumpWidget(_buildHome(home: const AccountScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Thriio'), findsOneWidget);
    expect(find.text('My orders'), findsOneWidget);
    expect(find.text('Log out'), findsNothing);
    expect(find.text('Log In'), findsNothing);

    await tester.tap(find.text('Sign in / Register'));
    await tester.pumpAndSettle();

    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('New to Thriio? Create an account'), findsOneWidget);
  });

  testWidgets('Workshop account: profile, business menu and Log out', (
    tester,
  ) async {
    await _setPhoneSize(tester);

    final repository = FakeAuthRepository(delay: Duration.zero);
    await tester.pumpWidget(
      _buildHome(repository: repository, home: const AccountScreen()),
    );
    await tester.pumpAndSettle();

    final login = repository.verifyEmailCode(
      email: 'marie@example.fr',
      code: FakeAuthRepository.testCode,
    );
    await tester.pump(const Duration(milliseconds: 1));
    await login;
    await tester.pumpAndSettle();

    expect(find.text('marie@example.fr'), findsOneWidget);
    expect(find.text('Workshop buyer'), findsOneWidget);
    expect(find.text('Sign in / Register'), findsNothing);

    expect(find.text('Manage profile'), findsOneWidget);
    expect(find.text('Business management'), findsNothing);
    expect(find.text('Workshop information'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Log out'),
      250,
      scrollable: _pageScrollable,
    );
    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.text('Log out').last);
    await tester.pumpAndSettle();

    expect(repository.currentUser.value, isNull);
  });

  // Every entry of the workshop Account tab opens a page with content.
  for (final (entry, expected) in [
    ('To pay', 'No orders waiting for payment.'),
    ('To ship', 'No orders waiting to be shipped.'),
    ('Shipped', 'No orders on their way right now.'),
    ('To review', 'No orders waiting for your review.'),
    ('Returns', 'You have no returns.'),
    ('View All', 'You haven’t placed any orders yet. They’ll appear here.'),
    (
      'Invoices',
      'No invoices yet. They’ll appear here after your first order.',
    ),
    (
      'Quick reorder',
      'Parts you’ve bought before will appear here, so you can order them again in one tap.',
    ),
    (
      'Saved vehicles',
      'No saved vehicles yet. Saved vehicles make it faster to find parts that fit.',
    ),
    ('Saved parts', 'No saved parts yet. Parts you save will appear here.'),
    ('Manage profile > Workshop information', 'Garage Martin'),
    ('Manage profile > Representative details', '+33 6 12 34 56 78'),
    ('Manage profile > Business registration & VAT', 'FR44732829320'),
    ('Manage profile > Billing & delivery addresses', '5 avenue Foch'),
    ('Notification preferences', 'Offers and news'),
    ('Privacy & security', 'How you log in'),
    ('Help & support', 'How do I log in?'),
    ('Manage profile', 'Business details'),
  ]) {
    testWidgets('Account: "$entry" opens its page', (tester) async {
      SharedPreferences.setMockInitialValues({});
      // Tall enough that every section is on screen without scrolling.
      tester.view.physicalSize = const Size(430, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _buildHome(
          repository: _SignedInRepository('WORKSHOP'),
          home: const AccountScreen(),
        ),
      );
      await tester.pumpAndSettle();

      for (final label in entry.split(' > ')) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      expect(find.text(expected), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (entry, expected) in [
    ('Help & support', 'How do I log in?'),
    (
      'Terms of Service',
      'This document is being prepared and will be published here before Thriio launches.',
    ),
    (
      'Privacy Policy',
      'This document is being prepared and will be published here before Thriio launches.',
    ),
    ('About Thriio', 'About Thriio'),
  ]) {
    testWidgets('Guest account: "$entry" opens its page', (tester) async {
      tester.view.physicalSize = const Size(430, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_buildHome(home: const AccountScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text(entry));
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
      expect(find.text(expected), findsWidgets);
    });
  }

  testWidgets('Saving workshop information sends the new name', (tester) async {
    await _setPhoneSize(tester);
    final repository = _SignedInRepository('WORKSHOP');

    await tester.pumpWidget(
      _buildHome(repository: repository, home: const AccountScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Manage profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Workshop information'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Garage Dupont');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(repository.workshopUpdates.single.toJson(), {
      'workshopName': 'Garage Dupont',
    });
    // Back on the Manage profile menu.
    expect(find.text('Business details'), findsOneWidget);
  });

  testWidgets('Saving registration details sends the number and VAT', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    final repository = _SignedInRepository('WORKSHOP');

    await tester.pumpWidget(
      _buildHome(repository: repository, home: const AccountScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Manage profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Business registration & VAT'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);

    // A short SIRET is stopped before anything is sent.
    await tester.enterText(fields.first, '123');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(repository.workshopUpdates, isEmpty);

    await tester.enterText(fields.first, '12345678901234');
    await tester.enterText(fields.last, 'fr12345678901');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(repository.workshopUpdates.single.toJson(), {
      'companyNumber': '12345678901234',
      'vatNumber': 'FR12345678901',
    });
  });

  testWidgets('Workshop account fits: small phone, French, large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _buildHome(
        locale: const Locale('fr'),
        textScale: 1.4,
        repository: _SignedInRepository('WORKSHOP'),
        home: const AccountScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('Guest account fits on a small phone, French, large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _buildHome(
        locale: const Locale('fr'),
        textScale: 1.4,
        home: const AccountScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('Header fits on a small 320px phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildHome(locale: const Locale('fr')));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('Home has no layout overflow in French', (tester) async {
    await _setPhoneSize(tester);

    await tester.pumpWidget(_buildHome(locale: const Locale('fr')));
    await tester.pump();

    expect(find.text('Sélectionnez votre véhicule'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home has no layout overflow with large text', (tester) async {
    await _setPhoneSize(tester);

    await tester.pumpWidget(_buildHome(textScale: 1.5));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Request a Part'),
      300,
      scrollable: _pageScrollable,
    );

    expect(tester.takeException(), isNull);
  });
}
