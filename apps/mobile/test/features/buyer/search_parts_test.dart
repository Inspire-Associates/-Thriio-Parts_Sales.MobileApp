import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/core/storage/device_store.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/cart/application/cart_controller.dart';
import 'package:thriio/features/buyer/cart/presentation/screens/cart_screen.dart';
import 'package:thriio/features/buyer/search/application/part_search_providers.dart';
import 'package:thriio/features/buyer/search/application/recent_searches_controller.dart';
import 'package:thriio/features/buyer/search/data/part_search.dart';
import 'package:thriio/features/buyer/search/data/part_search_repository.dart';
import 'package:thriio/features/buyer/search/presentation/screens/search_parts_screen.dart';
import 'package:thriio/features/buyer/search/presentation/screens/search_results_screen.dart';
import 'package:thriio/features/buyer/search/presentation/widgets/results_filter_drawer.dart';
import 'package:thriio/features/buyer/vehicle_selection/application/my_vehicles_controller.dart';
import 'package:thriio/features/buyer/vehicle_selection/data/vehicle_data.dart';
import 'package:thriio/features/marketplace/parts/application/known_parts_controller.dart';
import 'package:thriio/l10n/app_localizations.dart';
import 'package:thriio/l10n/app_localizations_en.dart';
import 'package:thriio/shared/models/part_summary.dart';

const _alternator = PartSummary(
  id: 'l-1',
  name: 'Alternateur Toyota Corolla 1.8 Hybride',
  vehicle: 'Toyota Corolla',
  condition: PartCondition.brandNew,
  priceInCents: 24900,
  oemNumber: '27060-0D120',
);

/// Answers like the API, from fixed pages.
class _StubSearch implements PartSearchRepository {
  _StubSearch(this.respond, {this.suggestions = const []});

  final PartSearchPage Function(PartSearchRequest request) respond;
  final List<SearchSuggestion> suggestions;
  final List<PartSearchRequest> calls = [];
  final List<String> suggested = [];

  /// The searches for the results, not the panel's counts.
  List<PartSearchRequest> get pages => [
    for (final call in calls)
      if (call.pageSize != 1) call,
  ];

  @override
  Future<PartSearchPage> search(PartSearchRequest request) async {
    calls.add(request);
    return respond(request);
  }

  @override
  Future<List<SearchSuggestion>> suggest(
    String text, {
    String language = 'fr',
  }) async {
    suggested.add(text);
    return suggestions;
  }
}

class _FailingSearch implements PartSearchRepository {
  int calls = 0;

  @override
  Future<PartSearchPage> search(PartSearchRequest request) async {
    calls++;
    throw Exception('offline');
  }

  @override
  Future<List<SearchSuggestion>> suggest(
    String text, {
    String language = 'fr',
  }) async => throw Exception('offline');
}

PartSearchPage _one(int number, {bool relaxed = false}) => PartSearchPage(
  items: const [_alternator],
  total: 1,
  page: number,
  pageSize: 20,
  relaxed: relaxed,
);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required Widget home,
  MemoryDeviceStore? store,
  PartSearchRepository? search,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deviceStoreProvider.overrideWithValue(store ?? MemoryDeviceStore()),
        partSearchRepositoryProvider.overrideWithValue(
          search ?? FakePartSearchRepository(),
        ),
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byWidget(home)));
}

