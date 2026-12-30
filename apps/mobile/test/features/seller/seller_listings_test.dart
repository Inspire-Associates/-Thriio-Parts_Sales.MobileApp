import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart'
    show ImagePickerPlatform, MultiImagePickerOptions;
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
import 'package:thriio/features/seller/ai_scan/presentation/screens/photo_upload_screen.dart'
    show PartPhoto;
import 'package:thriio/features/seller/ai_scan/presentation/screens/vehicle_compatibility_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/widgets/ai_top_bar.dart';
import 'package:thriio/features/seller/listings/presentation/ai_add_part_flow.dart';
import 'package:thriio/features/seller/dashboard/data/seller_dashboard_repository.dart';
import 'package:thriio/features/seller/dashboard/presentation/providers/seller_dashboard_providers.dart';
import 'package:thriio/features/seller/listings/data/listing_catalogue_repository.dart';
import 'package:thriio/features/seller/ai_scan/domain/part_packaging.dart';
import 'package:thriio/features/seller/ai_scan/presentation/widgets/packaging_fields.dart';
import 'package:thriio/features/seller/registration/presentation/widgets/seller_ui.dart'
    show SellerScaffold;
import 'package:thriio/features/seller/listings/data/seller_listings_repository.dart';
import 'package:thriio/features/seller/listings/domain/listing_catalogue.dart';
import 'package:thriio/features/seller/listings/domain/seller_listing.dart';
import 'package:thriio/features/seller/listings/presentation/providers/seller_listings_providers.dart';
import 'package:thriio/features/seller/listings/presentation/screens/add_part_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/ai_packaging_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/listing_preview_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/listing_published_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/ai_publish_screen.dart';
import 'package:thriio/features/seller/ai_scan/domain/ai_identification.dart';
import 'package:thriio/features/seller/listings/presentation/screens/listing_editor_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/new_listing_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/part_photo_review_screen.dart';
import 'package:thriio/features/seller/listings/presentation/screens/seller_listings_screen.dart';
import 'package:thriio/features/seller/listings/presentation/widgets/listing_widgets.dart'
    show ListingPicture;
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
  packaging: PartPackaging(
    lengthCm: 56,
    widthCm: 28,
    heightCm: 25,
    weightKg: 4.8,
    options: {PackingOption.standard},
  ),
);

Widget _page(String label) => Scaffold(body: Center(child: Text(label)));

