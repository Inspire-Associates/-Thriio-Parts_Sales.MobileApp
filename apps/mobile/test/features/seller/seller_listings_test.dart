import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thriio/app/router/app_routes.dart';
import 'package:thriio/core/security/secure_token_storage.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/data/repositories/http_auth_repository.dart';
import 'package:thriio/features/common/auth/data/services/google_auth_service.dart';
import 'package:thriio/features/common/auth/domain/repositories/auth_repository.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/ai_analysis_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/ai_results_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/ocr_results_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/price_recommendation_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/vehicle_compatibility_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/widgets/ai_top_bar.dart';
import 'package:thriio/features/seller/listings/presentation/ai_add_part_flow.dart';
import 'package:thriio/features/seller/dashboard/data/seller_dashboard_repository.dart';
import 'package:thriio/features/seller/dashboard/presentation/providers/seller_dashboard_providers.dart';
import 'package:thriio/features/seller/listings/data/listing_catalogue_repository.dart';
import 'package:thriio/features/seller/listings/data/seller_listings_repository.dart';
import 'package:thriio/features/seller/listings/domain/listing_catalogue.dart';
import 'package:thriio/features/seller/listings/domain/seller_listing.dart';
import 'package:thriio/features/seller/listings/presentation/providers/seller_listings_providers.dart';
import 'package:thriio/features/seller/listings/presentation/screens/listing_editor_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/new_listing_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/part_photo_review_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/seller_listings_screen.dart';
import 'package:thriio/l10n/app_localizations.dart';

/// Hands over one photo as if picked, and remembers what was asked.
class _Picker implements ListingPhotoPicker {
  final List<(ListingPhotoSource, int)> asked = [];

  @override
  Future<List<PickedListingPhoto>> pick({
    required ListingPhotoSource source,
    required int limit,
  }) async {
    asked.add((source, limit));
    return [
      PickedListingPhoto(
        bytes: Uint8List.fromList([1, 2, 3]),
        filename: 'part.jpg',
      ),
    ];
  }
}

/// A draft with everything needed to publish.
const _complete = SellerListing(
  id: 'l-ready',
  title: 'Alternateur Valeo 208',
  status: ListingStatus.draft,
  description: 'Alternateur testé, démonté d’une 208 de 2016.',
  categoryId: 'cat-alternators',
  priceCents: 12900,
  condition: ListingCondition.used,
  brand: 'Valeo',
  oemNumber: '9807946980',
  fitments: [
    ListingFitment(
      modelId: 'model-208',
      makeId: 'make-peugeot',
      makeName: 'Peugeot',
      modelName: '208',
      yearFrom: 2012,
      yearTo: 2019,
    ),
  ],
  photos: [ListingPhoto(id: 'p1', url: '/media/listings/a.webp')],
);

Widget _page(String label) => Scaffold(body: Center(child: Text(label)));