void _phone(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Drops the keyboard focus, whose caret scrolling would undo the scroll,
/// then brings [finder] into view.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

TextField _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

void main() {
  final l10n = AppLocalizationsEn();

  test('Every search picture exists', () {
    for (final path in [
      'assets/images/search_parts/search_hero.png',
      'assets/images/search_parts/natural_language_robot.png',
      for (final kind in RecentSearchKind.values) kind.image,
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('Recent search kinds are recognised in both languages', () {
    expect(
      RecentSearchKind.of('Alternateur Clio 4'),
      RecentSearchKind.alternator,
    );
    expect(RecentSearchKind.of('oil filter golf'), RecentSearchKind.oilFilter);
    expect(RecentSearchKind.of('Phare avant 308'), RecentSearchKind.lighting);
    expect(RecentSearchKind.of('bougie'), RecentSearchKind.ignition);
    expect(RecentSearchKind.of('27060-0D120'), isNull);
  });

  test('Part numbers are told apart from words, like the server does', () {
    for (final text in ['27060-0D120', '77 01 208 265', '03L903023F']) {
      expect(PartSearchQuery(text).looksLikeOemNumber, isTrue, reason: text);
    }
    for (final text in ['5W-30', 'alternator', 'Clio 2015', 'phare 308']) {
      expect(PartSearchQuery(text).looksLikeOemNumber, isFalse, reason: text);
    }
  });

  test('Old saved searches with a mode still load', () {
    expect(
      PartSearchQuery.fromJson({'text': 'phare', 'mode': 'keywords'}),
      const PartSearchQuery('phare'),
    );
  });

  test('An API result becomes a part card', () {
    final page = PartSearchPage.fromJson({
      'items': [
        {
          'id': 'l-1',
          'title': 'Phare avant',
          'priceCents': 18900,
          'currency': 'EUR',
          'condition': 'REFURBISHED',
          'oemNumber': '9677832380',
          'coverPhotoUrl': '/media/listings/a.webp',
          'sellerName': 'Démo Pièces Lyon',
          'vehicle': 'Peugeot 308',
        },
      ],
      'total': 41,
      'page': 1,
      'pageSize': 20,
      'understood': {'vehicle': 'Peugeot 308', 'year': 2018},
      'relaxed': true,
    });
    final part = page.items.single;
    expect(part.condition, PartCondition.refurbished);
    expect(part.imageUrl, '/media/listings/a.webp');
    expect(part.vehicle, 'Peugeot 308');
    expect(page.hasMore, isTrue);
    expect(page.relaxed, isTrue);
    expect(page.understood.vehicle, 'Peugeot 308');
    expect(page.understood.year, 2018);
    expect(PartSummary.fromJson(part.toJson())?.toJson(), part.toJson());
    expect(part.sellerRating, isNull);

    final rated = PartSummary.fromApi({
      'id': 'l-2',
      'title': 'Phare',
      'sellerRating': {'average': 4.3, 'count': 7},
    });
    expect(rated.sellerRating, 4.3);
    expect(rated.sellerReviewCount, 7);
    expect(PartSummary.fromJson(rated.toJson())?.sellerRating, 4.3);
    expect(
      SearchUnderstanding.fromJson({
        'category': {'slug': 'alternators', 'nameEn': 'Alternators'},
      }).category,
      'alternators',
    );
  });

  group('Search screen', () {
    testWidgets('One box, with no modes and no part-number note', (
      tester,
    ) async {
      _phone(tester);
      await _pump(tester, home: SearchPartsScreen(onSearch: (_) {}));

      expect(_field(tester).decoration!.hintText, l10n.searchHint);
      await tester.enterText(find.byType(TextField), '27060-0D120');
      await tester.pump();
      expect(find.textContaining('Looks like an OEM number'), findsNothing);
    });

    testWidgets('Examples and the sentence banner fill the field', (
      tester,
    ) async {
      _phone(tester);
      await _pump(tester, home: SearchPartsScreen(onSearch: (_) {}));

      await tester.tap(find.text(l10n.searchExampleOem('27060-0D120')));
      await tester.pumpAndSettle();
      expect(_field(tester).controller!.text, '27060-0D120');

      await _reveal(tester, find.text(l10n.searchNaturalTitle));
      await tester.tap(find.text(l10n.searchNaturalTitle));
      await tester.pumpAndSettle();
      expect(_field(tester).controller!.text, l10n.searchNaturalExample);
    });

    testWidgets('Searching saves it first; rows search again, remove, clear', (
      tester,
    ) async {
      _phone(tester);
      final store = MemoryDeviceStore();
      final searched = <PartSearchQuery>[];
      final container = await _pump(
        tester,
        home: SearchPartsScreen(onSearch: searched.add),
        store: store,
      );

      expect(find.text(l10n.searchRecentEmpty), findsOneWidget);
      expect(find.text(l10n.searchClearAll), findsNothing);

      // No button: the keyboard's search key searches. Blank does nothing.
      expect(find.byType(FilledButton), findsNothing);
      await tester.showKeyboard(find.byType(TextField));
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(searched, isEmpty);
      expect(_field(tester).textInputAction, TextInputAction.search);

      await tester.enterText(find.byType(TextField), 'Alternator Clio');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '27060-0D120');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(searched.map((q) => q.text), ['Alternator Clio', '27060-0D120']);
      expect(container.read(recentSearchesProvider).map((q) => q.text), [
        '27060-0D120',
        'Alternator Clio',
      ]);
      expect(
        find.text(l10n.searchRecentParts(l10n.searchKindAlternator)),
        findsOneWidget,
      );
      expect(find.text(l10n.searchRecentOem), findsOneWidget);
      expect(store.values[RecentSearchesController.storageKey], hasLength(2));

      // Tapping a row runs it again and moves it to the top.
      await _reveal(tester, find.text('Alternator Clio').last);
      await tester.tap(find.text('Alternator Clio').last);
      await tester.pumpAndSettle();
      expect(searched.last.text, 'Alternator Clio');
      expect(
        container.read(recentSearchesProvider).first.text,
        'Alternator Clio',
      );

      await _reveal(tester, find.byTooltip(l10n.searchRemoveRecent).first);
      await tester.tap(find.byTooltip(l10n.searchRemoveRecent).first);
      await tester.pumpAndSettle();
      expect(container.read(recentSearchesProvider).map((q) => q.text), [
        '27060-0D120',
      ]);

      await _reveal(tester, find.text(l10n.searchClearAll));
      await tester.tap(find.text(l10n.searchClearAll));
      await tester.pumpAndSettle();
      expect(container.read(recentSearchesProvider), isEmpty);
      expect(
        store.values.containsKey(RecentSearchesController.storageKey),
        isFalse,
      );
    });

    testWidgets('"Clear All" sits against the right edge of the title row', (
      tester,
    ) async {
      _phone(tester);
      await _pump(
        tester,
        home: SearchPartsScreen(onSearch: (_) {}),
        store: MemoryDeviceStore({
          RecentSearchesController.storageKey: [
            {'text': 'phare 308'},
          ],
        }),
      );
      await _reveal(tester, find.text(l10n.searchClearAll));

      final title = tester.getRect(find.text(l10n.searchRecentTitle));
      final clear = tester.getRect(find.text(l10n.searchClearAll));
      final remove = tester.getRect(find.byTooltip(l10n.searchRemoveRecent));
      expect(title.left, lessThan(clear.left));
      expect((title.center.dy - clear.center.dy).abs(), lessThan(4));
      // Right-aligned with the row's remove button, not centred.
      expect(remove.right - clear.right, lessThan(12));
    });

    testWidgets('Search opens the results', (tester) async {
      _phone(tester);
      await _pump(
        tester,
        home: const SearchPartsScreen(),
        search: _StubSearch((r) => _one(r.page)),
      );
      await tester.enterText(find.byType(TextField), 'alternator');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.byType(SearchResultsScreen), findsOneWidget);
      expect(find.text(_alternator.name), findsOneWidget);
    });

    testWidgets('Typing shows completions; a tap searches, the arrow fills', (
      tester,
    ) async {
      _phone(tester);
      final searched = <PartSearchQuery>[];
      final search = _StubSearch(
        (r) => _one(r.page),
        suggestions: const [
          SearchSuggestion(
            type: SuggestionType.oem,
            text: '27060-0D120',
            detail: 'Alternateur Toyota Corolla 1.8 Hybride',
          ),
          SearchSuggestion(type: SuggestionType.oem, text: '27060-37040'),
        ],
      );
      await _pump(
        tester,
        home: SearchPartsScreen(onSearch: searched.add),
        search: search,
        store: MemoryDeviceStore({
          RecentSearchesController.storageKey: [
            {'text': '2706 Corolla'},
          ],
        }),
      );

      await tester.enterText(find.byType(TextField), '27');
      // Asked once, after typing stops.
      await tester.pump(const Duration(milliseconds: 50));
      expect(search.suggested, isEmpty);
      await tester.pump(const Duration(milliseconds: 250));
      expect(search.suggested, ['27']);

      // Matching recent first, then the part numbers; the examples go.
      expect(find.byIcon(Icons.history_rounded), findsOneWidget);
      expect(find.byIcon(Icons.qr_code_2_rounded), findsNWidgets(2));
      expect(
        find.text('Alternateur Toyota Corolla 1.8 Hybride'),
        findsOneWidget,
      );
      expect(find.text(l10n.searchExampleOem('27060-0D120')), findsNothing);
      expect(
        tester.getTopLeft(find.byIcon(Icons.history_rounded)).dy,
        lessThan(
          tester.getTopLeft(find.byIcon(Icons.qr_code_2_rounded).first).dy,
        ),
      );
      // The typed text itself is offered too.
      expect(find.byIcon(Icons.search_rounded), findsWidgets);

      // The arrow only fills the box.
      await tester.tap(find.byTooltip(l10n.searchSuggestionFill).last);
      await tester.pump();
      expect(_field(tester).controller!.text, '27060-37040');
      expect(searched, isEmpty);

      await tester.enterText(find.byType(TextField), '27');
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.byIcon(Icons.qr_code_2_rounded).first);
      await tester.pumpAndSettle();
      expect(searched.single.text, '27060-0D120');
      // Back to the usual page once the search ran.
      expect(find.byTooltip(l10n.searchSuggestionFill), findsNothing);
    });

    testWidgets('Without suggestions, the typed text can still be searched', (
      tester,
    ) async {
      _phone(tester);
      final searched = <PartSearchQuery>[];
      await _pump(
        tester,
        home: SearchPartsScreen(onSearch: searched.add),
        search: _FailingSearch(),
      );
      await tester.enterText(find.byType(TextField), 'zz top');
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('zz top').last);
      await tester.pumpAndSettle();
      expect(searched.single.text, 'zz top');
    });

    test('Offline completions: part numbers first, then titles', () async {
      final repository = FakePartSearchRepository(
        parts: const [
          _alternator,
          PartSummary(
            id: 'l-2',
            name: 'Phare avant Peugeot 308',
            vehicle: 'Peugeot 308',
            condition: PartCondition.used,
            priceInCents: 18900,
            oemNumber: '9677832380',
          ),
        ],
      );
      final oem = await repository.suggest('2706');
      expect(oem.first.type, SuggestionType.oem);
      expect(oem.first.text, '27060-0D120');

      final words = await repository.suggest('ph');
      expect(words.map((s) => s.text), ['Phare avant Peugeot 308']);
      expect(await repository.suggest('  '), isEmpty);
    });

    for (final width in [320.0, 390.0]) {
      testWidgets('No overflow at ${width.toInt()} px, French, large text', (
        tester,
      ) async {
        _phone(tester, Size(width, 800));
        await _pump(
          tester,
          home: SearchPartsScreen(onSearch: (_) {}),
          store: MemoryDeviceStore({
            RecentSearchesController.storageKey: [
              {'text': 'Alternateur Renault Clio 4 1.5 dCi'},
              {'text': '27060-0D120'},
            ],
          }),
          locale: const Locale('fr'),
          textScale: 1.5,
        );
        await tester.enterText(find.byType(TextField), '27060-0D120');
        await tester.pump();
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Results', () {
    const corolla = 'Toyota Corolla';

    PartSearchPage page(
      PartSearchRequest request, {
      int total = 25,
      String? vehicle = corolla,
    }) {
      final size = request.pageSize;
      final first = (request.page - 1) * size;
      return PartSearchPage(
        items: [
          for (var i = first; i < total && i < first + size; i++)
            PartSummary(
              id: 'l-$i',
              name: 'Part $i',
              vehicle: corolla,
              condition: PartCondition.used,
              priceInCents: 1000 + i,
              sellerName: 'Démo Pièces Lyon',
              oemNumber: '27060-0D1$i',
              brand: i == 0 ? 'Denso' : null,
              deliveryDaysMin: i == 0 ? 2 : null,
              deliveryDaysMax: i == 0 ? 4 : null,
            ),
        ],
        total: total,
        page: request.page,
        pageSize: size,
        vehicle: vehicle,
        vehicleApplied: vehicle != null && !request.filters.allVehicles,
        fittingIds: const {'l-0'},
        facets: const SearchFacets(
          conditions: {
            PartCondition.brandNew: 4,
            PartCondition.used: 21,
            PartCondition.refurbished: 0,
          },
          minPriceCents: 1000,
          maxPriceCents: 28900,
          fitting: 25,
          allVehicles: 61,
          brands: [
            BrandFacet(name: 'Denso', count: 1),
            BrandFacet(name: 'Valeo', count: 3),
          ],
          categories: [
            CategoryFacet(
              slug: 'alternators',
              nameEn: 'Alternators',
              nameFr: 'Alternateurs',
              count: 25,
            ),
          ],
        ),
      );
    }

    testWidgets('Count, the vehicle, and numbered pages', (tester) async {
      _phone(tester);
      final search = _StubSearch(page);
      final container = await _pump(
        tester,
        home: const SearchResultsScreen(
          query: PartSearchQuery('alternator corolla'),
        ),
        search: search,
      );

      expect(
        find.text(l10n.resultsMatching(25, 'alternator corolla')),
        findsOneWidget,
      );
      expect(find.text(l10n.resultsCount(25)), findsOneWidget);
      expect(find.text(corolla), findsWidgets);
      expect(find.text(l10n.resultsVehicleMatched), findsOneWidget);
      // Fits, or to check, part by part.
      expect(find.text(l10n.resultsFits), findsOneWidget);
      expect(find.text(l10n.resultsCheckFit), findsWidgets);
      expect(find.text(l10n.resultsOem('27060-0D10')), findsOneWidget);
      // Brand, stock and delivery time.
      expect(find.text('Denso • $corolla'), findsOneWidget);
      expect(find.text(l10n.resultsInStock), findsWidgets);
      expect(find.text(l10n.resultsDeliveryRange(2, 4)), findsOneWidget);
      // "Only parts that fit" counts as a filter.
      expect(_labelled(l10n.resultsFilterActive(1)), findsOneWidget);

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.scrollUntilVisible(
        find.text(l10n.resultsNext),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(_labelled(l10n.resultsPage(3)), findsOneWidget);
      await tester.tap(_labelled(l10n.resultsPage(3)));
      await tester.pumpAndSettle();
      expect(search.pages.map((r) => r.page), [1, 3]);
      expect(find.text('Part 20'), findsOneWidget);
      // Known by id, so the cart and saved parts can show them.
      expect(container.read(knownPartsProvider)['l-24']?.name, 'Part 24');
    });

    testWidgets('The buyer\'s vehicle goes with the search', (tester) async {
      _phone(tester);
      final mine = VehicleCatalog.samples.first;
      final search = _StubSearch(page);
      final store = MemoryDeviceStore({
        MyVehiclesController.storageKey: {
          'saved': [mine.id],
          'selected': mine.id,
        },
      });
      final container = await _pump(
        tester,
        home: const Placeholder(),
        store: store,
        search: search,
      );
      // Saved vehicles load first, as when the app starts.
      container.read(myVehiclesProvider);
      await tester.pumpAndSettle();
      expect(container.read(myVehiclesProvider).selected?.id, mine.id);
      unawaited(
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .push(
              MaterialPageRoute<void>(
                builder: (_) => const SearchResultsScreen(
                  query: PartSearchQuery('alternator'),
                ),
              ),
            ),
      );
      await tester.pumpAndSettle();
      expect(search.pages.single.myVehicle, mine.name);
      // Its details and picture.
      expect(find.text(mine.details), findsOneWidget);
    });

    testWidgets('A result added to the cart shows in the cart', (tester) async {
      _phone(tester);
      final container = await _pump(
        tester,
        home: const SearchResultsScreen(query: PartSearchQuery('alternator')),
        search: _StubSearch((r) => _one(r.page)),
      );
      await _reveal(tester, find.text(l10n.partAddToCart));
      await tester.tap(find.text(l10n.partAddToCart));
      await tester.pump();

      expect(container.read(cartProvider), {'l-1': 1});
      expect(
        cartLines(
          container.read(cartProvider),
          container.read(knownPartsProvider),
        ).single.part.name,
        _alternator.name,
      );
    });

    testWidgets('The filter panel: a draft, counted, applied', (tester) async {
      _phone(tester);
      final search = _StubSearch(
        (r) => page(r, total: r.filters.conditions.isEmpty ? 25 : 4),
      );
      await _pump(
        tester,
        home: const SearchResultsScreen(query: PartSearchQuery('alternator')),
        search: search,
      );

      await tester.tap(find.text(l10n.resultsFilter));
      await tester.pumpAndSettle();
      expect(find.text(l10n.filterTitle), findsOneWidget);
      expect(find.text(l10n.filterOnlyFitting(25)), findsOneWidget);
      expect(find.text(l10n.filterAllParts(61)), findsOneWidget);

      await tester.tap(find.text('${l10n.partConditionNew} (4)'));
      await tester.pump(ResultsFilterDrawer.countDelay);
      await tester.pumpAndSettle();
      // Counted with the draft, one item only.
      expect(search.calls.last.pageSize, 1);
      expect(search.calls.last.filters.conditions, {PartCondition.brandNew});
      expect(find.text(l10n.filterApply(4)), findsOneWidget);

      // Closing drops the draft.
      await tester.tap(
        find.byTooltip(
          MaterialLocalizations.of(tester.element(find.text(l10n.filterTitle)))
              .closeButtonTooltip,
        ),
      );
      await tester.pumpAndSettle();
      expect(search.pages, hasLength(1));

      await tester.tap(find.text(l10n.resultsFilter));
      await tester.pumpAndSettle();
      expect(find.text(l10n.filterApply(25)), findsOneWidget);
      await tester.tap(find.text('${l10n.partConditionNew} (4)'));
      await tester.ensureVisible(find.text(l10n.filterAllParts(61)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.filterAllParts(61)));
      await tester.pump(ResultsFilterDrawer.countDelay);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.filterApply(4)));
      await tester.pumpAndSettle();

      final applied = search.pages.last;
      expect(applied.page, 1);
      expect(applied.filters.conditions, {PartCondition.brandNew});
      expect(applied.filters.allVehicles, isTrue);
      expect(applied.queryParameters['condition'], 'NEW');
      expect(applied.queryParameters['allVehicles'], 'true');
      expect(find.text(l10n.resultsVehicleAllParts), findsOneWidget);
      expect(_labelled(l10n.resultsFilterActive(1)), findsOneWidget);

      // A brand.
      await tester.tap(find.text(l10n.resultsFilter));
      await tester.pumpAndSettle();
      final brandBox = find.text(l10n.filterAllBrands);
      await tester.scrollUntilVisible(
        brandBox,
        300,
        scrollable: find
            .descendant(
              of: find.byType(Drawer),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(brandBox);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valeo (3)').last);
      await tester.pump(ResultsFilterDrawer.countDelay);
      await tester.pumpAndSettle();
      expect(search.calls.last.filters.brand, 'Valeo');
      await tester.tap(find.textContaining('Apply Filters'));
      await tester.pumpAndSettle();
      expect(search.pages.last.queryParameters['brand'], 'Valeo');
      expect(_labelled(l10n.resultsFilterActive(2)), findsOneWidget);

      // Clear All, then Apply.
      await tester.tap(find.text(l10n.resultsFilter));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.filterClearAll));
      await tester.pump(ResultsFilterDrawer.countDelay);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.filterApply(25)));
      await tester.pumpAndSettle();
      expect(search.pages.last.filters, const SearchFilters());
    });

    testWidgets('Sorting asks the server again, from page 1', (tester) async {
      _phone(tester);
      final search = _StubSearch(page);
      await _pump(
        tester,
        home: const SearchResultsScreen(query: PartSearchQuery('alternator')),
        search: search,
      );
      await tester.tap(find.byTooltip(l10n.resultsSortBy));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.resultsSortPriceLow).last);
      await tester.pumpAndSettle();
      expect(search.pages.last.sort, SearchSort.priceLowHigh);
      expect(search.pages.last.queryParameters['sort'], 'price_asc');
    });

    testWidgets('Relevance first, left to the server; others are sent', (
      tester,
    ) async {
      _phone(tester);
      final search = _StubSearch(page);
      await _pump(
        tester,
        home: const SearchResultsScreen(query: PartSearchQuery('alternator')),
        search: search,
      );
      expect(search.pages.first.sort, SearchSort.relevance);
      expect(search.pages.first.queryParameters.containsKey('sort'), isFalse);
      expect(
        find.textContaining(l10n.resultsSortRelevance, findRichText: true),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip(l10n.resultsSortBy));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.resultsSortNewest).last);
      await tester.pumpAndSettle();
      expect(search.pages.last.queryParameters['sort'], 'newest');
    });

    testWidgets('A part type in the text is chosen; "All types" drops it', (
      tester,
    ) async {
      _phone(tester);
      // The server reads "alternator" as the part type, unless told not to.
      PartSearchPage typed(PartSearchRequest request) {
        final found = page(request);
        return PartSearchPage(
          items: found.items,
          total: found.total,
          page: found.page,
          pageSize: found.pageSize,
          facets: found.facets,
          understood: request.filters.allCategories
              ? const SearchUnderstanding()
              : const SearchUnderstanding(category: 'alternators'),
        );
      }

      final search = _StubSearch(typed);
      await _pump(
        tester,
        home: const SearchResultsScreen(query: PartSearchQuery('alternator')),
        search: search,
      );
      expect(_labelled(l10n.resultsFilterActive(1)), findsOneWidget);

      await tester.tap(find.text(l10n.resultsFilter));
      await tester.pumpAndSettle();
      final typeBox = find.text('Alternators');
      await tester.scrollUntilVisible(
        typeBox,
        300,
        scrollable: find
            .descendant(
              of: find.byType(Drawer),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      // The box names the type alone; the menu has the counts.
      expect(typeBox, findsOneWidget);
      await tester.tap(typeBox);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.filterAllTypes).last);
      await tester.pump(ResultsFilterDrawer.countDelay);
      await tester.pumpAndSettle();
      expect(search.calls.last.filters.allCategories, isTrue);
      await tester.tap(find.textContaining('Apply Filters'));
      await tester.pumpAndSettle();
      expect(search.pages.last.queryParameters['allCategories'], 'true');
      expect(
        search.pages.last.queryParameters.containsKey('category'),
        isFalse,
      );

      // Clear All keeps every type, else the text would choose it again.
      await tester.tap(find.text(l10n.resultsFilter));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.filterClearAll));
      await tester.pump(ResultsFilterDrawer.countDelay);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Apply Filters'));
      await tester.pumpAndSettle();
      expect(search.pages.last.filters, const SearchFilters());
    });

    testWidgets('A seller with reviews shows stars on the card', (
      tester,
    ) async {
      _phone(tester);
      final search = _StubSearch(
        (r) => const PartSearchPage(
          items: [
            PartSummary(
              id: 'l-1',
              name: 'Alternateur Toyota Corolla',
              vehicle: 'Toyota Corolla',
              condition: PartCondition.used,
              priceInCents: 24900,
              sellerName: 'Démo Pièces Lyon',
              sellerRating: 4.7,
              sellerReviewCount: 3,
            ),
          ],
          total: 1,
          page: 1,
          pageSize: 10,
        ),
      );
      await _pump(
        tester,
        home: const SearchResultsScreen(query: PartSearchQuery('alternator')),
        search: search,
      );
      expect(find.text('4.7 (3)'), findsOneWidget);
      expect(find.byIcon(Icons.star_half_rounded), findsOneWidget);
    });

    testWidgets('Relaxed results say so', (tester) async {
      _phone(tester);
      await _pump(
        tester,
        home: const SearchResultsScreen(query: PartSearchQuery('filtre xyz')),
        search: _StubSearch((r) => _one(r.page, relaxed: true)),
      );
      expect(find.text(l10n.searchRelaxed), findsOneWidget);
      // No vehicle: an offer to add one.
      expect(find.text(l10n.resultsNoVehicleTitle), findsOneWidget);
    });

    testWidgets('Nothing fits the vehicle: offers all parts', (tester) async {
      _phone(tester);
      final search = _StubSearch(
        (r) => page(r, total: r.filters.allVehicles ? 3 : 0),
      );
      await _pump(
        tester,
        home: const SearchResultsScreen(query: PartSearchQuery('phare')),
        search: search,
      );
      expect(find.text(l10n.searchNoResultsTitle), findsOneWidget);
      expect(find.text(l10n.searchNoResultsVehicle(corolla)), findsOneWidget);

      await _reveal(tester, find.text(l10n.resultsShowAllParts));
      await tester.tap(find.text(l10n.resultsShowAllParts));
      await tester.pumpAndSettle();
      expect(search.pages.last.filters.allVehicles, isTrue);
      expect(find.text('Part 0'), findsOneWidget);
    });

    testWidgets('An error offers to try again', (tester) async {
      _phone(tester);
      final search = _FailingSearch();
      await _pump(
        tester,
        home: const SearchResultsScreen(query: PartSearchQuery('alternator')),
        search: search,
      );
      expect(find.text(l10n.searchErrorTitle), findsOneWidget);
      await tester.tap(find.text(l10n.searchRetry));
      await tester.pumpAndSettle();
      expect(search.calls, 2);
    });

    test('Facets and fitting parts are read from the API', () {
      final result = PartSearchPage.fromJson({
        'items': [
          {
            'id': 'l-1',
            'title': 'Alternateur',
            'fits': true,
            'brand': 'Valeo',
            'deliveryDaysMin': 3,
            'deliveryDaysMax': 5,
          },
          {'id': 'l-2', 'title': 'Alternateur', 'fits': false},
        ],
        'total': 2,
        'page': 1,
        'pageSize': 10,
        'vehicle': {'name': corolla, 'applied': false},
        'facets': {
          'conditions': {'NEW': 1, 'USED': 1, 'REFURBISHED': 0},
          'categories': [
            {
              'slug': 'alternators',
              'nameEn': 'Alternators',
              'nameFr': 'Alternateurs',
              'count': 2,
            },
          ],
          'brands': [
            {'name': 'Valeo', 'count': 2},
          ],
          'price': {'minCents': 11900, 'maxCents': 24900},
          'vehicle': {'fitting': 1, 'all': 2},
        },
      });
      expect(result.facets.brands.single.name, 'Valeo');
      expect(result.fittingIds, {'l-1'});
      final part = result.items.first;
      expect(
        (part.brand, part.deliveryDaysMin, part.deliveryDaysMax),
        ('Valeo', 3, 5),
      );
      expect(PartSummary.fromJson(part.toJson())?.brand, 'Valeo');
      expect(result.vehicle, corolla);
      expect(result.vehicleApplied, isFalse);
      expect(result.facets.conditions[PartCondition.brandNew], 1);
      expect(result.facets.categories.single.name('fr'), 'Alternateurs');
      expect(result.facets.maxPriceCents, 24900);
      expect(result.facets.fitting, 1);
      expect(result.facets.allVehicles, 2);
      expect(result.pageCount, 1);
    });

    for (final width in [320.0, 390.0, 800.0]) {
      testWidgets(
        'No overflow at ${width.toInt()} px, French, large text, panel open',
        (tester) async {
          _phone(tester, Size(width, 800));
          await _pump(
            tester,
            home: const SearchResultsScreen(
              query: PartSearchQuery(
                'Je cherche un alternateur pour ma Toyota Corolla de 2018',
              ),
            ),
            search: _StubSearch(
              (r) => PartSearchPage(
                items: const [_alternator],
                total: 31,
                page: r.page,
                pageSize: 10,
                relaxed: true,
                vehicle: corolla,
                vehicleApplied: true,
                fittingIds: const {'l-1'},
                facets: page(r).facets,
              ),
            ),
            locale: const Locale('fr'),
            textScale: 1.5,
          );
          await tester.drag(find.byType(ListView), const Offset(0, -2000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Filtrer'));
          await tester.pumpAndSettle();
          await tester.drag(
            find.descendant(
              of: find.byType(Drawer),
              matching: find.byType(ListView),
            ),
            const Offset(0, -2000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}

/// A [Semantics] widget with this label (works without semantics on).
Finder _labelled(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);
