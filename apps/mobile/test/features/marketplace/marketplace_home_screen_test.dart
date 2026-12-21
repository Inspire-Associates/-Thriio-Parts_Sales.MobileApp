import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:thriio/app/router/app_routes.dart';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thriio/features/common/auth/domain/entities/account_details.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/navigation/buyer_navigation_shell.dart';
import 'package:thriio/features/common/auth/domain/entities/auth_user.dart';
import 'package:thriio/core/storage/device_store.dart';
import 'package:thriio/features/buyer/cart/application/cart_controller.dart';
import 'package:thriio/features/buyer/saved_parts/application/saved_parts_controller.dart';
import 'package:thriio/features/marketplace/home/data/home_sample_data.dart';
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
    phone: '+33 6 98 76 54 32',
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
  DeviceStore? store,
}) {
  return ProviderScope(
    overrides: [
      deviceStoreProvider.overrideWithValue(store ?? MemoryDeviceStore()),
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

  for (final (role, expected) in [
    (
      'SELLER',
      'Seller accounts can’t buy parts. Use a personal or workshop account.',
    ),
    ('CUSTOMER', 'Alternator (Valeo) added to cart'),
    ('WORKSHOP', 'Alternator (Valeo) added to cart'),
  ]) {
    testWidgets('Add to cart as $role', (tester) async {
      await _setPhoneSize(tester);

      await tester.pumpWidget(
        _buildHome(repository: _SignedInRepository(role)),
      );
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
      await tester.pumpAndSettle();

      expect(find.text(expected), findsOneWidget);
    });
  }

  /// Home in a router with stand-in cart and saved-parts pages.
  Future<ProviderContainer> pumpRoutedHome(
    WidgetTester tester,
    DeviceStore store,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const MarketplaceHomeScreen(),
        ),
        GoRoute(
          path: AppRoutes.cart,
          builder: (context, state) => const Text('Cart page'),
        ),
        GoRoute(
          path: AppRoutes.savedParts,
          builder: (context, state) => const Text('Saved parts page'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [deviceStoreProvider.overrideWithValue(store)],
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
    await tester.pump();

    return ProviderScope.containerOf(
      tester.element(find.byType(MarketplaceHomeScreen)),
    );
  }

  /// The [tooltip] or [icon] button inside the Alternator card.
  Future<void> tapInAlternatorCard(
    WidgetTester tester, {
    IconData? icon,
    String? tooltip,
  }) async {
    await tester.scrollUntilVisible(
      find.text('Alternator (Valeo)'),
      300,
      scrollable: _pageScrollable,
    );
    final button = find.descendant(
      of: find.ancestor(
        of: find.text('Alternator (Valeo)'),
        matching: find.byType(ProductCard),
      ),
      matching: tooltip != null ? find.byTooltip(tooltip) : find.byIcon(icon!),
    );
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('Guest add to cart stays on Home, is kept, opens the cart', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    final store = MemoryDeviceStore();
    final container = await pumpRoutedHome(tester, store);

    await tapInAlternatorCard(tester, icon: Icons.shopping_cart_outlined);

    expect(find.byType(MarketplaceHomeScreen), findsOneWidget);
    expect(find.text('Alternator (Valeo) added to cart'), findsOneWidget);
    expect(container.read(cartItemCountProvider), 1);
    expect(find.byTooltip('Cart, 1 item'), findsOneWidget);
    expect(store.values[CartController.storageKey], isNotEmpty);

    await tester.tap(find.text('View cart'));
    await tester.pumpAndSettle();
    expect(find.text('Cart page'), findsOneWidget);
  });

  testWidgets('The heart saves the part; "View" opens saved parts', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    final store = MemoryDeviceStore();
    final container = await pumpRoutedHome(tester, store);

    await tapInAlternatorCard(tester, tooltip: 'Add to favourites');

    expect(find.text('Alternator (Valeo) saved to favourites'), findsOneWidget);
    expect(container.read(savedPartsProvider), hasLength(1));
    expect(store.values[SavedPartsController.storageKey], hasLength(1));

    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.text('Saved parts page'), findsOneWidget);
  });

  testWidgets('The saved message goes away after 5 seconds', (tester) async {
    await _setPhoneSize(tester);
    await pumpRoutedHome(tester, MemoryDeviceStore());

    await tapInAlternatorCard(tester, tooltip: 'Add to favourites');
    const message = 'Alternator (Valeo) saved to favourites';
    expect(find.text(message), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(find.text(message), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);
  });

  testWidgets('Cart and saved parts come back after the app restarts', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    final partId = HomeSampleData.featuredParts.first.id;
    final store = MemoryDeviceStore({
      CartController.storageKey: {partId: 3},
      SavedPartsController.storageKey: [partId],
    });

    final container = await pumpRoutedHome(tester, store);
    await tester.pump();

    expect(container.read(cartProvider), {partId: 3});
    expect(container.read(savedPartsProvider), [partId]);
    expect(find.byTooltip('Cart, 3 items'), findsOneWidget);
  });

  testWidgets('Signing in keeps the cart; logging out empties it', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    final repository = _SignedInRepository('CUSTOMER');
    await repository.logout();
    final store = MemoryDeviceStore();

    await tester.pumpWidget(_buildHome(repository: repository, store: store));
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MarketplaceHomeScreen)),
    );
    container.read(cartProvider.notifier).add('p-1001');
    container.read(savedPartsProvider.notifier).toggle('p-1001');

    repository._user.value = const AuthUser(email: 'test@example.fr');
    await tester.pump();
    expect(container.read(cartProvider), {'p-1001': 1});
    expect(container.read(savedPartsProvider), ['p-1001']);

    await repository.logout();
    await tester.pump();
    expect(container.read(cartProvider), isEmpty);
    expect(container.read(savedPartsProvider), isEmpty);
    expect(store.values, isEmpty);
  });

  for (final (role, hasCart) in [
    // Guests keep a cart on the phone; sellers don't buy.
    (null, true),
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

    // Five tabs: categories are reached from Home, not from the bar.
    expect(find.text('Categories'), findsNothing);
    for (final tab in ['Home', 'Search', 'Requests', 'Orders', 'Account']) {
      expect(find.text(tab), findsOneWidget, reason: tab);
    }

    await tester.pumpWidget(
      _buildHome(home: nav(BuyerBottomNavigation.accountIndex)),
    );
    await tester.pumpAndSettle();
    expect(find.text(prompt), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Log In'), findsOneWidget);

    final repository = _SignedInRepository('WORKSHOP');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _buildHome(
        repository: repository,
        home: nav(BuyerBottomNavigation.accountIndex),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(prompt), findsNothing);
    // This account has no password: the same strip offers to add one.
    expect(find.text('Add a password to log in faster'), findsOneWidget);
    expect(find.text('Add password'), findsOneWidget);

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
    // Orders are only for logged-in accounts; saved parts and the cart
    // are kept on the phone for guests too.
    expect(find.text('My orders'), findsNothing);
    expect(find.text('Saved parts'), findsOneWidget);
    expect(find.text('Shopping Cart'), findsOneWidget);
    expect(find.text('Part requests'), findsNothing);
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

  for (final withPassword in [false, true]) {
    testWidgets(
      'No password: tag and logout warning (password: $withPassword)',
      (tester) async {
        await _setPhoneSize(tester);
        final repository = FakeAuthRepository(delay: Duration.zero);
        if (withPassword) repository.passwords['marie@example.fr'] = 'Ab#12345';

        await tester.pumpWidget(
          _buildHome(repository: repository, home: const AccountScreen()),
        );
        final login = repository.verifyEmailCode(
          email: 'marie@example.fr',
          code: FakeAuthRepository.testCode,
        );
        await tester.pump(const Duration(milliseconds: 1));
        await login;
        await tester.pumpAndSettle();

        // The tag in the profile card.
        expect(
          find.text('Add your password'),
          withPassword ? findsNothing : findsOneWidget,
        );

        await tester.scrollUntilVisible(
          find.text('Log out'),
          250,
          scrollable: _pageScrollable,
        );
        await tester.ensureVisible(find.text('Log out'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();

        const warning = "You haven't added a password yet.";
        if (withPassword) {
          expect(find.textContaining(warning), findsNothing);
          expect(find.text('Add password'), findsNothing);
          return;
        }

        expect(find.textContaining(warning), findsOneWidget);
        await tester.tap(find.text('Add password'));
        await tester.pumpAndSettle();

        // Still signed in, on Create password.
        expect(find.text('Create New Password'), findsWidgets);
        expect(repository.currentUser.value, isNotNull);
      },
    );
  }

  testWidgets('The "Add your password" tag opens Create password', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    final repository = FakeAuthRepository(delay: Duration.zero);
    await tester.pumpWidget(
      _buildHome(repository: repository, home: const AccountScreen()),
    );
    final login = repository.verifyEmailCode(
      email: 'marie@example.fr',
      code: FakeAuthRepository.testCode,
    );
    await tester.pump(const Duration(milliseconds: 1));
    await login;
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add your password'));
    await tester.pumpAndSettle();
    expect(find.text('Create New Password'), findsWidgets);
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
    ('Manage profile > Representative details', '6 98 76 54 32'),
    ('Manage profile > Business registration & VAT', 'FR44732829320'),
    // An address saved as one line is split: number 5, street.
    ('Manage profile > Billing & delivery addresses', 'avenue Foch'),
    ('Manage profile > Create password', 'Create New Password'),
    ('Manage profile > Forgot password', 'Forgot Password?'),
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
    ('Terms of Service', '1. Who we are'),
    ('Privacy Policy', '1. Data controller'),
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

  testWidgets('SIRET and VAT are shown but cannot be changed', (tester) async {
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

    expect(find.text('73282932000074'), findsOneWidget);
    expect(find.text('FR44732829320'), findsOneWidget);
    final fields = tester.widgetList<TextField>(find.byType(TextField));
    expect(fields, hasLength(2));
    expect(fields.every((field) => field.enabled == false), isTrue);
    expect(find.byIcon(Icons.lock_outline_rounded), findsNWidgets(2));
    expect(find.text('Save changes'), findsNothing);
    expect(find.textContaining("can't be changed"), findsOneWidget);
    expect(repository.workshopUpdates, isEmpty);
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