Widget _app({
  required FakeSellerListingsRepository listings,
  _Picker? picker,
  String initialLocation = AppRoutes.sellerListings,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.sellerListings,
        builder: (_, _) => const SellerListingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.sellerNewListing,
        builder: (_, state) =>
            NewListingScreen(prefill: state.extra as NewListingPrefill?),
      ),
      // The part photo screen needs a camera: here it hands back one photo.
      GoRoute(
        path: AppRoutes.sellerCapturePhotos,
        builder: (context, state) => Scaffold(
          body: Center(
            child: ElevatedButton(
              // Keeps the photos it was given and adds one more.
              onPressed: () => context.pop([
                ...(state.extra as List<XFile>?) ?? const <XFile>[],
                XFile.fromData(
                  Uint8List.fromList(
                    base64Decode(
                      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                    ),
                  ),
                  name: 'part.jpg',
                ),
              ]),
              child: const Text('Use these photos'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerPhotoUpload,
        builder: (context, state) => PartPhotoReviewScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: (state.extra as PhotoReviewRequest).photos,
          initialResults: (state.extra as PhotoReviewRequest).results,
        ),
      ),
      GoRoute(
        path: '/tabs',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () => startAiAddPart(context),
            child: const Text('Plus'),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerAiAnalysis,
        builder: (context, _) => SimulatedAiAnalysis(
          logo: const SizedBox(),
          onBack: () => context.pop(),
          onDone: (found) => context.pop(found),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerAiResults,
        builder: (context, state) {
          final request = state.extra! as AiResultsRequest;
          return AiResultsScreen(
            logo: const SizedBox(),
            request: request,
            onBack: () => context.pop(),
            onEditPhotos: (photos) => editPartPhotos(context, photos),
            onUse: (request) => context.pop(request),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sellerOcrResults,
        builder: (context, state) {
          final request = state.extra! as AiResultsRequest;
          return OcrResultsScreen(
            logo: const SizedBox(),
            request: request,
            onBack: (request) => context.pop(AiResultsBack(request)),
            onUse: (request) => context.pop(request),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sellerCompatibility,
        builder: (context, state) {
          final request = state.extra! as AiResultsRequest;
          return VehicleCompatibilityScreen(
            topBar: const AiTopBar(logo: SizedBox()),
            request: request,
            onBack: (request) => context.pop(AiResultsBack(request)),
            onDone: (request) => context.pop(request),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sellerPriceRecommendation,
        builder: (context, state) => PriceRecommendationScreen(
          topBar: const AiTopBar(logo: SizedBox()),
          request: state.extra! as AiResultsRequest,
          onBack: () => context.pop(),
          onDone: (request) => context.pop(request),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerListingPattern,
        builder: (_, state) =>
            ListingEditorScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.sellerStatus,
        builder: (_, _) => _page('Status page'),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        FakeAuthRepository(delay: Duration.zero),
      ),
      sellerListingsRepositoryProvider.overrideWithValue(listings),
      listingCatalogueRepositoryProvider.overrideWithValue(
        const FakeListingCatalogueRepository(),
      ),
      listingPhotoPickerProvider.overrideWithValue(picker ?? _Picker()),
      sellerDashboardRepositoryProvider.overrideWithValue(
        FakeSellerDashboardRepository(delay: Duration.zero),
      ),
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

void _setSize(WidgetTester tester, [Size size = const Size(390, 3200)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

FakeSellerListingsRepository _repo({
  List<SellerListing>? listings,
  bool verified = true,
}) => FakeSellerListingsRepository(
  listings: listings ?? FakeSellerListingsRepository.sampleListings(),
  delay: Duration.zero,
  verified: verified,
);

/// The stock field, which starts at 1.
Finder _stock() => find.descendant(
  of: find.byKey(const ValueKey('listing-quantity')),
  matching: find.byType(TextFormField),
);

/// The field showing [hint] while empty.
Finder _field(String hint) => find.widgetWithText(TextFormField, hint);

// ---------------------------------------------------------------------------
// The API, answered from a table

class _Api implements HttpClientAdapter {
  final Map<String, (int, Object?)> routes = {};
  final List<(String, Object?)> sent = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key = '${options.method} ${options.path}';
    sent.add((key, options.data));
    final (status, data) = routes[key] ?? (404, {'code': 'NOT_FOUND'});
    return ResponseBody.fromString(
      data == null ? '' : jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The quality check as the API does it: five photos at most, and here a photo
/// is blurry when its name says so.
class _QualityApi extends _Api {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    final files = (options.data as FormData).files;
    routes['${options.method} ${options.path}'] = files.length > 5
        ? (400, {'code': 'BAD_REQUEST'})
        : (
            200,
            {
              'results': [
                for (final (index, file) in files.indexed)
                  {
                    'index': index,
                    'issues': [
                      if (file.value.filename!.contains('blurry')) 'BLURRY',
                    ],
                  },
              ],
            },
          );
    return super.fetch(options, requestStream, cancelFuture);
  }
}

class _Tokens implements SecureTokenStorage {
  @override
  Future<String?> readAccessToken() async => 'access';

  @override
  Future<String?> readRefreshToken() async => 'refresh';

  @override
  Future<String?> readUser() async => null;

  @override
  Future<void> saveUser(String json) async {}

  @override
  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
  }) async {}

  @override
  Future<void> clear() async {}
}

class _NoGoogle implements GoogleAuthService {
  @override
  Future<GoogleAccountResult> pickAccount() =>
      throw const AuthFailure(AuthFailureReason.cancelled);
}

Map<String, Object?> _row({String status = 'DRAFT'}) => {
  'id': 'l-1',
  'title': 'Alternateur Valeo 208',
  'description': 'Alternateur testé, démonté d’une 208.',
  'categoryId': 'cat-alternators',
  'priceCents': 12900,
  'currency': 'EUR',
  'condition': 'USED',
  'oemNumber': null,
  'brand': 'Valeo',
  'deliveryDaysMin': 2,
  'deliveryDaysMax': 5,
  'fitmentModelIds': ['m-208'],
  'fitments': [
    {
      'modelId': 'm-208',
      'makeId': 'peugeot',
      'makeName': 'Peugeot',
      'modelName': '208',
      'yearFrom': 2012,
      'yearTo': 2019,
    },
  ],
  'photos': [
    {'id': 'p1', 'url': '/media/listings/a.webp', 'position': 0},
  ],
  'status': status,
  'updatedAt': '2026-12-20T10:00:00.000Z',
};

void main() {
  group('Listing values', () {
    test('prices as typed in either language', () {
      expect(parsePriceCents('49,90'), 4990);
      expect(parsePriceCents('49.9'), 4990);
      expect(parsePriceCents(' 1 249 € '), 124900);
      expect(parsePriceCents('12'), 1200);
      expect(parsePriceCents(''), isNull);
      expect(parsePriceCents('12,345'), isNull);
      expect(parsePriceCents('abc'), isNull);
      expect(priceText(4990, 'fr'), '49,90');
      expect(priceText(4990, 'en'), '49.90');
    });

    test('what a draft still needs before publishing', () {
      expect(_complete.missing, isEmpty);
      expect(
        const SellerListing(
          id: 'x',
          title: 'Alt',
          status: ListingStatus.draft,
          description: 'Too short',
        ).missing,
        {
          ListingField.title,
          ListingField.description,
          ListingField.category,
          ListingField.price,
          ListingField.condition,
          ListingField.brand,
          ListingField.oemNumber,
          ListingField.fitment,
          ListingField.photos,
        },
      );
    });

    test('reads the API answer, vehicles by name', () {
      final listing = SellerListing.fromJson(_row(status: 'PUBLISHED'));
      expect(listing.status, ListingStatus.published);
      expect(listing.condition, ListingCondition.used);
      expect(listing.fitments.single.label, 'Peugeot 208 (2012–2019)');
      expect(listing.cover?.url, '/media/listings/a.webp');
      expect(listing.deliveryDaysMax, 5);
    });

    test('a save sends only what changed', () {
      expect(const ListingChanges().isEmpty, isTrue);
      expect(
        const ListingChanges(
          priceCents: 4990,
          condition: ListingCondition.refurbished,
          brand: '',
          clearDeliveryDays: true,
          fitments: [
            ListingFitment(
              modelId: 'm-208',
              makeId: 'peugeot',
              makeName: 'Peugeot',
              modelName: '208',
            ),
          ],
        ).toJson(),
        {
          'priceCents': 4990,
          'condition': 'REFURBISHED',
          'brand': '',
          'deliveryDaysMin': null,
          'deliveryDaysMax': null,
          'fitmentModelIds': ['m-208'],
        },
      );
    });

    test('the generation of a model that shares the most years', () {
      const models = [
        VehicleModelOption(id: 'old', makeId: 't', name: 'Yaris', yearTo: 2010),
        VehicleModelOption(
          id: 'mid',
          makeId: 't',
          name: 'Yaris',
          yearFrom: 2011,
          yearTo: 2020,
        ),
        VehicleModelOption(
          id: 'new',
          makeId: 't',
          name: 'Yaris',
          yearFrom: 2020,
        ),
      ];
      String? closest(int from, int to, [String name = 'yaris']) =>
          closestModel(models, name: name, yearFrom: from, yearTo: to)?.id;
      expect(closest(2006, 2014), 'old');
      expect(closest(2010, 2017), 'mid');
      expect(closest(2022, 2024), 'new');
      expect(closest(2010, 2017, 'Vitz'), isNull);
      expect(
        closestModel([models[1]], name: 'Yaris', yearFrom: 2000, yearTo: 2005),
        isNull,
      );
    });

    test('categories grouped under their parent', () {
      final groups = CategoryGroup.of(
        FakeListingCatalogueRepository.sampleCategories,
      );
      final electrical = groups.firstWhere(
        (group) => group.parent.slug == 'electrical',
      );
      expect(electrical.choices.map((c) => c.slug), [
        'alternators',
        'batteries',
      ]);
      // No sub-categories: the top one itself is picked.
      final body = groups.firstWhere((group) => group.parent.slug == 'body');
      expect(body.choices.single.slug, 'body');
      expect(electrical.parent.name('fr'), 'Électricité');
    });
  });

  group('HttpSellerListingsRepository', () {
    late _Api api;
    late HttpSellerListingsRepository repository;

    setUp(() {
      api = _Api();
      repository = HttpSellerListingsRepository(
        HttpAuthRepository(
          dio: Dio(BaseOptions(baseUrl: 'http://api.test'))
            ..httpClientAdapter = api,
          tokens: _Tokens(),
          google: _NoGoogle(),
          languageCode: () => 'fr',
        ),
      );
    });

    test('lists, saves changes, adds a photo and publishes', () async {
      api.routes['GET /sellers/me/listings'] = (200, [_row()]);
      api.routes['PATCH /sellers/me/listings/l-1'] = (200, _row());
      api.routes['POST /sellers/me/listings/l-1/photos'] = (201, _row());
      api.routes['POST /sellers/me/listings/l-1/publish'] = (
        200,
        _row(status: 'PUBLISHED'),
      );

      expect((await repository.list()).single.title, 'Alternateur Valeo 208');
      await repository.update(
        'l-1',
        const ListingChanges(priceCents: 9900, oemNumber: ''),
      );
      await repository.addPhoto(
        'l-1',
        Uint8List.fromList([1, 2, 3]),
        filename: 'part.jpg',
      );
      final published = await repository.publish('l-1');

      expect(published.status, ListingStatus.published);
      expect(api.sent[1].$1, 'PATCH /sellers/me/listings/l-1');
      expect(api.sent[1].$2, {'priceCents': 9900, 'oemNumber': ''});
      expect(api.sent[2].$2, isA<FormData>());
    });

    test('checks ten photos in groups of five, answers in order', () async {
      final quality = _QualityApi();
      final checking = HttpSellerListingsRepository(
        HttpAuthRepository(
          dio: Dio(BaseOptions(baseUrl: 'http://api.test'))
            ..httpClientAdapter = quality,
          tokens: _Tokens(),
          google: _NoGoogle(),
          languageCode: () => 'fr',
        ),
      );
      Future<List<List<String>>> check(int count) =>
          checking.checkPhotoQuality([
            for (var i = 0; i < count; i++)
              (
                bytes: Uint8List.fromList([i]),
                filename: i == 6 ? 'blurry.jpg' : 'part-$i.jpg',
              ),
          ]);
      List<int> sizes() => [
        for (final (_, data) in quality.sent) (data as FormData).files.length,
      ];

      final ten = await check(10);
      expect(sizes(), [5, 5]);
      expect(ten, [
        for (var i = 0; i < 10; i++) i == 6 ? ['BLURRY'] : isEmpty,
      ]);

      quality.sent.clear();
      expect(await check(7), hasLength(7));
      expect(sizes(), [5, 2]);

      quality.sent.clear();
      expect(await check(5), hasLength(5));
      expect(sizes(), [5]);
    });

    test("the API's refusals, by reason", () async {
      api.routes['POST /sellers/me/listings/l-1/publish'] = (
        409,
        {'code': 'LISTING_INCOMPLETE', 'message': 'Complete: photos'},
      );
      api.routes['POST /sellers/me/listings/l-2/publish'] = (
        403,
        {'code': 'SELLER_NOT_VERIFIED'},
      );
      api.routes['POST /sellers/me/listings/l-1/photos'] = (
        409,
        {'code': 'TOO_MANY_PHOTOS'},
      );

      Future<ListingFailureReason?> reason(Future<void> call) async {
        try {
          await call;
        } on ListingFailure catch (failure) {
          return failure.reason;
        }
        return null;
      }

      expect(
        await reason(repository.publish('l-1')),
        ListingFailureReason.incomplete,
      );
      expect(
        await reason(repository.publish('l-2')),
        ListingFailureReason.notVerified,
      );
      expect(
        await reason(
          repository.addPhoto('l-1', Uint8List(1), filename: 'a.jpg'),
        ),
        ListingFailureReason.tooManyPhotos,
      );
    });
  });

  group('My listings', () {
    testWidgets('every listing with its state, filtered by state', (
      tester,
    ) async {
      _setSize(tester, const Size(390, 900));
      await tester.pumpWidget(_app(listings: _repo()));
      await tester.pumpAndSettle();

      expect(find.text('My listings'), findsOneWidget);
      expect(find.text('All · 3'), findsOneWidget);
      expect(find.text('On sale · 1'), findsOneWidget);
      expect(find.text('Draft · 1'), findsOneWidget);
      expect(find.text('Sold · 1'), findsOneWidget);
      // No reserved or archived listings: no chip for them.
      expect(find.textContaining('Archived'), findsNothing);
      expect(find.text('Filtre à huile Toyota Corolla'), findsOneWidget);
      expect(find.text('€18.90'), findsOneWidget);
      expect(find.text('Ready to publish'), findsOneWidget);

      await _tap(tester, find.text('Draft · 1'));
      expect(find.text('Alternateur Peugeot 208'), findsOneWidget);
      expect(find.text('Filtre à huile Toyota Corolla'), findsNothing);

      await _tap(tester, find.text('Alternateur Peugeot 208'));
      expect(find.text('Edit listing'), findsOneWidget);
    });

    testWidgets('a sold part can only be looked at', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(_app(listings: _repo()));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Phare avant gauche Renault Clio'));

      expect(find.text('Listing'), findsOneWidget);
      expect(find.textContaining('Sold. It stays here'), findsOneWidget);
      expect(find.text('Publish'), findsNothing);
      expect(find.text('Add photos'), findsNothing);
      final title = tester.widget<TextFormField>(
        find.byType(TextFormField).first,
      );
      expect(title.enabled, isFalse);
    });

    testWidgets('no listings yet: an invitation to add one', (tester) async {
      _setSize(tester, const Size(390, 900));
      await tester.pumpWidget(_app(listings: _repo(listings: [])));
      await tester.pumpAndSettle();

      expect(find.text('No listings yet'), findsOneWidget);
      await _tap(tester, find.text('Add a part'));
      expect(find.text('Add new part'), findsOneWidget);
    });
  });

  group('Add new part', () {
    Future<void> choose(WidgetTester tester, String option) async {
      await _tap(tester, find.text('Choose').first);
      await _tap(tester, find.text(option).last);
    }

    testWidgets('the whole part on one page, then on sale', (tester) async {
      _setSize(tester);
      final listings = _repo(listings: []);
      final picker = _Picker();
      await tester.pumpWidget(
        _app(
          listings: listings,
          picker: picker,
          initialLocation: AppRoutes.sellerNewListing,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Add new part'), findsOneWidget);
      expect(find.text('Part information'), findsOneWidget);

      // The stock starts at one; none is not a stock.
      expect(tester.widget<TextFormField>(_stock()).controller!.text, '1');
      await tester.enterText(_stock(), '0');

      // Sending it empty points at everything and creates nothing.
      await _tap(tester, find.text('List part on Thriio'));
      expect(
        find.text('Complete the highlighted fields to publish.'),
        findsOneWidget,
      );
      expect(find.text('At least 5 characters'), findsOneWidget);
      expect(find.text('Choose a category'), findsOneWidget);
      expect(find.text('Choose the condition'), findsOneWidget);
      expect(find.text('Enter a price, e.g. 49.90'), findsOneWidget);
      expect(find.text('At least 20 characters'), findsOneWidget);
      expect(find.text('Add at least one vehicle'), findsOneWidget);
      expect(find.text('Add at least one photo'), findsOneWidget);
      expect(find.text('Enter the brand'), findsOneWidget);
      expect(find.text('Enter the OEM / part number'), findsOneWidget);
      expect(find.text('From 1 to 9999'), findsOneWidget);
      expect(await listings.list(), isEmpty);

      await tester.enterText(
        _field('e.g. Alternator Valeo – Peugeot 208'),
        'Alternateur Valeo 208',
      );
      // The sub-categories follow the category.
      // One list, grouped: a group's name is a heading, not a choice.
      await _tap(tester, find.text('Choose').first);
      expect(find.text('ELECTRICAL'), findsOneWidget);
      await _tap(tester, find.text('ELECTRICAL'));
      expect(find.text('Batteries'), findsOneWidget);
      await _tap(tester, find.text('Alternators').last);
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'Valeo');
      await tester.enterText(_field('e.g. 27060-0D120'), '27060-0D120');
      await choose(tester, 'Used');
      await tester.enterText(_field('49.90'), '129,90');
      await tester.enterText(_stock(), '12');
      await tester.enterText(
        _field("Condition, mileage, what's included, any marks…"),
        'Alternateur testé sur banc, démonté d’une 208.',
      );

      await _tap(tester, find.text('Add vehicles'));
      await _tap(tester, find.text('Peugeot'));
      await _tap(tester, find.text('208'));
      await _tap(tester, find.text('Done (1)'));
      expect(find.text('Peugeot 208 (2012–2019)'), findsOneWidget);

      await _tap(tester, find.text('Add photos'));
      await _tap(tester, find.text('Use these photos'));
      await tester.runAsync(() async {
        await tester.tap(find.text('Next Step'));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pump();
      expect(find.text('Cover'), findsOneWidget);

      await _tap(tester, find.text('List part on Thriio'));

      expect(find.text('Your part is on sale'), findsOneWidget);
      expect(find.text('Take off sale to edit'), findsOneWidget);
      final saved = (await listings.list()).single;
      expect(saved.title, 'Alternateur Valeo 208');
      expect(saved.status, ListingStatus.published);
      expect(saved.priceCents, 12990);
      expect(saved.condition, ListingCondition.used);
      expect(saved.categoryId, 'cat-alternators');
      expect(saved.brand, 'Valeo');
      expect(saved.oemNumber, '27060-0D120');
      expect(saved.quantity, 12);
      expect(saved.fitments.single.modelId, 'model-208');
      expect(saved.photos, hasLength(1));
    });

    testWidgets('with the AI: photos, analysis, results, filled form', (
      tester,
    ) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(
          listings: _repo(listings: []),
          initialLocation: '/tabs',
        ),
      );
      await tester.pumpAndSettle();

      Future<void> frames(int count) async {
        for (var i = 0; i < count; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> check() async {
        await tester.runAsync(() async {
          await tester.tap(find.text('Next Step'));
          await Future<void>.delayed(const Duration(milliseconds: 400));
        });
        await frames(8);
      }

      await _tap(tester, find.text('Plus'));
      await _tap(tester, find.text('Use these photos'));
      await check();
      expect(find.text('AI Analysis in Progress'), findsOneWidget);

      // Back: the photos again, still there.
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await frames(8);
      expect(find.text('AI Analysis in Progress'), findsNothing);
      await check();
      await frames(90);
      expect(find.text('AI Identification Results'), findsOneWidget);
      expect(find.text('81170-02E60'), findsOneWidget);

      // The label comes next; back from it returns to the results.
      await _tap(tester, find.text('Use These Details'));
      expect(find.text('OCR Results'), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      expect(find.text('AI Identification Results'), findsOneWidget);
      await _tap(tester, find.text('Use These Details'));
      expect(find.text('Extracted Information'), findsOneWidget);

      // Then the vehicles; back from them returns to the label.
      await _tap(tester, find.text('Use These Details'));
      expect(find.text('Compatible Vehicles (4)'), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      expect(find.text('Extracted Information'), findsOneWidget);
      await _tap(tester, find.text('Use These Details'));
      // The count follows the ticks.
      for (final count in [3, 4]) {
        await _tap(tester, find.text('Toyota Yaris'));
        expect(find.text('Compatible Vehicles ($count)'), findsOneWidget);
      }
      await _tap(tester, find.text('Toyota Axio'));

      // Last the price; back from it the Yaris is still ticked, as the form
      // shows below.
      await _tap(tester, find.text('Continue Listing'));
      expect(find.text('AI Price Recommendation'), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      expect(find.text('Compatible Vehicles (3)'), findsOneWidget);
      await _tap(tester, find.text('Continue Listing'));
      expect(find.text('Condition: Used'), findsOneWidget);

      await tester.runAsync(() async {
        await tester.tap(find.text('Use Suggested Price'));
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      expect(find.text('Add new part'), findsOneWidget);
      expect(find.text('Headlight (Left)'), findsOneWidget);
      expect(find.text('Toyota'), findsOneWidget);
      expect(find.text('81170-02E60'), findsOneWidget);
      expect(find.text('Headlights'), findsOneWidget);
      expect(find.text('Cover'), findsOneWidget);
      // The catalogue has the Yaris, not the Vitz nor a Corolla of those
      // years; the Axio was unticked.
      expect(find.text('Toyota Yaris (2011–2020)'), findsOneWidget);
      expect(
        find.textContaining('automatically: Toyota Vitz, Toyota Corolla.'),
        findsOneWidget,
      );
      expect(find.text('Used'), findsOneWidget);
      expect(find.text('96.00'), findsOneWidget);
    });

    testWidgets('with the AI: details edited on the results themselves', (
      tester,
    ) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(
          listings: _repo(listings: []),
          initialLocation: '/tabs',
        ),
      );
      await tester.pumpAndSettle();

      Future<void> check() async {
        await tester.runAsync(() async {
          await tester.tap(find.text('Next Step'));
          await Future<void>.delayed(const Duration(milliseconds: 400));
        });
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await _tap(tester, find.text('Plus'));
      await _tap(tester, find.text('Use these photos'));
      await check();
      for (var i = 0; i < 90; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      // The category's name on the pill and in the details.
      expect(find.text('Headlights'), findsNWidgets(2));
      expect(find.text('Not added yet'), findsNWidgets(2));

      // Leaving asks first, then keeps what was there.
      await _tap(tester, find.text('Edit Details'));
      expect(find.text('Edit Part Information'), findsOneWidget);
      expect(find.text('Add new part'), findsNothing);
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'Denso');
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      await _tap(tester, find.text('Keep editing'));
      expect(find.text('Denso'), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      await _tap(tester, find.text('Leave'));
      expect(find.text('Denso'), findsNothing);
      expect(find.text('TOYOTA'), findsOneWidget);

      await _tap(tester, find.text('Edit Details'));
      await tester.enterText(
        _field('e.g. Alternator Valeo – Peugeot 208'),
        'Left headlight',
      );
      await tester.enterText(_field('49.90'), 'abc');
      await _tap(tester, find.text('Save changes'));
      expect(find.text('Enter a price, e.g. 49.90'), findsOneWidget);
      await tester.enterText(_field('49.90'), '75.50');

      // The AI's own details come back; the price is the seller's.
      await _tap(tester, find.byTooltip('Remove Toyota Yaris'));
      await _tap(tester, find.text('Used'));
      await _tap(tester, find.text('Refurbished').last);
      await _tap(tester, find.text('Reset to AI Details'));
      expect(find.text('Left headlight'), findsNothing);
      expect(find.text('Used'), findsOneWidget);
      expect(find.byTooltip('Remove Toyota Yaris'), findsOneWidget);
      expect(find.text('75.50'), findsOneWidget);
      await tester.enterText(
        _field('e.g. Alternator Valeo – Peugeot 208'),
        'Left headlight',
      );
      await _tap(tester, find.byTooltip('Increase quantity'));
      await _tap(tester, find.byTooltip('Increase quantity'));
      await _tap(tester, find.byTooltip('Decrease quantity'));
      await tester.enterText(
        _field('e.g. 1st floor - left shelf B2'),
        'Shelf A1',
      );
      await _tap(tester, find.byTooltip('Remove Toyota Vitz'));
      await _tap(tester, find.text('Headlights').last);
      await _tap(tester, find.text('Alternators'));
      await _tap(tester, find.text('Edit photos'));
      await _tap(tester, find.text('Use these photos'));
      await check();
      await _tap(tester, find.text('Save changes'));

      // Still the results, now with the changes.
      expect(find.text('AI Identification Results'), findsOneWidget);
      expect(find.text('Left headlight'), findsNWidgets(2));
      expect(find.text('Alternators'), findsNWidgets(2));
      expect(find.text('€75.50'), findsOneWidget);
      expect(find.text('Shelf A1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Not added yet'), findsNothing);
      expect(
        find.text('Toyota Axio, Toyota Corolla, Toyota Yaris'),
        findsOneWidget,
      );

      // Kept when coming back from the next page, and on to the form.
      await _tap(tester, find.text('Use These Details'));
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      expect(find.text('€75.50'), findsOneWidget);
      await _tap(tester, find.text('Use These Details'));

      // The label's values are edited in place too.
      await _tap(tester, find.text('Edit Manually'));
      await tester.enterText(_field('e.g. 27060-0D120'), '');
      await _tap(tester, find.text('Save changes'));
      expect(find.text('Enter the OEM / part number'), findsOneWidget);
      // Resetting brings the label's values and clears the error.
      expect(find.text('Left headlight'), findsWidgets);
      await _tap(tester, find.text('Reset to AI Details'));
      expect(find.text('Enter the OEM / part number'), findsNothing);
      expect(find.text('81170-02E60'), findsOneWidget);
      expect(find.text('Headlamp Assembly (Left)'), findsOneWidget);
      // Leaving asks first, and keeps the seller's name for the part.
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      await _tap(tester, find.text('Leave'));
      expect(find.text('OCR Results'), findsOneWidget);
      expect(find.text('Headlamp Assembly (Left)'), findsNothing);
      await _tap(tester, find.text('Edit Manually'));
      expect(find.text('Edit Part Information'), findsOneWidget);
      await tester.enterText(_field('e.g. 27060-0D120'), '81170-02E61');
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'Koito');
      await _tap(tester, find.text('Save changes'));
      expect(find.text('OCR Results'), findsOneWidget);
      expect(find.text('81170-02E61'), findsOneWidget);

      // The phone's back button keeps them as well.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('AI Identification Results'), findsOneWidget);
      expect(find.text('81170-02E61'), findsOneWidget);
      expect(find.text('Koito'), findsOneWidget);
      expect(find.text('Left headlight'), findsNWidgets(2));
      await _tap(tester, find.text('Use These Details'));
      await _tap(tester, find.text('Use These Details'));
      expect(find.text('Compatible Vehicles (3)'), findsOneWidget);

      // Edited in place: remove, add from the catalogue, or start again.
      await _tap(tester, find.text('Edit Compatibility'));
      await _tap(tester, find.byTooltip('Remove Toyota Axio'));
      expect(find.text('Compatible Vehicles (2)'), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      await _tap(tester, find.text('Leave'));
      expect(find.text('Toyota Axio'), findsOneWidget);
      expect(find.text('Compatible Vehicles (3)'), findsOneWidget);

      await _tap(tester, find.text('Edit Compatibility'));
      await _tap(tester, find.text('Reset to AI Details'));
      expect(find.text('Toyota Vitz'), findsOneWidget);
      for (final name in ['Vitz', 'Axio', 'Corolla', 'Yaris']) {
        await _tap(tester, find.byTooltip('Remove Toyota $name'));
      }
      expect(find.textContaining('No vehicles yet'), findsOneWidget);
      await _tap(tester, find.text('Add vehicles'));
      await _tap(tester, find.text('Peugeot'));
      await _tap(tester, find.textContaining('208'));
      await _tap(tester, find.text('Done (1)'));
      expect(find.text('Peugeot 208'), findsOneWidget);
      expect(find.text('Compatible Vehicles (1)'), findsOneWidget);
      await _tap(tester, find.text('Save changes'));
      expect(find.text('Added by you'), findsOneWidget);

      // Kept when going back and forth.
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      expect(find.text('OCR Results'), findsOneWidget);
      await _tap(tester, find.text('Use These Details'));
      expect(find.text('Peugeot 208'), findsOneWidget);

      // A price of their own, starting from the one entered before.
      await _tap(tester, find.text('Continue Listing'));
      await _tap(tester, find.text('Set My Own Price'));
      expect(find.text('75.50'), findsOneWidget);
      await tester.enterText(_field('96.00'), '0');
      await _tap(tester, find.text('Use My Price'));
      expect(find.text('Enter a price, e.g. 49.90'), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      expect(find.text('Use Suggested Price'), findsOneWidget);
      await _tap(tester, find.text('Set My Own Price'));
      await tester.enterText(_field('96.00'), '82.50');
      await tester.runAsync(() async {
        await tester.tap(find.text('Use My Price'));
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      expect(find.text('Add new part'), findsOneWidget);
      for (final text in [
        'Left headlight',
        '81170-02E61',
        'Koito',
        'Alternators',
        '82.50',
        'Shelf A1',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      expect(find.text('Peugeot 208 (2012–2019)'), findsOneWidget);
      expect(find.byTooltip('Remove photo'), findsNWidgets(2));
    });

    testWidgets('by hand: the photos never go to the AI', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(
          listings: _repo(listings: []),
          initialLocation: AppRoutes.sellerNewListing,
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Add photos'));
      await _tap(tester, find.text('Use these photos'));
      await tester.runAsync(() async {
        await tester.tap(find.text('Next Step'));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pumpAndSettle();
      expect(find.text('AI Analysis in Progress'), findsNothing);
      expect(find.text('Cover'), findsOneWidget);
    });

    testWidgets('not verified yet: kept as a draft, and why', (tester) async {
      _setSize(tester);
      final listings = _repo(listings: [], verified: false);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: AppRoutes.sellerNewListing),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        _field('e.g. Alternator Valeo – Peugeot 208'),
        'Alternateur Valeo 208',
      );
      await choose(tester, 'Alternators');
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'Valeo');
      await tester.enterText(_field('e.g. 27060-0D120'), '27060-0D120');
      await choose(tester, 'Used');
      await tester.enterText(_field('49.90'), '129,90');
      await tester.enterText(
        _field("Condition, mileage, what's included, any marks…"),
        'Alternateur testé sur banc, démonté d’une 208.',
      );
      await _tap(tester, find.text('Add vehicles'));
      await _tap(tester, find.text('Peugeot'));
      await _tap(tester, find.text('208'));
      await _tap(tester, find.text('Done (1)'));
      await _tap(tester, find.text('Add photos'));
      await _tap(tester, find.text('Use these photos'));
      await tester.runAsync(() async {
        await tester.tap(find.text('Next Step'));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pump();

      await _tap(tester, find.text('List part on Thriio'));

      expect(
        find.text(
          'Saved as a draft. You can publish once your seller account is '
          'verified. Your draft is saved.',
        ),
        findsOneWidget,
      );
      expect(find.text('Edit listing'), findsOneWidget);
      final saved = (await listings.list()).single;
      expect(saved.status, ListingStatus.draft);
      expect(saved.photos, hasLength(1));
      expect(saved.missing, isEmpty);
    });

    testWidgets('leaving after typing asks first', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(_app(listings: _repo(listings: [])));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Add a part'));

      await tester.enterText(
        _field('e.g. Alternator Valeo – Peugeot 208'),
        'Alternateur',
      );
      await tester.pump();
      await _tap(tester, find.byTooltip('Back'));
      expect(find.text('Leave without saving?'), findsOneWidget);
      await _tap(tester, find.text('Leave'));
      expect(find.text('No listings yet'), findsOneWidget);
    });
  });

  group('Writing a listing', () {
    testWidgets('from a draft to a part on sale', (tester) async {
      _setSize(tester);
      final listings = _repo(
        listings: [
          const SellerListing(
            id: 'l-new',
            title: 'Alternateur Valeo',
            status: ListingStatus.draft,
          ),
        ],
      );
      final picker = _Picker();
      await tester.pumpWidget(
        _app(
          listings: listings,
          picker: picker,
          initialLocation: AppRoutes.sellerListing('l-new'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit listing'), findsOneWidget);
      expect(find.text('Draft'), findsOneWidget);

      // Publishing too early points at everything that is missing.
      await _tap(tester, find.text('Publish'));
      expect(
        find.text('Complete the highlighted fields to publish.'),
        findsOneWidget,
      );
      expect(find.text('Add at least one photo'), findsOneWidget);
      expect(find.text('Choose a category'), findsWidgets);
      expect(find.text('Choose the condition'), findsOneWidget);
      expect(find.text('Add at least one vehicle'), findsOneWidget);
      expect(find.text('Enter a price, e.g. 49.90'), findsOneWidget);
      expect(find.text('At least 20 characters'), findsOneWidget);
      expect(find.text('Enter the brand'), findsOneWidget);
      expect(find.text('Enter the OEM / part number'), findsOneWidget);
      expect(find.text('From'), findsNothing);
      expect((await listings.list()).single.status, ListingStatus.draft);

      // A photo from the gallery becomes the cover.
      await _tap(tester, find.text('Add photos'));
      await _tap(tester, find.text('Choose from the gallery'));
      expect(picker.asked.last, (ListingPhotoSource.gallery, maxListingPhotos));
      expect(find.text('Cover'), findsOneWidget);

      await _tap(tester, find.text('Choose a category').first);
      await _tap(tester, find.text('Alternators'));
      expect(find.text('Alternators'), findsOneWidget);

      await _tap(tester, find.text('Used'));
      await tester.enterText(
        _field("Condition, mileage, what's included, any marks…"),
        'Alternateur testé sur banc, démonté d’une 208.',
      );
      await tester.enterText(_field('49.90'), '129,90');
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'Valeo');
      await tester.enterText(_field('e.g. 27060-0D120'), '27060-0D120');

      await _tap(tester, find.text('Add vehicles'));
      await _tap(tester, find.text('Peugeot'));
      await _tap(tester, find.text('208'));
      await _tap(tester, find.text('Done (1)'));
      expect(find.text('Peugeot 208 (2012–2019)'), findsOneWidget);

      await _tap(tester, find.text('Publish'));

      expect(find.text('Your part is on sale'), findsOneWidget);
      expect(find.text('On sale'), findsOneWidget);
      expect(find.text('Take off sale to edit'), findsOneWidget);
      final saved = (await listings.list()).single;
      expect(saved.status, ListingStatus.published);
      expect(saved.priceCents, 12990);
      expect(saved.condition, ListingCondition.used);
      expect(saved.categoryId, 'cat-alternators');
      expect(saved.fitments.single.modelId, 'model-208');
      expect((saved.brand, saved.oemNumber), ('Valeo', '27060-0D120'));
      expect(saved.photos, hasLength(1));

      // Back to a draft to change it.
      await _tap(tester, find.text('Take off sale to edit'));
      expect(find.text('Publish'), findsOneWidget);
      expect((await listings.list()).single.status, ListingStatus.draft);
    });

    testWidgets('an unverified seller is told why it waits', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(
          listings: _repo(listings: [_complete], verified: false),
          initialLocation: AppRoutes.sellerListing(_complete.id),
        ),
      );
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Publish'));
      expect(find.text('Verification first'), findsOneWidget);
      await _tap(tester, find.text('See verification'));
      expect(find.text('Status page'), findsOneWidget);
    });

    testWidgets('leaving with unsaved changes asks first', (tester) async {
      _setSize(tester);
      final listings = _repo(listings: [_complete]);
      await tester.pumpWidget(_app(listings: listings));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(_complete.title));

      await tester.enterText(
        find.byType(TextFormField).first,
        'Alternateur Valeo 208 testé',
      );
      await tester.pump();
      await _tap(tester, find.byTooltip('Back'));
      expect(find.text('Leave without saving?'), findsOneWidget);
      await _tap(tester, find.text('Keep editing'));
      expect(find.text('Edit listing'), findsOneWidget);

      await _tap(tester, find.text('Save draft'));
      expect(find.text('Draft saved'), findsOneWidget);
      expect(
        (await listings.get(_complete.id)).title,
        'Alternateur Valeo 208 testé',
      );

      // Saved: nothing to lose any more.
      await _tap(tester, find.byTooltip('Back'));
      expect(find.text('My listings'), findsOneWidget);
    });

    testWidgets('a draft can be archived after a confirmation', (tester) async {
      _setSize(tester);
      final listings = _repo(listings: [_complete]);
      await tester.pumpWidget(
        _app(
          listings: listings,
          initialLocation: AppRoutes.sellerListing(_complete.id),
        ),
      );
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Archive'));
      expect(find.text('Archive this listing?'), findsOneWidget);
      await _tap(tester, find.text('Archive').last);

      expect(find.text('Listing archived'), findsOneWidget);
      expect((await listings.get(_complete.id)).status, ListingStatus.archived);
    });

    for (final (width, locale, scale) in [
      (320.0, const Locale('fr'), 1.3),
      (390.0, const Locale('en'), 1.0),
    ]) {
      testWidgets('no overflow at $width px, ${locale.languageCode}, '
          'text x$scale', (tester) async {
        _setSize(tester, Size(width, 3400));
        await tester.pumpWidget(
          _app(
            listings: _repo(
              listings: [
                _complete,
                ...FakeSellerListingsRepository.sampleListings(),
              ],
            ),
            locale: locale,
            textScale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await _tap(tester, find.text(_complete.title));
        expect(tester.takeException(), isNull);

        await _tap(
          tester,
          find.text(
            locale.languageCode == 'fr'
                ? 'Ajouter des véhicules'
                : 'Add vehicles',
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('add new part fits at $width px, ${locale.languageCode}, '
          'text x$scale', (tester) async {
        _setSize(tester, Size(width, 3400));
        await tester.pumpWidget(
          _app(
            listings: _repo(listings: []),
            initialLocation: AppRoutes.sellerNewListing,
            locale: locale,
            textScale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // With every error showing.
        await _tap(
          tester,
          find.text(
            locale.languageCode == 'fr'
                ? 'Publier sur Thriio'
                : 'List part on Thriio',
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
