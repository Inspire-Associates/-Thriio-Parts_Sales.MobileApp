import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/marketplace/home/presentation/screens/marketplace_home_screen.dart';
import 'package:thriio/l10n/app_localizations.dart';
import 'package:thriio/shared/widgets/cards/product_card.dart';

Widget _buildHome({Locale locale = const Locale('en'), double textScale = 1}) {
  return ProviderScope(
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
      home: const MarketplaceHomeScreen(),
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

  testWidgets(
    'Header shows language, notifications and profile; no menu or cart',
    (tester) async {
      await _setPhoneSize(tester);

      await tester.pumpWidget(_buildHome());
      await tester.pump();

      expect(find.byIcon(Icons.menu_rounded), findsNothing);
      expect(find.byTooltip('Cart'), findsNothing);

      final language = tester.getCenter(find.byIcon(Icons.language_rounded));
      final notifications = tester.getCenter(
        find.byIcon(Icons.notifications_none_rounded),
      );
      final profile = tester.getCenter(
        find.byIcon(Icons.person_outline_rounded),
      );

      expect(language.dx, lessThan(notifications.dx));
      expect(notifications.dx, lessThan(profile.dx));
    },
  );

  testWidgets('Profile icon opens the login and register popup', (
    tester,
  ) async {
    await _setPhoneSize(tester);

    await tester.pumpWidget(_buildHome());
    await tester.pump();

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Log in or create an account'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    // Business options are on the second step, not the first.
    expect(find.text('Register your workshop'), findsNothing);
    expect(find.text('Sell automotive parts'), findsNothing);

    // Popup opens under the profile icon.
    final iconBottom = tester
        .getBottomLeft(find.byIcon(Icons.person_outline_rounded))
        .dy;
    expect(
      tester.getTopLeft(find.text('Log in or create an account')).dy,
      greaterThan(iconBottom),
    );

    // Create Account shows the account-type step.
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Log In'), findsNothing);
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('Register your workshop'), findsOneWidget);
    expect(find.text('Sell automotive parts'), findsOneWidget);

    // Back returns to the first step.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Register your workshop'), findsNothing);

    // Tapping outside closes it.
    await tester.tapAt(const Offset(20, 700));
    await tester.pumpAndSettle();
    expect(find.text('Log in or create an account'), findsNothing);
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
