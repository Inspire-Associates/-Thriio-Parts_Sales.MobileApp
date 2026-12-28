import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thriio/app/router/app_routes.dart';
import 'package:thriio/core/localization/app_language_controller.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/orders/domain/order.dart';
import 'package:thriio/features/common/account/presentation/screens/details/edit_profile_screen.dart';
import 'package:thriio/features/common/account/presentation/widgets/editable_photo.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/domain/repositories/auth_repository.dart';
import 'package:thriio/features/common/auth/domain/entities/auth_user.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/common/auth/presentation/screens/login_screen.dart';
import 'package:thriio/features/seller/dashboard/data/seller_dashboard_repository.dart';
import 'package:thriio/features/seller/dashboard/domain/seller_dashboard.dart';
import 'package:thriio/features/seller/dashboard/presentation/providers/seller_dashboard_providers.dart';
import 'package:thriio/features/seller/dashboard/presentation/screens/seller_dashboard_screen.dart';
import 'package:thriio/features/seller/dashboard/presentation/widgets/dashboard_widgets.dart';
import 'package:thriio/features/seller/dashboard/presentation/widgets/sales_chart.dart';
import 'package:thriio/features/seller/navigation/seller_navigation_shell.dart';
import 'package:thriio/features/seller/registration/domain/seller_application.dart';
import 'package:thriio/features/seller/registration/presentation/widgets/seller_ui.dart';
import 'package:thriio/l10n/app_localizations.dart';
import 'package:thriio/shared/widgets/localization/language_selector.dart';

/// A signed-in seller; logs in with a password like any account.
class _SellerAuth extends FakeAuthRepository {
  _SellerAuth({bool signedIn = true, bool verified = true})
    : _user = AuthUser(
        email: email,
        fullName: 'Claire Martin',
        role: 'SELLER',
        sellerVerified: verified,
      ),
      super(delay: Duration.zero) {
    passwords[email] = password;
    if (signedIn) _seller.value = _user;
  }

  static const String email = 'claire@garage-martin.fr';
  static const String password = 'Garage#2026';

  final ValueNotifier<AuthUser?> _seller = ValueNotifier(null);

  final AuthUser _user;

  @override
  ValueListenable<AuthUser?> get currentUser => _seller;

  @override
  Future<void> restoreSession() async {}

  @override
  Future<void> loginWithPassword({
    required String email,
    required String password,
  }) async {
    await super.loginWithPassword(email: email, password: password);
    _seller.value = _user;
  }

  @override
  Future<void> logout() async {
    await super.logout();
    _seller.value = null;
  }
}

/// The sample, or [data], and the periods asked for.
class _Dashboards implements SellerDashboardRepository {
  _Dashboards({this.data, this.failures = 0});

  final SellerDashboard? data;
  int failures;
  final List<DashboardPeriod> periods = [];

  @override
  Future<SellerDashboard> fetch(DashboardPeriod period) async {
    periods.add(period);
    if (failures > 0) {
      failures--;
      throw Exception('offline');
    }
    return data ??
        await FakeSellerDashboardRepository(today: DateTime(2026, 12, 23))
            .fetch(period);
  }
}

SellerDashboard _withData({
  SellerStatus status = SellerStatus.verified,
  List<DashboardOrder> orders = const [],
  int salesCents = 0,
}) => SellerDashboard(
  businessName: 'Garage Martin',
  status: status,
  todaySalesCents: salesCents,
  yesterdaySalesCents: 0,
  totalOrders: 0,
  ordersToShip: 0,
  listings: const ListingCounts(published: 0, reserved: 0, sold: 0, drafts: 0),
  sales: SalesSummary(
    period: DashboardPeriod.sevenDays,
    totalCents: salesCents,
    previousTotalCents: 0,
    buckets: [
      for (var day = 17; day <= 23; day++)
        SalesBucket(
          start: DateTime(2026, 12, day),
          end: DateTime(2026, 12, day),
          amountCents: day == 23 ? salesCents : 0,
        ),
    ],
  ),
  week: WeekSummary(totalCents: salesCents, previousTotalCents: 0),
  recentOrders: orders,
);

Widget _page(String label) => Scaffold(body: Center(child: Text(label)));

