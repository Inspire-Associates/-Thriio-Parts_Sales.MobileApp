import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thriio/app/router/app_routes.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/marketplace/categories/data/part_categories.dart';
import 'package:thriio/features/marketplace/categories/presentation/screens/categories_screen.dart';
import 'package:thriio/features/marketplace/home/data/home_sample_data.dart';
import 'package:thriio/l10n/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: AppRoutes.categories,
    routes: [
      GoRoute(
        path: AppRoutes.buyerHome,
        builder: (_, _) => const Scaffold(body: Text('home')),
      ),
      GoRoute(
        path: AppRoutes.categories,
        builder: (_, _) => const CategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.buyerSearch,
        builder: (_, _) => const Scaffold(body: Text('search')),
      ),
      GoRoute(
        path: AppRoutes.categoryParts,
        builder: (_, state) =>
            Scaffold(body: Text('parts:${state.pathParameters['categoryId']}')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(delay: Duration.zero),
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: locale,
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
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('Every category has its picture; Home shows the 7 most bought', () {
    for (final category in PartCategories.all) {
      expect(File(category.image).existsSync(), isTrue, reason: category.id);
    }
    expect(
      File('assets/images/categories/categories_hero.png').existsSync(),
      isTrue,
    );
    expect(
      [for (final c in HomeSampleData.categories) c.id],
      [
        'filters',
        'oils_fluids',
        'electrical',
        'engine_parts',
        'suspension',
        'lighting',
        'body_parts',
        'more',
      ],
    );
  });

  testWidgets('Every category with its count, then "All Categories"', (
    tester,
  ) async {
    await _pump(tester, size: const Size(390, 3000));

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Browse by automotive part categories'), findsOneWidget);
    expect(find.text('Search category, part or brand...'), findsOneWidget);

    // Most bought first, "All Categories" last.
    const order = [
      'Filters',
      'Oils & Fluids',
      'Electrical',
      'Engine Parts',
      'Suspension',
      'Lighting',
      'Body Parts',
      'Belts & Drive',
      'Cooling System',
      'Transmission',
      'Exhaust System',
      'AC & Heating',
      'Accessories',
      'Interior Parts',
      'All Categories',
    ];
    // The tile's corner: a two-line name starts higher in its tile.
    Offset at(String name) => tester.getTopLeft(
      find.ancestor(of: find.text(name), matching: find.byType(InkWell)).first,
    );
    for (var i = 1; i < order.length; i++) {
      final before = at(order[i - 1]);
      final after = at(order[i]);
      expect(
        after.dy > before.dy + 1 ||
            (after.dy - before.dy).abs() <= 1 && after.dx > before.dx,
        isTrue,
        reason: '${order[i - 1]} before ${order[i]}',
      );
    }
    expect(find.text('1,240+ items'), findsOneWidget);
    expect(find.text('View everything'), findsOneWidget);
    expect(PartCategories.all, hasLength(14));
  });

  testWidgets('Search narrows the categories, accents ignored', (tester) async {
    await _pump(tester, locale: const Locale('fr'));

    await tester.enterText(find.byType(TextField), 'electricite');
    await tester.pumpAndSettle();
    expect(find.text('Électricité'), findsOneWidget);
    expect(find.text('Pièces moteur'), findsNothing);
    // French groups digits with a (narrow) no-break space: 1 100.
    expect(find.textContaining(RegExp(r'^1\s100\+ articles$')), findsOneWidget);

    // A part name finds its category, in either language.
    await tester.enterText(find.byType(TextField), 'batterie');
    await tester.pumpAndSettle();
    expect(find.text('Électricité'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'clutch');
    await tester.pumpAndSettle();
    expect(find.text('Transmission'), findsOneWidget);
    expect(find.text('Filtres'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucune catégorie'), findsOneWidget);
    await _tapVisible(tester, find.text('Chercher toutes les pièces'));
    expect(find.text('search'), findsOneWidget);
  });

  testWidgets('A category opens its parts; "All Categories" opens search', (
    tester,
  ) async {
    await _pump(tester);

    await _tapVisible(tester, find.text('Engine Parts'));
    expect(find.text('parts:engine_parts'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('All Categories'));
    expect(find.text('search'), findsOneWidget);
  });

  testWidgets('Back goes Home when nothing is below', (tester) async {
    await _pump(tester);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  for (final (size, scale, locale) in [
    (const Size(320, 640), 1.0, const Locale('fr')),
    (const Size(360, 740), 1.5, const Locale('en')),
    (const Size(393, 852), 1.0, const Locale('fr')),
    (const Size(1024, 1366), 1.0, const Locale('en')),
  ]) {
    testWidgets('No overflow: ${size.width}px, text x$scale, $locale', (
      tester,
    ) async {
      await _pump(tester, size: size, textScale: scale, locale: locale);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