Widget _app({
  required FakeSellerListingsRepository listings,
  _Picker? picker,
  // Of the part on the published page, when the test starts there.
  AiIdentification? found,
  String initialLocation = AppRoutes.sellerListings,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.sellerListings,
        builder: (_, _) => const SellerListingsScreen(
          topBar: AiTopBar(logo: SizedBox()),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerNewListing,
        builder: (_, state) =>
            NewListingScreen(prefill: state.extra as NewListingPrefill?),
      ),
      GoRoute(
        path: AppRoutes.sellerAddPart,
        builder: (_, _) => const AddPartScreen(logo: SizedBox(width: 110)),
      ),
      GoRoute(
        path: AppRoutes.sellerPhotoUpload,
        builder: (context, state) => PartPhotoReviewScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: (state.extra as PhotoReviewRequest).photos,
          initialResults: (state.extra as PhotoReviewRequest).results,
          initialPrimaryId: (state.extra as PhotoReviewRequest).primaryId,
          confirmLeave: (state.extra as PhotoReviewRequest).confirmLeave,
        ),
      ),
      GoRoute(
        path: '/tabs',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () => startAddPart(context),
            child: const Text('Plus'),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerAiAnalysis,
        builder: (context, state) => SimulatedAiAnalysis(
          photos: state.extra! as List<PartPhoto>,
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
            onEditVehicles: (request) => context.push<AiResultsRequest>(
              AppRoutes.sellerCompatibility,
              extra: request,
            ),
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
            onBack: (request) => context.pop(request),
            onDone: (request) => context.pop(request),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sellerPackaging,
        builder: (context, state) => AiPackagingScreen(
          topBar: const AiTopBar(logo: SizedBox()),
          request: state.extra! as AiResultsRequest,
          onAnswer: (answer) => context.pop(answer),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerPriceRecommendation,
        builder: (context, state) => AiPublishScreen(
          topBar: const AiTopBar(logo: SizedBox()),
          request: state.extra! as AiResultsRequest,
          onBack: (request) => context.pop(request),
          onAnswer: (answer) => context.pop(answer),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerListingPreview,
        builder: (context, state) => ListingPreviewScreen(
          topBar: const AiTopBar(logo: SizedBox()),
          request: state.extra! as ListingPreviewRequest,
          onAnswer: (answer) => context.pop(answer),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerListingPattern,
        builder: (_, state) => ListingEditorScreen(
          id: state.pathParameters['id']!,
          topBar: const AiTopBar(logo: SizedBox()),
          found: state.extra as AiIdentification?,
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerListingPublishedPattern,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ListingPublishedScreen(
            id: id,
            logo: const SizedBox(width: 110, height: 34),
            found: found ?? state.extra as AiIdentification?,
            onView: () => context.push(
              AppRoutes.sellerListingView(id),
              extra: found ?? state.extra,
            ),
            onEdit: () => context.push(
              AppRoutes.sellerListing(id),
              extra: found ?? state.extra,
            ),
            onAddAnother: () => addAnotherPart(context),
            onMyListings: () => context.go(AppRoutes.sellerListings),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sellerListingViewPattern,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return SavedListingPreviewScreen(
            id: id,
            topBar: AiTopBar(
              logo: const SizedBox(),
              onBack: () => context.pop(),
            ),
            found: state.extra as AiIdentification?,
            onEdit: () => context.push(
              AppRoutes.sellerListing(id),
              extra: state.extra,
            ),
          );
        },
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

/// One part on sale; remembers its changes, and fails when told to.
class _Sale extends FakeSellerListingsRepository {
  _Sale({
    this.failUpdate = false,
    this.failPublish = false,
    this.loseUnpublish = false,
  }) : super(
         listings: [_complete.copyWith(status: ListingStatus.published)],
         delay: Duration.zero,
       );

  final bool failUpdate;
  bool failPublish;

  /// The first one works, but its answer never arrives.
  bool loseUnpublish;
  final List<ListingChanges> changes = [];

  static const _network = ListingFailure(ListingFailureReason.network);

  @override
  Future<SellerListing> unpublish(String id) async {
    final listing = await super.unpublish(id);
    if (!loseUnpublish) return listing;
    loseUnpublish = false;
    throw _network;
  }

  @override
  Future<SellerListing> update(String id, ListingChanges changes) {
    if (failUpdate) throw _network;
    this.changes.add(changes);
    return super.update(id, changes);
  }

  @override
  Future<SellerListing> publish(String id) {
    if (failPublish) throw _network;
    return super.publish(id);
  }
}

/// The phone's gallery, with one photo.
class _Gallery extends ImagePickerPlatform {
  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async => [
    XFile.fromData(
      Uint8List.fromList(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
        ),
      ),
      name: 'part.jpg',
    ),
  ];
}

/// Every photo is blurry.
class _BlurryRepository extends FakeSellerListingsRepository {
  _BlurryRepository() : super(listings: [], delay: Duration.zero);

  @override
  Future<List<List<String>>> checkPhotoQuality(List<PhotoFile> photos) async =>
      [
        for (final _ in photos) const ['blurry'],
      ];
}

/// The parcel: its three sizes and the weight, in cm and kg.
Future<void> _enterManualParcel(WidgetTester tester) async {
  for (final (label, text) in [
    ('Length', '56'),
    ('Width', '28'),
    ('Height', '25'),
    ('Weight', '4.8'),
  ]) {
    final field = find
        .descendant(
          of: find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.label == label,
          ),
          matching: find.byType(TextFormField),
        )
        .first;
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await tester.pump();
  }
}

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
  'packageLengthMm': 560,
  'packageWidthMm': 280,
  'packageHeightMm': 250,
  'packageWeightG': 4800,
  'packingOptions': ['STANDARD'],
  'handlingNotes': '',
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
          ListingField.packaging,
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

      expect(find.text('My Inventory'), findsOneWidget);
      expect(find.text('All (6)'), findsOneWidget);
      expect(find.text('Live (2)'), findsOneWidget);
      expect(find.text('Draft (2)'), findsOneWidget);
      expect(find.text('Sold (2)'), findsOneWidget);
      // No reserved or archived listings: no chip for them.
      expect(find.textContaining('Archived'), findsNothing);
      expect(find.text('Filtre à huile Toyota Corolla'), findsOneWidget);
      expect(find.text('€18.90'), findsOneWidget);
      expect(find.text('Ready to publish'), findsOneWidget);

      await _tap(tester, find.text('Draft (2)'));
      expect(find.text('Alternateur Peugeot 208'), findsOneWidget);
      expect(find.text('Filtre à huile Toyota Corolla'), findsNothing);

      await _tap(tester, find.text('Alternateur Peugeot 208'));
      expect(find.text('Edit Part Information'), findsOneWidget);
    });

    testWidgets('a sold part can only be looked at', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(_app(listings: _repo()));
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Phare avant gauche Renault Clio'));

      expect(find.text('Listing'), findsOneWidget);
      expect(find.textContaining('Sold. It stays here'), findsOneWidget);
      expect(find.text('Publish'), findsNothing);
      expect(find.text('Edit Listing'), findsNothing);
      expect(find.byType(TextFormField), findsNothing);
      await _tap(tester, find.byTooltip('Back'));
      expect(find.text('My Inventory'), findsOneWidget);
    });

    testWidgets('no listings yet: an invitation to add one', (tester) async {
      _setSize(tester, const Size(390, 900));
      await tester.pumpWidget(_app(listings: _repo(listings: [])));
      await tester.pumpAndSettle();

      expect(find.text('No listings yet'), findsOneWidget);
      // The same page as the "+".
      await _tap(tester, find.text('Add New Listing'));
      expect(find.text('AI mode'), findsOneWidget);
      expect(find.text('Manual'), findsOneWidget);
    });

    Finder menuOf(String title) => find.descendant(
      of: find.ancestor(
        of: find.text(title),
        matching: find.byWidgetPredicate((widget) => widget.key is ValueKey),
      ).first,
      matching: find.byTooltip('More actions'),
    );

    Future<FakeSellerListingsRepository> open(
      WidgetTester tester, {
      FakeSellerListingsRepository? listings,
    }) async {
      final repository = listings ?? _repo();
      _setSize(tester, const Size(390, 1400));
      await tester.pumpWidget(_app(listings: repository));
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('search by name, brand or part number', (tester) async {
      await open(tester);
      Future<void> search(String text, List<String> found) async {
        await tester.enterText(find.byType(TextField), text);
        await tester.pumpAndSettle();
        for (final title in [
          'Filtre à huile Toyota Corolla',
          'Filtre à air Honda Vezel',
          'Rétroviseur droit Suzuki Swift',
        ]) {
          expect(
            find.text(title),
            found.contains(title) ? findsOneWidget : findsNothing,
            reason: '"$text": $title',
          );
        }
      }

      // Accents, case, and the way a number is spaced don't matter.
      await search('retroviseur', ['Rétroviseur droit Suzuki Swift']);
      await search('HONDA filtre', ['Filtre à air Honda Vezel']);
      await search('90915 yzze1', ['Filtre à huile Toyota Corolla']);
      await search('xyz', []);
      expect(find.text('No parts found'), findsOneWidget);
      await _tap(tester, find.text('Show all parts'));
      expect(find.text('Filtre à air Honda Vezel'), findsOneWidget);
      expect(find.text('Rétroviseur droit Suzuki Swift'), findsOneWidget);
    });

    /// The samples on screen, from top to bottom, by one word of their name.
    List<String> order(WidgetTester tester) {
      final tops = {
        for (final (word, title) in [
          ('oil', 'Filtre à huile Toyota Corolla'),
          ('alternator', 'Alternateur Peugeot 208'),
          ('mirror', 'Rétroviseur droit Suzuki Swift'),
          ('air', 'Filtre à air Honda Vezel'),
          ('headlight', 'Phare avant gauche Renault Clio'),
          ('plugs', 'Bougies d’allumage (lot de 4)'),
        ])
          if (find.text(title).evaluate().isNotEmpty)
            word: tester.getTopLeft(find.text(title)).dy,
      };
      return tops.keys.toList()..sort((a, b) => tops[a]!.compareTo(tops[b]!));
    }

    for (final (label, expected) in [
      ('Newest', ['oil', 'alternator', 'mirror', 'air', 'headlight', 'plugs']),
      (
        'Lowest price',
        ['oil', 'air', 'headlight', 'plugs', 'mirror', 'alternator'],
      ),
      (
        'Highest price',
        ['alternator', 'mirror', 'plugs', 'headlight', 'air', 'oil'],
      ),
      // On sale first, then drafts; sold ones have no stock to run out of.
      (
        'Lowest stock',
        ['air', 'oil', 'alternator', 'mirror', 'headlight', 'plugs'],
      ),
      ('New', ['oil', 'air', 'plugs']),
      ('Used', ['alternator', 'mirror', 'headlight']),
      ('Refurbished', <String>[]),
    ]) {
      testWidgets('filter: $label, also when the sheet is just closed', (
        tester,
      ) async {
        await open(tester);
        await _tap(tester, find.byTooltip('Sort and filter'));
        await _tap(tester, find.widgetWithText(ChoiceChip, label));
        expect(find.text('Show parts (${expected.length})'), findsOneWidget);
        // Beside the sheet, not on its button.
        await tester.tapAt(const Offset(195, 10));
        await tester.pumpAndSettle();
        expect(find.byType(ChoiceChip), findsNothing);
        expect(order(tester), expected);
        expect(find.text('All (${expected.length})'), findsOneWidget);
      });
    }

    testWidgets('two choices together, then taken off one by one', (
      tester,
    ) async {
      await open(tester);
      await _tap(tester, find.byTooltip('Sort and filter'));
      await _tap(tester, find.text('Lowest price'));
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Used'));
      await _tap(tester, find.text('Show parts (3)'));
      expect(order(tester), ['headlight', 'mirror', 'alternator']);
      expect(find.text('Live (0)'), findsOneWidget);
      expect(find.text('Draft (2)'), findsOneWidget);

      await _tap(tester, find.text('Condition: Used'));
      expect(order(tester).first, 'oil');
      expect(order(tester), hasLength(6));
      await _tap(tester, find.text('Lowest price'));
      expect(order(tester).last, 'plugs');
      expect(find.byTooltip('Remove this filter'), findsNothing);
    });

    testWidgets('a new order is shown from its top', (tester) async {
      await open(tester);
      tester.view.physicalSize = const Size(390, 700);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -150));
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip('Sort and filter'));
      await _tap(tester, find.text('Highest price'));
      await _tap(tester, find.text('Show parts (6)'));
      expect(find.text('My Inventory').hitTestable(), findsOneWidget);
      expect(order(tester).first, 'alternator');
    });

    testWidgets('the menu: off sale, on sale again, and archived', (
      tester,
    ) async {
      final listings = await open(
        tester,
        listings: _repo(
          listings: [_complete.copyWith(status: ListingStatus.published)],
        ),
      );
      Future<ListingStatus> status() async =>
          (await listings.get(_complete.id)).status;

      await _tap(tester, menuOf(_complete.title));
      expect(find.text('Publish'), findsNothing);
      await _tap(tester, find.text('Take off sale'));
      expect(await status(), ListingStatus.draft);
      expect(find.text('Draft (1)'), findsOneWidget);
      expect(find.text('Ready to publish'), findsOneWidget);

      await _tap(tester, menuOf(_complete.title));
      expect(find.text('Take off sale'), findsNothing);
      await _tap(tester, find.text('Publish'));
      expect(await status(), ListingStatus.published);

      await _tap(tester, menuOf(_complete.title));
      await _tap(tester, find.text('Archive'));
      expect(find.text('Archive this listing?'), findsOneWidget);
      await _tap(tester, find.text('Cancel'));
      expect(await status(), ListingStatus.published);

      await _tap(tester, menuOf(_complete.title));
      await _tap(tester, find.text('Archive'));
      await _tap(tester, find.text('Archive').last);
      expect(await status(), ListingStatus.archived);
      expect(find.text('Listing archived'), findsOneWidget);
      expect(find.text('Archived (1)'), findsOneWidget);
    });

    testWidgets('the menu: view, edit, and what a sold part offers', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Sold on: 28 Nov 2026'), findsNWidgets(2));
      await _tap(tester, menuOf('Phare avant gauche Renault Clio'));
      expect(find.text('View Listing'), findsOneWidget);
      expect(find.text('Edit Listing'), findsNothing);
      expect(find.text('Archive'), findsNothing);
      await _tap(tester, find.text('View Listing'));
      expect(find.textContaining('Sold. It stays here'), findsOneWidget);
      await _tap(tester, find.byTooltip('Back'));

      await _tap(tester, menuOf('Rétroviseur droit Suzuki Swift'));
      // Not finished yet.
      expect(find.text('Publish'), findsNothing);
      await _tap(tester, find.text('Edit Listing'));
      expect(find.text('Edit Part Information'), findsOneWidget);
    });

    testWidgets('an unverified seller is told why it stays a draft', (
      tester,
    ) async {
      await open(tester, listings: _repo(verified: false));
      await _tap(tester, menuOf('Alternateur Peugeot 208'));
      await _tap(tester, find.text('Publish'));
      expect(find.textContaining('once your seller account'), findsOneWidget);
      expect(find.text('Draft (2)'), findsOneWidget);
    });
  });

  group('Listing Published!', () {
    Future<void> open(
      WidgetTester tester, {
      ListingStatus status = ListingStatus.published,
      Size size = const Size(390, 844),
      Locale locale = const Locale('en'),
      double textScale = 1,
      List<ListingPhoto>? photos,
    }) async {
      _setSize(tester, size);
      await tester.pumpWidget(
        _app(
          listings: _repo(
            listings: [_complete.copyWith(status: status, photos: photos)],
          ),
          initialLocation: AppRoutes.sellerListingPublished('l-ready'),
          locale: locale,
          textScale: textScale,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the part, without what the app can\'t do', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Listing Published!'), findsOneWidget);
      expect(find.text('Live'), findsOneWidget);
      expect(find.text('Alternateur Valeo 208'), findsOneWidget);
      expect(find.text('€129'), findsOneWidget);
      expect(find.text('Promote'), findsNothing);
      expect(find.text('Share'), findsNothing);
    });

    for (final (size, scale) in [
      (const Size(390, 844), 1.0),
      (const Size(320, 568), 1.6),
    ]) {
      testWidgets('shows every photo: $size, text x$scale', (tester) async {
        await open(
          tester,
          size: size,
          textScale: scale,
          photos: [
            for (var i = 1; i <= 6; i++)
              ListingPhoto(id: 'p$i', url: '/media/listings/$i.webp'),
          ],
        );
        expect(tester.takeException(), isNull);
        String large() => tester
            .widget<ListingPicture>(find.byType(ListingPicture).first)
            .photo!
            .id;
        expect(large(), 'p1');
        await _tap(tester, find.bySemanticsLabel('Photo 3'));
        expect(large(), 'p3');
        // More than fit in the row: they scroll.
        await tester.drag(find.bySemanticsLabel('Photo 3'), const Offset(-200, 0));
        await tester.pumpAndSettle();
        await _tap(tester, find.bySemanticsLabel('Photo 6'));
        expect(large(), 'p6');
      });
    }

    testWidgets('its buttons', (tester) async {
      await open(tester);
      await _tap(tester, find.text('View Listing'));
      expect(find.text('Listing Preview'), findsOneWidget);
      expect(find.text('Alternateur Valeo 208'), findsWidgets);
      // On sale already.
      expect(find.text('Publish Listing'), findsNothing);
      await _tap(tester, find.text('Edit Listing'));
      expect(find.text('Edit Part Information'), findsOneWidget);
      // Back to the preview, then to the published page.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Listing Preview'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Add Another Part'));
      expect(find.byType(AddPartScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('My Inventory'), findsOneWidget);
    });

    testWidgets('edit, and my listings', (tester) async {
      await open(tester);
      await _tap(tester, find.text('Go to My Listings'));
      expect(find.text('My Inventory'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await open(tester);
      await _tap(tester, find.text('Edit Listing'));
      expect(find.text('Edit Part Information'), findsOneWidget);
    });

    testWidgets('a part kept as a draft opens in the editor', (tester) async {
      await open(tester, status: ListingStatus.draft);
      expect(find.text('Listing Published!'), findsNothing);
      expect(find.text('Edit Part Information'), findsOneWidget);
    });

    for (final (size, language, scale) in [
      (const Size(320, 568), 'fr', 1.6),
      (const Size(390, 844), 'fr', 1.0),
      (const Size(844, 390), 'en', 1.3),
      (const Size(820, 1180), 'en', 1.0),
    ]) {
      testWidgets('fits $size, $language, text x$scale', (tester) async {
        await open(
          tester,
          size: size,
          locale: Locale(language),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(ListingPublishedScreen), findsOneWidget);
      });
    }
  });

  group('Edit Part Information', () {
    const found = AiIdentification(
      title: 'Alternator',
      partName: 'Alternator',
      category: 'Alternators',
      categorySlug: 'alternators',
      confidence: 0.94,
      brand: 'Bosch',
      oemNumber: '0124525112',
      condition: ListingCondition.used,
      description: 'Used alternator in good condition, tested.',
    );
    const name = 'Alternateur Valeo 208';

    Future<_Sale> open(
      WidgetTester tester, {
      AiIdentification? found,
      _Sale? listings,
      Size size = const Size(390, 1400),
      Locale locale = const Locale('en'),
      double textScale = 1,
    }) async {
      final repository = listings ?? _Sale();
      _setSize(tester, size);
      await tester.pumpWidget(
        _app(
          listings: repository,
          found: found,
          initialLocation: AppRoutes.sellerListingPublished('l-ready'),
          locale: locale,
          textScale: textScale,
        ),
      );
      await tester.pumpAndSettle();
      await _tap(
        tester,
        find.text(
          lookupAppLocalizations(locale).previewEdit,
          skipOffstage: false,
        ),
      );
      expect(find.byType(ListingEditorScreen), findsOneWidget);
      return repository;
    }

    testWidgets('saves only what changed, and stays on sale', (tester) async {
      final listings = await open(tester);
      expect(find.text('AI Generated (Editable)'), findsNothing);
      await tester.enterText(_field(name), 'Alternateur Valeo 150A');
      await tester.pumpAndSettle();
      await _tap(tester, find.byIcon(Icons.add_rounded).first);
      await _tap(tester, find.text('Save Changes'));

      final sent = listings.changes.single;
      expect(sent.title, 'Alternateur Valeo 150A');
      expect(sent.quantity, 2);
      expect(sent.description, isNull);
      expect(sent.categoryId, isNull);
      expect(sent.brand, isNull);
      expect((await listings.get('l-ready')).status, ListingStatus.published);
      // Back on the published page, which now says so, with the new name.
      expect(find.text('Listing Updated!'), findsOneWidget);
      expect(find.text('Listing Published!'), findsNothing);
      expect(find.text('Edit Listing'), findsNothing);
      expect(find.text('Alternateur Valeo 150A'), findsOneWidget);
      expect(
        find.text('Changes saved. Your part is on sale.'),
        findsOneWidget,
      );
    });

    for (final (size, language, scale) in [
      (const Size(390, 844), 'en', 1.0),
      (const Size(320, 568), 'fr', 1.6),
    ]) {
      testWidgets('edited again from View Listing: $size, $language', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(Locale(language));
        final listings = await open(
          tester,
          size: size,
          locale: Locale(language),
          textScale: scale,
        );
        for (final (old, now) in [(name, 'Alternateur A'), ('Alternateur A', 'Alternateur B')]) {
          await tester.ensureVisible(_field(old));
          await tester.enterText(_field(old), now);
          await tester.pumpAndSettle();
          await _tap(tester, find.text(l10n.editPartSave));
          if (now == 'Alternateur B') break;
          // Hidden pages are not found: this is the updated page.
          expect(find.text(l10n.updatedTitle), findsOneWidget);
          await _tap(tester, find.text(l10n.updatedViewHint));
          await _tap(tester, find.text(l10n.previewEdit));
        }
        expect(tester.takeException(), isNull);
        expect((await listings.get('l-ready')).title, 'Alternateur B');
        // Back on the listing, with the last name.
        expect(find.byType(SavedListingPreviewScreen), findsOneWidget);
        expect(find.text('Alternateur B'), findsWidgets);
      });
    }

    testWidgets('nothing changed: closes without a request', (tester) async {
      final listings = await open(tester);
      await _tap(tester, find.text('Save Changes'));
      expect(find.byType(ListingEditorScreen), findsNothing);
      expect(listings.changes, isEmpty);
      expect(find.text('Listing Published!'), findsOneWidget);
    });

    testWidgets('what a part on sale needs is required', (tester) async {
      final listings = await open(tester);
      await tester.enterText(_field(name), 'A');
      await tester.enterText(_field('9807946980'), '');
      await tester.enterText(_field(_complete.description), '');
      await _tap(tester, find.text('Save Changes'));
      expect(find.byType(ListingEditorScreen), findsOneWidget);
      expect(find.text('Enter the OEM / part number'), findsOneWidget);
      expect(find.textContaining('At least'), findsNWidgets(2));
      expect(listings.changes, isEmpty);
    });

    testWidgets('every field, with no red stars', (tester) async {
      await open(tester, size: const Size(390, 3200));
      for (final label in [
        'Part name',
        'Manufacturer / Brand',
        'OEM / part number',
        'Part category',
        'Condition',
        'Quantity',
        'Storage location (optional)',
        'Description',
        'Price',
        'Product images',
        'Vehicle compatibility',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.byType(PackagingFields), findsOneWidget);
      expect(find.textContaining('*'), findsNothing);
    });

    testWidgets('price, vehicles, parcel and photos, without leaving the sale', (
      tester,
    ) async {
      final listings = await open(tester, size: const Size(390, 3200));
      await tester.enterText(_field('129.00'), '99');
      await tester.enterText(_field('4.80 kg'), '5');
      await _tap(tester, find.byTooltip('Remove Peugeot 208 (2012–2019)'));
      await _tap(tester, find.text('Save Changes'));
      expect(find.text('Add at least one vehicle'), findsOneWidget);
      expect(listings.changes, isEmpty);

      await _tap(tester, find.text('Add vehicles'));
      await _tap(tester, find.text('Renault'));
      await _tap(tester, find.text('Clio IV'));
      await _tap(tester, find.text('Done (1)'));
      await _tap(tester, find.text('Add photos'));
      await _tap(tester, find.text('Choose from the gallery'));
      await _tap(tester, find.text('Save Changes'));
      final saved = await listings.get('l-ready');
      expect(saved.status, ListingStatus.published);
      expect(saved.priceCents, 9900);
      expect(saved.packaging.weightKg, 5);
      expect(saved.packaging.lengthCm, 56);
      expect(saved.fitments.single.label, contains('Clio IV'));
      expect(saved.photos, hasLength(2));
      expect(listings.changes.single.title, isNull);
    });

    testWidgets('an AI part goes back to the AI details', (tester) async {
      final listings = await open(tester, found: found);
      expect(find.text('AI Generated (Editable)'), findsOneWidget);
      await _tap(tester, find.text('Reset to AI Details'));
      expect(find.text('Go back to the AI details?'), findsOneWidget);
      await _tap(tester, find.text('Keep editing'));
      expect(_field(name), findsOneWidget);

      await _tap(tester, find.text('Reset to AI Details'));
      await _tap(tester, find.text('Reset'));
      expect(_field('Alternator'), findsOneWidget);
      await _tap(tester, find.text('Save Changes'));
      final sent = listings.changes.single;
      expect(sent.title, 'Alternator');
      expect(sent.brand, 'Bosch');
      expect(sent.oemNumber, '0124525112');
      // The same in the catalogue.
      expect(sent.categoryId, isNull);
      expect(sent.condition, isNull);
    });

    testWidgets('a part added by hand goes back to what is saved', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(_field(name), 'Alternateur');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Undo Changes'));
      expect(_field(name), findsOneWidget);
      // Nothing to lose any more.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ListingEditorScreen), findsNothing);
    });

    testWidgets('leaving with changes asks first', (tester) async {
      await open(tester);
      await tester.enterText(_field(name), 'Alternateur');
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Leave without saving?'), findsOneWidget);
      await _tap(tester, find.text('Keep editing'));
      expect(find.byType(ListingEditorScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Leave'));
      expect(find.text('Listing Published!'), findsOneWidget);
    });

    testWidgets('refused: still on sale, and the changes stay', (tester) async {
      final listings = await open(tester, listings: _Sale(failUpdate: true));
      await tester.enterText(_field(name), 'Alternateur');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Save Changes'));
      expect(find.byType(SnackBar), findsOneWidget);
      expect(_field('Alternateur'), findsOneWidget);
      expect((await listings.get('l-ready')).status, ListingStatus.published);
    });

    testWidgets('kept as a draft when it can\'t go back on sale', (
      tester,
    ) async {
      final listings = await open(tester, listings: _Sale(failPublish: true));
      await tester.enterText(_field(name), 'Alternateur');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Save Changes'));
      expect(find.textContaining('off sale for now'), findsOneWidget);
      // The same page, for the draft it is now.
      expect(find.text('Publish'), findsOneWidget);
      expect(find.text('Save Changes'), findsNothing);
      var saved = await listings.get('l-ready');
      expect(saved.status, ListingStatus.draft);
      expect(saved.title, 'Alternateur');

      listings.failPublish = false;
      await _tap(tester, find.text('Publish'));
      saved = await listings.get('l-ready');
      expect(saved.status, ListingStatus.published);
      await _tap(tester, find.byTooltip('Back'));
      expect(find.text('Listing Updated!'), findsOneWidget);
    });

    testWidgets('a lost answer does not leave it off sale', (
      tester,
    ) async {
      final listings = await open(tester, listings: _Sale(loseUnpublish: true));
      await tester.enterText(_field(name), 'Alternateur');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Save Changes'));
      final saved = await listings.get('l-ready');
      expect(saved.status, ListingStatus.published);
      expect(saved.title, 'Alternateur');
    });

    for (final (size, language, scale) in [
      (const Size(320, 568), 'fr', 1.6),
      (const Size(390, 844), 'fr', 1.0),
      (const Size(844, 390), 'en', 1.3),
      (const Size(820, 1180), 'en', 1.0),
    ]) {
      testWidgets('fits $size, $language, text x$scale', (tester) async {
        await open(
          tester,
          found: found,
          size: size,
          locale: Locale(language),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Add new part', () {
    Future<void> frames(WidgetTester tester, int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// Lets real work (decoding a photo) finish, then the pages move.
    Future<void> work(WidgetTester tester) async {
      // In turns: each photo needs both.
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await frames(tester, 8);
    }

    /// Opens the box on the photo page and picks a photo for it.
    Future<void> addPhoto(WidgetTester tester, String box) async {
      final before = ImagePickerPlatform.instance;
      ImagePickerPlatform.instance = _Gallery();
      addTearDown(() => ImagePickerPlatform.instance = before);
      await _tap(tester, find.text(box));
      await tester.tap(find.text('Choose from gallery'));
      await work(tester);
    }

    Future<void> choose(WidgetTester tester, String option) async {
      await _tap(tester, find.text('Choose').first);
      await _tap(tester, find.text(option).last);
    }

    testWidgets('on a phone: every empty field is found, then clears', (
      tester,
    ) async {
      // Real phone height: the first fields are far above the last ones.
      _setSize(tester, const Size(390, 844));
      final listings = _repo(listings: []);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: AppRoutes.sellerNewListing),
      );
      await tester.pumpAndSettle();
      Finder error(String text) => find.text(text, skipOffstage: false);

      final scroll = find
          .descendant(
            of: find.byType(SellerScaffold),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(scroll, const Offset(0, -4000));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preview Listing'));
      await tester.pumpAndSettle();
      expect(error('Enter the brand'), findsOneWidget);
      expect(error('Choose the condition'), findsOneWidget);
      expect(error('Enter a price, e.g. 49.90'), findsOneWidget);

      // Filled in: its message goes, the others stay.
      final brand = _field('e.g. Valeo, Bosch');
      await tester.ensureVisible(brand);
      await tester.pumpAndSettle();
      await tester.enterText(brand, 'V');
      await tester.pumpAndSettle();
      expect(error('Enter the brand'), findsNothing);
      expect(error('Enter the OEM / part number'), findsOneWidget);
      // The category's comes first.
      await _tap(tester, find.text('Choose').last);
      await _tap(tester, find.text('Used').last);
      expect(error('Choose the condition'), findsNothing);
      expect(error('Choose a category'), findsOneWidget);
      await tester.enterText(_field('49.90'), '12');
      await tester.pumpAndSettle();
      expect(error('Enter a price, e.g. 49.90'), findsNothing);
      expect(await listings.list(), isEmpty);
    });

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
      expect(find.text('Manual Part Entry'), findsOneWidget);
      expect(find.text('Part information'), findsOneWidget);

      // The stock starts at one; none is not a stock.
      expect(tester.widget<TextFormField>(_stock()).controller!.text, '1');
      await tester.enterText(_stock(), '0');

      // Sending it empty points at everything and creates nothing.
      await _tap(tester, find.text('Preview Listing'));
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
      expect(find.text('Required to sell this part'), findsNWidgets(4));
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
      await addPhoto(tester, 'Main');
      await tester.runAsync(() async {
        await tester.tap(find.text('Next Step'));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pump();
      expect(find.text('Cover'), findsOneWidget);

      await _enterManualParcel(tester);
      await _tap(tester, find.text('Preview Listing'));
      expect(find.text('Listing Preview'), findsOneWidget);
      expect(find.text('Peugeot 208 (2012–2019)'), findsOneWidget);
      expect(find.text('€129.90'), findsNWidgets(2));
      // The parcel is required, so the preview never says it is missing.
      expect(find.text('Not added (optional)'), findsNothing);
      expect(await listings.list(), isEmpty);

      // To change something: the form, as it was.
      await _tap(tester, find.text('Edit Listing'));
      expect(find.text('Manual Part Entry'), findsOneWidget);
      expect(find.text('129,90'), findsOneWidget);
      await _tap(tester, find.text('Preview Listing'));
      await _tap(tester, find.text('Publish Listing'));

      expect(find.text('Listing Published!'), findsOneWidget);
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

    /// From the "+" to the review, or to the analysis only.
    Future<void> scan(WidgetTester tester, {bool wait = true}) async {
      await _tap(tester, find.text('Plus'));
      // Straight to the boxes, without the camera page.
      expect(find.text('Photo Upload'), findsOneWidget);
      expect(find.text('Add photo'), findsNWidgets(5));
      await addPhoto(tester, 'Main');
      await tester.tap(find.text('Next Step'));
      await work(tester);
      expect(find.text('AI Analysis in Progress'), findsOneWidget);
      expect(find.text('Your photos (1)'), findsOneWidget);
      if (!wait) return;
      await frames(tester, 90);
      expect(find.text('Review Part'), findsOneWidget);
    }

    Future<void> fillParcel(WidgetTester tester) async {
      final fields = find.byType(TextFormField);
      for (final (i, text) in ['56', '28', '25', '4.8'].indexed) {
        await tester.enterText(fields.at(i), text);
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }

    Future<void> toPrice(WidgetTester tester) async {
      await _tap(tester, find.text('Use These Details'));
      expect(find.text('Packaging Information'), findsOneWidget);
      // Kept once filled in.
      if (find.text('56.0 cm').evaluate().isEmpty) await fillParcel(tester);
      await tester.tap(find.text('Continue to Price'));
      await frames(tester, 8);
      await work(tester);
      await tester.pumpAndSettle();
      expect(find.text('Set Your Price'), findsOneWidget);
    }

    testWidgets('with the AI: photos, analysis, review, price, on sale', (
      tester,
    ) async {
      _setSize(tester);
      final listings = _repo(listings: []);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: '/tabs'),
      );
      await tester.pumpAndSettle();

      // Good photos go from there to the analysis.
      await scan(tester, wait: false);

      // Cancelled: the photos stay on screen, to be changed.
      await tester.tap(find.text('Cancel Analysis'));
      await frames(tester, 8);
      await work(tester);
      expect(find.text('AI Analysis in Progress'), findsNothing);
      expect(find.text('Photo Upload'), findsOneWidget);
      await tester.tap(find.text('Next Step'));
      await work(tester);
      await frames(tester, 90);
      expect(find.text('Review Part'), findsOneWidget);
      expect(find.text('81170-02E60'), findsOneWidget);
      expect(find.textContaining('OCR'), findsNothing);

      // The vehicles are a card; a tap opens them, and the count follows.
      await _tap(tester, find.text('Fits 4 vehicles'));
      expect(find.text('Compatible Vehicles (4)'), findsOneWidget);
      await _tap(tester, find.text('Toyota Axio'));
      expect(find.text('Compatible Vehicles (3)'), findsOneWidget);
      await _tap(tester, find.text('Confirm Vehicles'));
      expect(find.text('Fits 3 vehicles'), findsOneWidget);

      // Back from the price: the packaging, then the review, as they were.
      await toPrice(tester);
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      expect(find.text('56.0 cm'), findsOneWidget);
      expect(find.text('4.80 kg'), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      expect(find.text('Fits 3 vehicles'), findsOneWidget);
      // The suggested price isn't the seller's until they publish.
      expect(find.text('€96'), findsNothing);
      await toPrice(tester);

      // The catalogue has the Yaris, not the Vitz nor a Corolla of those
      // years; the Axio was unticked.
      expect(find.text('Condition: Used'), findsOneWidget);
      expect(
        find.textContaining('not included: Toyota Vitz, Toyota Corolla.'),
        findsOneWidget,
      );

      await _tap(tester, find.text('Continue with €96'));
      expect(find.text('Listing Preview'), findsOneWidget);
      await _tap(tester, find.text('Publish Listing'));
      expect(find.text('Listing Published!'), findsOneWidget);
      expect(find.text('TOYOTA'), findsOneWidget);
      expect(find.text('Add new part'), findsNothing);
      final saved = (await listings.list()).single;
      expect(saved.status, ListingStatus.published);
      expect(saved.title, 'Headlight (Left)');
      expect(saved.brand, 'Toyota');
      expect(saved.oemNumber, '81170-02E60');
      expect(saved.categoryId, 'cat-headlights');
      expect(saved.condition, ListingCondition.used);
      expect(saved.priceCents, 9600);
      expect(saved.fitments.single.modelId, 'model-yaris');
      expect(saved.packaging.lengthCm, 56);
      expect(saved.packaging.weightKg, 4.8);
      expect(saved.photos, hasLength(1));

      // Back from the listing: where the "+" was tapped.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Plus'), findsOneWidget);
    });

    testWidgets('with the AI: saved at the packaging, for later', (
      tester,
    ) async {
      _setSize(tester);
      final listings = _repo(listings: []);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: '/tabs'),
      );
      await tester.pumpAndSettle();
      await scan(tester);
      await _tap(tester, find.text('Use These Details'));

      // Nothing has to be filled in to save.
      await tester.tap(find.text('Save & Continue Later'));
      await frames(tester, 8);
      await work(tester);
      await tester.pumpAndSettle();
      expect(find.text('Saved as a draft in your listings'), findsOneWidget);
      expect(find.text('Plus'), findsOneWidget);
      final saved = (await listings.list()).single;
      expect(saved.status, ListingStatus.draft);
      expect(saved.title, 'Headlight (Left)');
      expect(saved.priceCents, isNull);
      expect(saved.photos, hasLength(1));
    });

    testWidgets('with the AI: leaving the photos asks first', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(
          listings: _repo(listings: []),
          initialLocation: '/tabs',
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Plus'));
      // Nothing to lose yet.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Plus'), findsOneWidget);

      await _tap(tester, find.text('Plus'));
      await addPhoto(tester, 'Side');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Keep editing'));
      expect(find.text('Photo Upload'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Leave'));
      expect(find.text('Plus'), findsOneWidget);
    });

    testWidgets('"+": both tabs keep what was put in, one question to leave', (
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
      await _tap(tester, find.text('Plus'));
      expect(find.text('Photo Upload'), findsOneWidget);
      expect(find.text('Manual Part Entry'), findsNothing);
      await addPhoto(tester, 'Main');

      await _tap(tester, find.text('Manual'));
      expect(find.text('Manual Part Entry'), findsOneWidget);
      expect(find.text('Photo Upload'), findsNothing);
      expect(find.byTooltip('Back'), findsOneWidget);
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'Valeo');

      await _tap(tester, find.text('AI mode'));
      expect(find.text('Add photo'), findsNWidgets(4));
      await _tap(tester, find.text('Manual'));
      expect(find.text('Valeo'), findsOneWidget);

      // The system's back and the button ask the same, once.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await _tap(tester, find.text('Keep editing'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Valeo'), findsOneWidget);
      await _tap(tester, find.byTooltip('Back'));
      expect(find.byType(AlertDialog), findsOneWidget);
      await _tap(tester, find.text('Leave'));
      expect(find.text('Plus'), findsOneWidget);
    });

    testWidgets('"+": an untouched Manual tab closes at once', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(
          listings: _repo(listings: []),
          initialLocation: '/tabs',
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Plus'));
      await _tap(tester, find.text('Manual'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Plus'), findsOneWidget);
    });

    testWidgets('"+": listed from the Manual tab', (tester) async {
      _setSize(tester);
      final listings = _repo(listings: []);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: '/tabs'),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Plus'));
      await _tap(tester, find.text('Manual'));

      await tester.enterText(
        _field('e.g. Alternator Valeo – Peugeot 208'),
        'Alternateur 208',
      );
      await _tap(tester, find.text('Choose').first);
      await _tap(tester, find.text('Alternators').last);
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'Valeo');
      await tester.enterText(_field('e.g. 27060-0D120'), '27060-0D120');
      await _tap(tester, find.text('Choose').first);
      await _tap(tester, find.text('Used').last);
      await tester.enterText(_field('49.90'), '129,90');
      await tester.enterText(
        _field("Condition, mileage, what's included, any marks…"),
        'Alternateur testé sur banc, démonté d’une 208.',
      );
      await _tap(tester, find.text('Add vehicles'));
      await _tap(tester, find.text('Peugeot'));
      await _tap(tester, find.text('208'));
      await _tap(tester, find.text('Done (1)'));

      // Its photos open on their own page, without the tabs.
      await _tap(tester, find.text('Add photos'));
      expect(find.text('AI mode'), findsNothing);
      await addPhoto(tester, 'Main');
      await tester.runAsync(() async {
        await tester.tap(find.text('Next Step'));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pumpAndSettle();
      await _enterManualParcel(tester);
      await _tap(tester, find.text('Preview Listing'));
      expect(find.text('Listing Preview'), findsOneWidget);
      await _tap(tester, find.text('Publish Listing'));

      expect(find.text('Listing Published!'), findsOneWidget);
      final saved = (await listings.list()).single;
      expect(saved.status, ListingStatus.published);
      expect(saved.photos, hasLength(1));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Plus'), findsOneWidget);
    });

    testWidgets('"+": the Manual tab saves a draft with only a name', (
      tester,
    ) async {
      _setSize(tester);
      final listings = _repo(listings: []);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: '/tabs'),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Plus'));
      await _tap(tester, find.text('Manual'));

      // The photos come first, then the rest as in the design.
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      final order = [
        for (final title in [
          'Product images',
          'Part information',
          'Vehicle compatibility',
          'Pricing',
          'Product details',
        ])
          top(title),
      ];
      expect(order, [...order]..sort());
      // Brand and OEM number each have their own row.
      expect(
        tester.getTopLeft(_field('e.g. 27060-0D120')).dy,
        greaterThan(tester.getBottomLeft(_field('e.g. Valeo, Bosch')).dy),
      );

      // Both buttons keep their text on one line.
      expect(tester.getSize(find.text('Preview Listing')).height, lessThan(35));

      // Without a name, or with a wrong price, there is nothing to save.
      await tester.enterText(_field('49.90'), 'abc');
      await _tap(tester, find.text('Save as Draft'));
      expect(find.text('At least 5 characters'), findsOneWidget);
      expect(find.text('Enter a price, e.g. 49.90'), findsOneWidget);
      expect(find.text('Enter the brand'), findsNothing);
      expect(find.text('Choose a category'), findsNothing);
      expect(find.text('Add at least one photo'), findsNothing);
      expect(await listings.list(), isEmpty);

      await tester.enterText(
        _field('e.g. Alternator Valeo – Peugeot 208'),
        'Alternateur 208',
      );
      await tester.enterText(_field('49.90'), '');
      await _tap(tester, find.byTooltip('Increase quantity'));
      await _tap(tester, find.byTooltip('Increase quantity'));
      await _tap(tester, find.byTooltip('Decrease quantity'));
      // The message above the buttons goes first.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Save as Draft'));
      expect(find.text('Saved as a draft in your listings'), findsOneWidget);
      expect(find.text('Plus'), findsOneWidget);
      final saved = (await listings.list()).single;
      expect(saved.status, ListingStatus.draft);
      expect(saved.title, 'Alternateur 208');
      expect(saved.quantity, 2);
      expect(saved.priceCents, isNull);
    });

    testWidgets('"+": both tabs fit a small phone, French, large text', (
      tester,
    ) async {
      _setSize(tester, const Size(320, 640));
      await tester.pumpWidget(
        _app(
          listings: _repo(listings: []),
          initialLocation: '/tabs',
          locale: const Locale('fr'),
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Plus'));
      expect(find.text('Ajout de photos'), findsOneWidget);
      await _tap(tester, find.text('Manuel'));
      expect(find.text('Saisie manuelle'), findsOneWidget);
      await _tap(tester, find.text('Mode IA'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('with the AI: a bad photo stops at the check', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(listings: _BlurryRepository(), initialLocation: '/tabs'),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Plus'));
      // Straight to the boxes, without the camera page.
      expect(find.text('Photo Upload'), findsOneWidget);
      expect(find.text('Add photo'), findsNWidgets(5));
      await addPhoto(tester, 'Main');
      await tester.tap(find.text('Next Step'));
      await work(tester);
      expect(find.text('Image Quality Check'), findsOneWidget);
      expect(find.text('Issues Found'), findsOneWidget);
      expect(find.text('AI Analysis in Progress'), findsNothing);

      // Back: the photos, still there.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Photo Upload'), findsOneWidget);
      expect(find.text('Add photo'), findsNWidgets(4));
    });

    testWidgets('with the AI: back and Edit Listing from the preview', (
      tester,
    ) async {
      _setSize(tester);
      final listings = _repo(listings: []);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: '/tabs'),
      );
      await tester.pumpAndSettle();
      await scan(tester);
      await toPrice(tester);
      await _tap(tester, find.text('Continue with €96'));
      expect(find.text('Listing Preview'), findsOneWidget);
      expect(find.text('56.0 × 28.0 × 25.0 cm'), findsOneWidget);
      expect(find.text('Headlights'), findsOneWidget);

      // Back: the price.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await work(tester);
      await tester.pumpAndSettle();
      expect(find.text('Set Your Price'), findsOneWidget);

      // "Edit Listing": the review, with everything kept.
      await _tap(tester, find.text('Continue with €96'));
      await _tap(tester, find.text('Edit Listing'));
      expect(find.text('Review Part'), findsOneWidget);
      expect(find.text('96.00'), findsOneWidget);
      expect(await listings.list(), isEmpty);
      await toPrice(tester);
      await _tap(tester, find.text('Continue with €96'));
      await _tap(tester, find.text('Publish Listing'));
      expect((await listings.list()).single.status, ListingStatus.published);
    });

    testWidgets('with the AI: not verified yet, kept as a draft', (
      tester,
    ) async {
      _setSize(tester);
      final listings = _repo(listings: [], verified: false);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: '/tabs'),
      );
      await tester.pumpAndSettle();
      await scan(tester);
      await toPrice(tester);
      await _tap(tester, find.text('Continue with €96'));
      expect(find.text('Listing Preview'), findsOneWidget);
      await _tap(tester, find.text('Publish Listing'));
      expect(find.textContaining('Saved as a draft.'), findsOneWidget);
      expect(find.text('Edit Part Information'), findsOneWidget);
      expect((await listings.list()).single.status, ListingStatus.draft);
    });

    testWidgets('with the AI: the form opens for what is missing', (
      tester,
    ) async {
      _setSize(tester);
      final listings = _repo(listings: []);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: '/tabs'),
      );
      await tester.pumpAndSettle();
      await scan(tester);

      // Without the one vehicle the catalogue has.
      await _tap(tester, find.text('Fits 4 vehicles'));
      await _tap(tester, find.text('Toyota Yaris'));
      await _tap(tester, find.text('Confirm Vehicles'));
      await toPrice(tester);
      expect(find.text('Still needed: Vehicles.'), findsOneWidget);
      expect(find.textContaining('Continue with'), findsNothing);

      await tester.tap(find.text('Add Missing Details'));
      await frames(tester, 8);
      await work(tester);
      await tester.pumpAndSettle();
      expect(find.text('Add new part'), findsOneWidget);
      expect(find.text('Headlight (Left)'), findsOneWidget);
      expect(find.text('96.00'), findsOneWidget);
      // Only what is missing is marked.
      expect(find.text('Add at least one vehicle'), findsOneWidget);
      expect(find.text('Choose a category'), findsNothing);
      expect(find.text('Add at least one photo'), findsNothing);
      expect(await listings.list(), isEmpty);

      // Back from the form: the price again.
      await _tap(tester, find.byTooltip('Back'));
      await _tap(tester, find.text('Leave'));
      await work(tester);
      expect(find.text('Set Your Price'), findsOneWidget);
      await tester.tap(find.text('Add Missing Details'));
      await frames(tester, 8);
      await work(tester);
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Add vehicles'));
      await _tap(tester, find.text('Peugeot'));
      await _tap(tester, find.text('208'));
      await _tap(tester, find.text('Done (1)'));
      await _tap(tester, find.text('Preview Listing'));
      expect(find.text('Listing Preview'), findsOneWidget);
      await _tap(tester, find.text('Publish Listing'));
      expect(find.text('Listing Published!'), findsOneWidget);
      final saved = (await listings.list()).single;
      expect(saved.fitments.single.modelId, 'model-208');
      // The form passes the packaging on.
      expect(saved.packaging.widthCm, 28);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Plus'), findsOneWidget);
    });

    testWidgets('with the AI: details edited on the review itself', (
      tester,
    ) async {
      _setSize(tester);
      final listings = _repo(listings: []);
      await tester.pumpWidget(
        _app(listings: listings, initialLocation: '/tabs'),
      );
      await tester.pumpAndSettle();

      await scan(tester);
      // The category's name on the pill and in the details.
      expect(find.text('Headlights'), findsNWidgets(2));
      // Fields from the start, and what is left to the seller.
      expect(find.text('6 of 9 details filled in by AI'), findsOneWidget);
      expect(find.text('Edit Details'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Toyota'), findsOneWidget);

      // The choice of vehicles outlives changes to the details, and the
      // other way round.
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'Denso');
      await _tap(tester, find.text('Fits 4 vehicles'));
      await _tap(tester, find.text('Toyota Vitz'));
      await _tap(tester, find.text('Confirm Vehicles'));
      expect(find.text('Fits 3 vehicles'), findsOneWidget);
      expect(find.text('Denso'), findsOneWidget);

      // Leaving asks first.
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      await _tap(tester, find.text('Keep editing'));
      expect(find.text('Denso'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Keep editing'));
      expect(find.text('Review Part'), findsOneWidget);

      // The heading follows the name; what is wrong stops here, and its
      // message goes once it is right.
      await tester.enterText(
        _field('e.g. Alternator Valeo – Peugeot 208'),
        'Left headlight',
      );
      await tester.pump();
      expect(find.text('Left headlight'), findsNWidgets(2));
      await tester.enterText(_field('e.g. Valeo, Bosch'), '');
      await tester.enterText(_field('49.90'), 'abc');
      await _tap(tester, find.text('Use These Details'));
      expect(find.text('Review Part'), findsOneWidget);
      expect(find.text('Enter the brand'), findsOneWidget);
      expect(find.text('Enter a price, e.g. 49.90'), findsOneWidget);
      await tester.enterText(_field('49.90'), '75.50');
      await tester.pump();
      expect(find.text('Enter a price, e.g. 49.90'), findsNothing);
      expect(find.text('Enter the brand'), findsOneWidget);
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'D');
      await tester.pump();
      expect(find.text('Enter the brand'), findsNothing);

      // The AI's own details come back; the price is the seller's.
      await _tap(tester, find.text('Used'));
      await _tap(tester, find.text('Refurbished').last);
      await _tap(tester, find.text('Reset to AI Details'));
      await _tap(tester, find.text('Keep editing'));
      expect(find.text('Left headlight'), findsNWidgets(2));
      await _tap(tester, find.text('Reset to AI Details'));
      await _tap(tester, find.text('Reset'));
      expect(find.text('Left headlight'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Toyota'), findsOneWidget);
      expect(find.text('Used'), findsOneWidget);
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
      await _tap(tester, find.text('Headlights').last);
      await _tap(tester, find.text('Alternators'));
      await _tap(tester, find.text('Edit photos'));
      expect(find.text('Photo Upload'), findsOneWidget);
      await addPhoto(tester, 'Back');
      await tester.tap(find.text('Next Step'));
      await work(tester);

      // Back on the review, with the changes.
      expect(find.text('Review Part'), findsOneWidget);
      expect(find.text('Left headlight'), findsNWidgets(2));
      expect(find.text('Alternators'), findsNWidgets(2));
      expect(find.text('75.50'), findsOneWidget);
      expect(find.text('Shelf A1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(
        find.text('Toyota Axio, Toyota Corolla, Toyota Yaris'),
        findsOneWidget,
      );

      // The vehicles' own page.
      await _tap(tester, find.text('Fits 3 vehicles'));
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

      // The phone's back button keeps them as well.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Fits 1 vehicle'), findsOneWidget);

      // The price entered with the details is the one to publish.
      await toPrice(tester);
      expect(find.text('Continue with €75.50'), findsOneWidget);
      expect(find.text('75.50'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '0');
      await tester.pump();
      await _tap(tester, find.text('Continue'));
      expect(find.text('Enter a price, e.g. 49.90'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '82.50');
      await tester.pump();

      // Kept when going back and forth.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Packaging Information'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('82.50'), findsOneWidget);
      await toPrice(tester);

      // Published with all of it.
      await _tap(tester, find.text('Continue with €82.50'));
      expect(find.text('Listing Preview'), findsOneWidget);
      await _tap(tester, find.text('Publish Listing'));
      final saved = (await listings.list()).single;
      expect(saved.status, ListingStatus.published);
      expect(saved.title, 'Left headlight');
      expect(saved.categoryId, 'cat-alternators');
      expect(saved.priceCents, 8250);
      expect(saved.quantity, 2);
      expect(saved.storageLocation, 'Shelf A1');
      expect(saved.packaging.heightCm, 25);
      expect(saved.fitments.single.modelId, 'model-208');
      expect(saved.photos, hasLength(2));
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
      await addPhoto(tester, 'Main');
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
      await addPhoto(tester, 'Main');
      await tester.runAsync(() async {
        await tester.tap(find.text('Next Step'));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pump();

      await _enterManualParcel(tester);
      await _tap(tester, find.text('Preview Listing'));
      expect(find.text('Listing Preview'), findsOneWidget);
      await _tap(tester, find.text('Publish Listing'));

      expect(
        find.text(
          'Saved as a draft. You can publish once your seller account is '
          'verified. Your draft is saved.',
        ),
        findsOneWidget,
      );
      expect(find.text('Edit Part Information'), findsOneWidget);
      final saved = (await listings.list()).single;
      expect(saved.status, ListingStatus.draft);
      expect(saved.photos, hasLength(1));
      expect(saved.missing, isEmpty);
    });

    testWidgets('leaving after typing asks first', (tester) async {
      _setSize(tester);
      await tester.pumpWidget(_app(listings: _repo(listings: [])));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Add New Listing'));
      await _tap(tester, find.text('Manual'));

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

      expect(find.text('Edit Part Information'), findsOneWidget);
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

      await _tap(tester, find.text('Choose').first);
      await _tap(tester, find.text('Alternators'));
      // On the field, and under the name at the top.
      expect(find.text('Alternators'), findsNWidgets(2));

      await _tap(tester, find.text('Choose'));
      await _tap(tester, find.text('Used').last);
      expect(find.text('Choose the condition'), findsNothing);
      expect(find.text('Choose a category'), findsNothing);
      await tester.enterText(
        _field("Condition, mileage, what's included, any marks…"),
        'Alternateur testé sur banc, démonté d’une 208.',
      );
      await tester.enterText(_field('49.90'), '129,90');
      await tester.enterText(_field('e.g. Valeo, Bosch'), 'Valeo');
      await tester.enterText(_field('e.g. 27060-0D120'), '27060-0D120');
      await _enterManualParcel(tester);

      await _tap(tester, find.text('Add vehicles'));
      await _tap(tester, find.text('Peugeot'));
      await _tap(tester, find.text('208'));
      await _tap(tester, find.text('Done (1)'));
      expect(find.text('Peugeot 208 (2012–2019)'), findsOneWidget);

      await _tap(tester, find.text('Publish'));

      expect(find.text('Your part is on sale'), findsOneWidget);
      expect(find.text('Live'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
      final saved = (await listings.list()).single;
      expect(saved.status, ListingStatus.published);
      expect(saved.priceCents, 12990);
      expect(saved.condition, ListingCondition.used);
      expect(saved.categoryId, 'cat-alternators');
      expect(saved.fitments.single.modelId, 'model-208');
      expect((saved.brand, saved.oemNumber), ('Valeo', '27060-0D120'));
      expect(saved.photos, hasLength(1));

      // Taken off sale or archived from My Inventory.
      expect(find.text('Take off sale'), findsNothing);
      expect(find.text('Archive'), findsNothing);
    });

    testWidgets('the packaging: seen, finished later, and cleared', (
      tester,
    ) async {
      _setSize(tester);
      final listings = _repo(
        listings: [
          const SellerListing(
            id: 'l-new',
            title: 'Alternateur Valeo',
            status: ListingStatus.draft,
            packaging: PartPackaging(
              lengthCm: 56,
              widthCm: 28.5,
              options: {PackingOption.standard},
              notes: 'Handle with care.',
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        _app(
          listings: listings,
          initialLocation: AppRoutes.sellerListing('l-new'),
        ),
      );
      await tester.pumpAndSettle();
      Finder field(String label) => find
          .descendant(
            of: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics && widget.properties.label == label,
            ),
            matching: find.byType(TextFormField),
          )
          .first;
      expect(find.text('56.0 cm'), findsOneWidget);
      expect(find.text('28.5 cm'), findsOneWidget);
      expect(find.text('Handle with care.'), findsOneWidget);
      // Opening it changes nothing.
      await _tap(tester, find.text('Save draft'));
      expect((await listings.list()).single.updatedAt, isNull);

      await tester.enterText(field('Height'), '1200');
      await tester.enterText(field('Weight'), '0');
      await tester.pump();
      await _tap(tester, find.text('Save draft'));
      expect(find.text('Too large'), findsOneWidget);
      expect(find.text('Enter a number above 0'), findsOneWidget);

      await tester.enterText(field('Height'), '25');
      await tester.enterText(field('Weight'), '4,8');
      await tester.enterText(field('Length'), '');
      await _tap(tester, find.text('Fragile Item'));
      await _tap(tester, find.text('Save draft'));
      expect(find.text('Draft saved'), findsOneWidget);
      final saved = (await listings.list()).single.packaging;
      expect(saved.lengthCm, isNull);
      expect(saved.widthCm, 28.5);
      expect(saved.heightCm, 25);
      expect(saved.weightKg, 4.8);
      expect(saved.options, {PackingOption.standard, PackingOption.fragile});
      expect(saved.notes, 'Handle with care.');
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

    testWidgets('by hand: the parcel is optional and saved', (tester) async {
      _setSize(tester);
      Finder packaging(Type type) => find.descendant(
        of: find.byType(PackagingFields),
        matching: find.byType(type),
      );
      Future<PartPackaging> saveDraft(Future<void> Function() fill) async {
        final listings = _repo(listings: []);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _app(listings: listings, initialLocation: AppRoutes.sellerNewListing),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).first, 'Phare avant');
        await fill();
        await _tap(tester, find.text('Save as Draft'));
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        return (await listings.list()).single.packaging;
      }

      final untouched = await saveDraft(() async {});
      expect(untouched.lengthCm, isNull);
      expect(untouched.options, isEmpty);

      final filled = await saveDraft(() async {
        for (final (i, text) in ['56', '28', '25', '4.8'].indexed) {
          await tester.enterText(packaging(TextFormField).at(i), text);
        }
        await _tap(tester, find.text('Fragile Item'));
      });
      expect(filled.lengthCm, 56);
      expect(filled.weightKg, 4.8);
      expect(filled.options, {PackingOption.fragile});
    });

    testWidgets('the vehicle picker finds a model, generation or year', (
      tester,
    ) async {
      _setSize(tester);
      await tester.pumpWidget(
        _app(
          listings: _repo(listings: []),
          initialLocation: AppRoutes.sellerNewListing,
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Add vehicles'));
      await _tap(tester, find.text('Renault'));

      expect(find.text('Search a model, generation or year'), findsOneWidget);
      final search = find.byType(TextField);
      Future<void> shows(String query, List<String> titles) async {
        await tester.enterText(search, query);
        await tester.pumpAndSettle();
        for (final title in ['Clio IV', 'Clio V', 'Mégane']) {
          expect(
            find.text(title),
            titles.contains(title) ? findsOneWidget : findsNothing,
            reason: '"$query": $title',
          );
        }
      }

      await shows('', ['Clio IV', 'Clio V', 'Mégane']);
      await shows('clio', ['Clio IV', 'Clio V']);
      await shows('Clio 4', ['Clio IV']);
      await shows('clio v', ['Clio V']);
      await shows('megane', ['Mégane']);
      await shows('2013', ['Clio IV']);
      await shows('clio 2022', ['Clio V']);
      await shows('zzz', []);
      expect(find.text('No model matches your search.'), findsOneWidget);

      await shows('clio 4', ['Clio IV']);
      await _tap(tester, find.text('Clio IV'));
      await _tap(tester, find.text('Done (1)'));
      expect(find.text('Renault Clio IV (2012–2020)'), findsOneWidget);
    });

    testWidgets('photos change on the page, then with the save', (
      tester,
    ) async {
      _setSize(tester);
      final listings = _repo(listings: [_complete]);
      await tester.pumpWidget(
        _app(
          listings: listings,
          initialLocation: AppRoutes.sellerListing(_complete.id),
        ),
      );
      await tester.pumpAndSettle();
      Future<List<String>> saved() async => [
        for (final photo in (await listings.get(_complete.id)).photos) photo.id,
      ];

      await _tap(tester, find.byTooltip('Remove photo'));
      expect(find.text('Cover'), findsNothing);
      await _tap(tester, find.text('Publish'));
      expect(find.text('Add at least one photo'), findsOneWidget);

      await _tap(tester, find.text('Add photos'));
      await _tap(tester, find.text('Choose from the gallery'));
      expect(find.text('Cover'), findsOneWidget);
      expect(find.text('Add at least one photo'), findsNothing);
      expect(await saved(), ['p1']);

      await _tap(tester, find.text('Save draft'));
      expect(find.text('Draft saved'), findsOneWidget);
      expect(await saved(), ['photo-1']);
      // Nothing left to save or to lose.
      await _tap(tester, find.byTooltip('Back'));
      expect(find.text('Leave without saving?'), findsNothing);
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
      expect(find.text('Edit Part Information'), findsOneWidget);

      await _tap(tester, find.text('Save draft'));
      expect(find.text('Draft saved'), findsOneWidget);
      expect(
        (await listings.get(_complete.id)).title,
        'Alternateur Valeo 208 testé',
      );

      // Saved: nothing to lose any more.
      await _tap(tester, find.byTooltip('Back'));
      expect(find.text('My Inventory'), findsOneWidget);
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
        // No red stars: only what may stay empty is marked.
        final star = find.textContaining('*', skipOffstage: false);
        expect(star, findsNothing);

        // With every error showing.
        await _tap(
          tester,
          find.text(
            locale.languageCode == 'fr' ? 'Voir l’aperçu' : 'Preview Listing',
          ),
        );
        expect(tester.takeException(), isNull);
        expect(star, findsNothing);
      });
    }
  });
}