/// The seller tabs, with the dashboard first; the other screens are labels.
Widget _app(
  WidgetTester tester, {
  required _Dashboards dashboards,
  FakeAuthRepository? auth,
  Locale locale = const Locale('en'),
  double textScale = 1,
  String initialLocation = AppRoutes.sellerDashboard,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            SellerNavigationShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sellerDashboard,
                builder: (_, _) => const SellerDashboardScreen(),
              ),
            ],
          ),
          for (final (path, label) in [
            (AppRoutes.sellerListings, 'Listings tab'),
            (AppRoutes.sellerOrders, 'Orders tab'),
            (AppRoutes.sellerAccount, 'Account tab'),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => _page(label))],
            ),
        ],
      ),
      for (final (path, label) in [
        (AppRoutes.buyerHome, 'Buyer home'),
        (AppRoutes.sellerNewListing, 'New listing page'),
        (AppRoutes.sellerCapturePhotos, 'Camera page'),
        (AppRoutes.sellerPayouts, 'Payouts page'),
        (AppRoutes.sellerStatus, 'Status page'),
        (AppRoutes.sellerVerification, 'Verification page'),
        (AppRoutes.notifications, 'Notifications page'),
      ])
        GoRoute(path: path, builder: (_, _) => _page(label)),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: () => context.push('/login'),
            child: const Text('Open login'),
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);

  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth ?? _SellerAuth()),
      sellerDashboardRepositoryProvider.overrideWithValue(dashboards),
    ],
    child: MaterialApp.router(
      theme: AppTheme.light,
      locale: locale,
      routerConfig: router,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
    ),
  );
}

/// Tall enough for the whole dashboard to be built at once.
void _setSize(WidgetTester tester, [Size size = const Size(390, 3400)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('SellerDashboard.fromJson', () {
    test('reads the API answer', () {
      final dashboard = SellerDashboard.fromJson({
        'seller': {
          'businessName': 'Garage Martin',
          'status': 'UNDER_REVIEW',
          'rating': {'average': 4.7, 'count': 3},
        },
        'currency': 'EUR',
        'today': {'salesCents': 3500, 'yesterdaySalesCents': 4000},
        'orders': {'total': 9, 'toShip': 2},
        'listings': {'published': 12, 'reserved': 1, 'sold': 5, 'drafts': 3},
        'sales': {
          'period': '4w',
          'totalCents': 300,
          'previousTotalCents': 0,
          'buckets': [
            {'start': '2026-11-26', 'end': '2026-12-02', 'amountCents': 100},
          ],
        },
        'week': {'totalCents': 200, 'previousTotalCents': 50},
        'recentOrders': [
          {
            'id': 'o1',
            'orderNumber': 'TH-000042',
            'status': 'CONFIRMED',
            'totalCents': 18900,
            'buyerName': 'K. Perera',
            'firstItem': {'name': 'Alternateur', 'vehicle': 'Toyota Corolla'},
            'itemCount': 3,
            'coverPhotoUrl': '/media/listings/a.webp',
          },
        ],
        'topCategory': {
          'slug': 'alternators',
          'nameEn': 'Alternators',
          'nameFr': 'Alternateurs',
          'imageSlug': 'electrical',
          'sold': 2,
        },
      });

      expect(dashboard.status, SellerStatus.underReview);
      expect(dashboard.rating?.average, 4.7);
      expect(dashboard.todayChange, closeTo(-12.5, 0.01));
      expect(dashboard.ordersToShip, 2);
      expect(dashboard.listings.published, 12);
      expect(dashboard.sales.period, DashboardPeriod.fourWeeks);
      expect(dashboard.sales.change, isNull); // nothing before
      expect(dashboard.sales.buckets.single.end, DateTime(2026, 12, 2));
      expect(dashboard.week.change, 300);
      final order = dashboard.recentOrders.single;
      expect(order.status, OrderStatus.confirmed);
      expect(order.itemName, 'Alternateur');
      expect(order.imageUrl, '/media/listings/a.webp');
      expect(dashboard.topCategory?.name('fr'), 'Alternateurs');
      expect(dashboard.topCategory?.imageSlug, 'electrical');
      expect(dashboard.isSample, isFalse);
    });

    test('a seller without reviews, orders or sales', () {
      final dashboard = SellerDashboard.fromJson({
        'seller': {'businessName': 'Garage Martin', 'status': 'DRAFT'},
      });
      expect(dashboard.rating, isNull);
      expect(dashboard.recentOrders, isEmpty);
      expect(dashboard.topCategory, isNull);
      expect(dashboard.todayChange, isNull);
    });
  });

  group('Figures', () {
    test('the chart tops out at a round amount', () {
      expect(niceChartTop(184900), 200000); // €1,849 -> €2,000
      expect(niceChartTop(835600), 1000000); // €8,356 -> €10,000
      expect(niceChartTop(0), 50000);
    });

    test('changes and money in both languages', () {
      expect(formatChange(12.01, 'en'), '+12%');
      expect(formatChange(-18, 'en'), '−18%');
      expect(formatChange(16.75, 'fr'), '+16,8 %');
      expect(formatMoney(124900, 'en'), '€1,249.00');
      // French separates with narrow no-break spaces.
      expect(
        formatMoney(124900, 'fr').replaceAll(RegExp(r'[\u00A0\u202F]'), ' '),
        '1 249,00 €',
      );
    });

    test('verified sellers start on their dashboard, everyone else on the marketplace', () {
      const verified = AuthUser(
        email: 'seller@example.fr',
        role: 'SELLER',
        sellerVerified: true,
      );
      const unverified = AuthUser(email: 'seller@example.fr', role: 'SELLER');
      const customer = AuthUser(email: 'marie@example.fr', role: 'CUSTOMER');

      expect(AppRoutes.homeFor(verified), AppRoutes.sellerDashboard);
      expect(AppRoutes.homeFor(unverified), AppRoutes.buyerHome);
      expect(AppRoutes.homeFor(customer), AppRoutes.buyerHome);
      expect(AppRoutes.homeFor(null), AppRoutes.buyerHome);
    });
  });

  group('Dashboard', () {
    testWidgets('shows sales, listings, orders, actions and the week', (
      tester,
    ) async {
      _setSize(tester);
      await tester.pumpWidget(_app(tester, dashboards: _Dashboards()));
      await tester.pumpAndSettle();

      // The business, verified, and a note that the figures are made up.
      expect(find.text('Garage Martin'), findsOneWidget);
      expect(find.text('Verified seller'), findsOneWidget);
      // As in the design: the parts picture fills the right side, top to
      // bottom, and the business card takes about the left half.
      final hero = find.image(const AssetImage(SellerAssets.dashboardHero));
      expect(hero, findsOneWidget);
      final card = find
          .ancestor(
            of: find.text('Garage Martin'),
            matching: find.byType(InkWell),
          )
          .first;
      final picture = tester.getRect(hero);
      expect(tester.getRect(card).width, lessThan(390 * 0.6));
      expect(picture.top, lessThan(tester.getRect(card).top));
      expect(picture.bottom, greaterThan(tester.getRect(card).bottom));
      expect(picture.right, greaterThan(tester.getRect(card).right + 100));
      expect(find.textContaining('Sample figures'), findsOneWidget);
      expect(find.text('See verification'), findsNothing);

      // Today against yesterday.
      expect(find.text("Today's sales"), findsOneWidget);
      expect(find.text('€1,249.00'), findsOneWidget);
      expect(find.text('+12%'), findsOneWidget);
      expect(find.text('86'), findsOneWidget);

      // 7 days of sales against the 7 before.
      expect(find.text('Sales summary'), findsOneWidget);
      expect(find.text('€8,356.00'), findsOneWidget);
      expect(find.text('+16.7% vs. previous 7 days'), findsOneWidget);
      expect(find.byType(SalesChart), findsOneWidget);

      // Listings by status: one part each, so no stock counts.
      expect(find.text('Listings overview'), findsOneWidget);
      for (final label in ['On sale', 'Reserved', 'Sold', 'Drafts']) {
        expect(find.text(label), findsOneWidget);
      }

      // The latest orders, the paid one waiting to be shipped.
      expect(find.text('#TH-010492'), findsOneWidget);
      expect(find.text('Filtre à huile (Toyota Corolla)'), findsOneWidget);
      expect(find.text('C. Moreau'), findsOneWidget);
      expect(find.text('To ship'), findsNWidgets(2)); // figure and order
      expect(find.text('Shipped'), findsOneWidget);
      expect(find.text('Delivered'), findsOneWidget);

      expect(find.text('Add a part'), findsOneWidget);
      expect(find.text('Payouts'), findsOneWidget);
      expect(find.text('Oil filters'), findsOneWidget);
      expect(find.text('24 parts sold in 7 days'), findsOneWidget);
      expect(find.text("This week's performance"), findsOneWidget);

      // No AI features: there is no model behind them.
      expect(find.textContaining('AI'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('section links sit at the far end of their heading', (
      tester,
    ) async {
      _setSize(tester);
      await tester.pumpWidget(_app(tester, dashboards: _Dashboards()));
      await tester.pumpAndSettle();

      for (final (title, end) in [
        ('Listings overview', find.text('View listings')),
        ('Sales summary', find.text('Last 7 days')),
      ]) {
        final heading = find.ancestor(
          of: find.text(title),
          matching: find.byType(SectionHeading),
        );
        final right = tester.getTopRight(heading).dx;
        // The title on the left, the link or menu against the right edge.
        expect(
          tester.getTopLeft(find.text(title)).dx,
          tester.getTopLeft(heading).dx,
        );
        expect(tester.getTopRight(end).dx, greaterThan(right - 48));
      }
    });

    testWidgets('a seller changes the profile photo from Edit profile', (
      tester,
    ) async {
      _setSize(tester, const Size(390, 900));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(_SellerAuth())],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            home: const EditProfileScreen(showPhoto: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final photo = find.byType(EditablePhoto);
      expect(photo, findsOneWidget);
      expect(tester.widget<EditablePhoto>(photo).kind, AccountImage.avatar);
      // Above the name field.
      expect(
        tester.getBottomLeft(photo).dy,
        lessThan(tester.getTopLeft(find.byType(TextFormField).first).dy),
      );
    });

    testWidgets('the period menu shows 4 weeks', (tester) async {
      _setSize(tester);
      final dashboards = _Dashboards();
      await tester.pumpWidget(_app(tester, dashboards: dashboards));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Last 7 days'));
      await _tap(tester, find.text('Last 4 weeks').last);

      expect(dashboards.periods, [
        DashboardPeriod.sevenDays,
        DashboardPeriod.fourWeeks,
      ]);
      expect(find.textContaining('vs. previous 4 weeks'), findsOneWidget);
      expect(find.text('€28,710.00'), findsOneWidget);
    });

    testWidgets('the top bar changes the language', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final language = AppLanguageController.instance;
      await language.changeLanguage('en');
      addTearDown(() => language.changeLanguage('fr'));

      _setSize(tester);
      await tester.pumpWidget(_app(tester, dashboards: _Dashboards()));
      await tester.pumpAndSettle();

      final selector = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(LanguageSelector),
      );
      expect(selector, findsOneWidget);
      expect(
        find.descendant(of: selector, matching: find.text('EN')),
        findsOneWidget,
      );

      await _tap(tester, selector);
      await _tap(tester, find.text('Français'));

      expect(language.languageCode, 'fr');
      expect(
        find.descendant(of: selector, matching: find.text('FR')),
        findsOneWidget,
      );
    });

    testWidgets('links open the seller tabs and pages', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(_app(tester, dashboards: _Dashboards()));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Add a part'));
      expect(find.text('New listing page'), findsOneWidget);

      GoRouter.of(tester.element(find.text('New listing page'))).pop();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('View listings'));
      expect(find.text('Listings tab'), findsOneWidget);

      // The bottom bar goes back to the dashboard.
      await _tap(tester, find.text('Dashboard'));
      await _tap(tester, find.text('View all orders'));
      expect(find.text('Orders tab'), findsOneWidget);
    });

    testWidgets('a seller in review sees why parts are not on sale yet', (
      tester,
    ) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(
          tester,
          dashboards: _Dashboards(
            data: _withData(status: SellerStatus.underReview),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verification in progress'), findsOneWidget);
      expect(find.textContaining('once Thriio has verified'), findsOneWidget);
      expect(find.textContaining('Sample figures'), findsNothing);

      await _tap(tester, find.text('See verification'));
      expect(find.text('Status page'), findsOneWidget);
    });

    testWidgets('an unfinished application opens the documents step', (
      tester,
    ) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(
          tester,
          dashboards: _Dashboards(data: _withData(status: SellerStatus.draft)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verification to finish'), findsOneWidget);
      await _tap(tester, find.text('Garage Martin'));
      expect(find.text('Verification page'), findsOneWidget);
    });

    testWidgets('a new seller: no orders, no sales, nothing to compare', (
      tester,
    ) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(tester, dashboards: _Dashboards(data: _withData())),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('No orders yet'), findsOneWidget);
      expect(find.text('View all orders'), findsNothing);
      expect(find.text('No sales this week yet.'), findsOneWidget);
      expect(find.text('Not enough sales yet to compare.'), findsOneWidget);
      expect(find.textContaining('vs. previous'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a failed load can be tried again', (tester) async {
      _setSize(tester);
      final dashboards = _Dashboards(failures: 1);
      await tester.pumpWidget(_app(tester, dashboards: dashboards));
      await tester.pumpAndSettle();

      expect(find.text("Your dashboard couldn't be loaded."), findsOneWidget);
      await _tap(tester, find.text('Try again'));

      expect(find.text('Garage Martin'), findsOneWidget);
      expect(dashboards.periods, hasLength(2));
    });

    for (final (width, locale, scale) in [
      (320.0, const Locale('fr'), 1.3),
      (390.0, const Locale('en'), 1.0),
      (800.0, const Locale('fr'), 1.0),
    ]) {
      testWidgets('no overflow at $width px, ${locale.languageCode}, '
          'text x$scale', (tester) async {
        _setSize(tester, Size(width, 4200));
        await tester.pumpWidget(
          _app(
            tester,
            dashboards: _Dashboards(),
            locale: locale,
            textScale: scale,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Garage Martin'), findsOneWidget);
      });
    }
  });

  group('Seller tabs', () {
    testWidgets('logging out leaves them for the marketplace', (tester) async {
      _setSize(tester, const Size(390, 844));
      final auth = _SellerAuth();
      await tester.pumpWidget(
        _app(tester, dashboards: _Dashboards(), auth: auth),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SellerDashboardScreen), findsOneWidget);

      await auth.logout();
      await tester.pumpAndSettle();

      expect(find.text('Buyer home'), findsOneWidget);
    });

    testWidgets('the bar switches between them', (tester) async {
      _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_app(tester, dashboards: _Dashboards()));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Listings'));
      expect(find.text('Listings tab'), findsOneWidget);
      await _tap(tester, find.text('Account'));
      expect(find.text('Account tab'), findsOneWidget);
    });

    testWidgets('the middle of the bar adds a part', (tester) async {
      _setSize(tester, const Size(320, 700));
      await tester.pumpWidget(_app(tester, dashboards: _Dashboards()));
      await tester.pumpAndSettle();

      final bar = find.byType(SellerBottomNavigation);
      final add = find.descendant(of: bar, matching: find.text('Add part'));
      final listings = find.descendant(
        of: bar,
        matching: find.text('Listings'),
      );
      final orders = find.descendant(of: bar, matching: find.text('Orders'));
      // Between Listings and Orders.
      expect(
        tester.getCenter(add).dx,
        greaterThan(tester.getCenter(listings).dx),
      );
      expect(tester.getCenter(add).dx, lessThan(tester.getCenter(orders).dx));
      expect(tester.getCenter(add).dx, closeTo(160, 1));

      await _tap(tester, add);
      expect(find.text('Camera page'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a seller who logs in starts on the dashboard', (tester) async {
      _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _app(
          tester,
          dashboards: _Dashboards(),
          auth: _SellerAuth(signedIn: false),
          initialLocation: '/',
        ),
      );
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Open login'));
      await tester.enterText(find.byType(TextFormField), _SellerAuth.email);
      await _tap(tester, find.text('Continue'));
      await tester.enterText(find.byType(TextFormField), _SellerAuth.password);
      await _tap(tester, find.text('Log In'));

      // Not back to the page that opened the login.
      expect(find.byType(SellerDashboardScreen), findsOneWidget);
      expect(find.text('Open login'), findsNothing);
    });

    testWidgets(
      'an unverified seller who logs in is not sent to the dashboard',
      (tester) async {
        _setSize(tester, const Size(390, 844));
        await tester.pumpWidget(
          _app(
            tester,
            dashboards: _Dashboards(),
            auth: _SellerAuth(signedIn: false, verified: false),
            initialLocation: '/',
          ),
        );
        await tester.pumpAndSettle();

        await _tap(tester, find.text('Open login'));
        await tester.enterText(find.byType(TextFormField), _SellerAuth.email);
        await _tap(tester, find.text('Continue'));
        await tester.enterText(
          find.byType(TextFormField),
          _SellerAuth.password,
        );
        await _tap(tester, find.text('Log In'));

        // Waiting for the seller's status: no seller screens until the admin verifies.
        expect(find.byType(SellerDashboardScreen), findsNothing);
      },
    );
  });
}
