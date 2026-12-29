import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/features/seller/ai_scan/domain/part_packaging.dart';
import 'package:thriio/features/seller/ai_scan/presentation/widgets/ai_top_bar.dart';
import 'package:thriio/features/seller/listings/data/listing_catalogue_repository.dart';
import 'package:thriio/features/seller/listings/data/seller_listings_repository.dart';
import 'package:thriio/features/seller/listings/domain/seller_listing.dart';
import 'package:thriio/features/seller/listings/presentation/listing_submission.dart';
import 'package:thriio/features/seller/listings/presentation/providers/seller_listings_providers.dart';
import 'package:thriio/features/seller/listings/presentation/screens/listing_preview_screen.dart';
import 'package:thriio/l10n/app_localizations.dart';

class _Offline extends FakeSellerListingsRepository {
  _Offline() : super(listings: [], delay: Duration.zero);

  @override
  Future<SellerListing> create(String title) =>
      throw const ListingFailure(ListingFailureReason.network);
}

final _photos = [
  for (final name in ['main', 'back', 'side', 'top'])
    PickedListingPhoto(
      bytes: File('assets/images/photo_upload/headlight_main.png')
          .readAsBytesSync(),
      filename: '$name.png',
    ),
];

NewListing _part({
  int vehicles = 4,
  PartPackaging? packaging = const PartPackaging(
    lengthCm: 56,
    widthCm: 28,
    heightCm: 25,
    weightKg: 4.8,
  ),
  String description =
      'Genuine Toyota left headlight assembly. Good condition, no damage.',
}) => NewListing(
  title: 'Headlight Assembly (Left Side)',
  description: description,
  categoryId: 'cat-headlights',
  priceCents: 9600,
  condition: ListingCondition.used,
  brand: 'Toyota',
  oemNumber: '81170-02E60',
  quantity: 2,
  storageLocation: '',
  fitments: [
    for (var i = 0; i < vehicles; i++)
      ListingFitment(
        modelId: '$i',
        makeId: 't',
        makeName: 'Toyota',
        modelName: 'Corolla',
        generation: 'G$i',
        yearFrom: 2000 + i,
        yearTo: 2010 + i,
      ),
  ],
  photos: _photos,
  packaging: packaging,
);

void main() {
  Future<List<ListingPreviewAnswer?>> open(
    WidgetTester tester, {
    NewListing? part,
    Size size = const Size(390, 1100),
    String language = 'en',
    double textScale = 1,
    bool withAi = false,
    FakeSellerListingsRepository? listings,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final answers = <ListingPreviewAnswer?>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sellerListingsRepositoryProvider.overrideWithValue(
            listings ??
                FakeSellerListingsRepository(
                  listings: [],
                  delay: Duration.zero,
                ),
          ),
          listingCatalogueRepositoryProvider.overrideWithValue(
            const FakeListingCatalogueRepository(),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: ListingPreviewScreen(
            topBar: AiTopBar(
              logo: const SizedBox(width: 114, height: 36),
              cartCount: 3,
              onNotifications: () {},
              onCart: () {},
            ),
            request: ListingPreviewRequest(
              part: part ?? _part(),
              brandLogo: 'assets/images/ai_analysis/toyota_logo.png',
              withAi: withAi,
            ),
            onAnswer: answers.add,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return answers;
  }

  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(844, 390),
    Size(820, 1180),
  ]) {
    for (final language in ['en', 'fr']) {
      for (final scale in [1.0, 1.6]) {
        testWidgets('fits $size, $language, text x$scale', (tester) async {
          await open(
            tester,
            size: size,
            language: language,
            textScale: scale,
            withAi: true,
            part: _part(
              vehicles: 9,
              packaging: PartPackaging(
                lengthCm: 156,
                widthCm: 28,
                heightCm: 25,
                weightKg: 14.8,
                options: PackingOption.values.toSet(),
                notes: 'Handle with care.',
              ),
            ),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('shows the part, and publishes it once', (tester) async {
    final listings = FakeSellerListingsRepository(
      listings: [],
      delay: Duration.zero,
    );
    final answers = await open(tester, listings: listings);
    expect(find.text('Headlights'), findsOneWidget);
    expect(find.text('Condition: Used'), findsOneWidget);
    expect(find.text('€96'), findsNWidgets(2));
    expect(find.text('56.0 × 28.0 × 25.0 cm'), findsOneWidget);
    expect(find.text('4.80 kg'), findsOneWidget);
    expect(find.text('Toyota Corolla G0 (2000–2010)'), findsOneWidget);
    expect(await listings.list(), isEmpty);

    await tester.tap(find.text('Publish Listing'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester
        .pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 1),
        )
        .catchError((Object _) => 0);
    final saved = (await listings.list()).single;
    expect(saved.status, ListingStatus.published);
    expect(saved.quantity, 2);
    expect(saved.photos, hasLength(4));
    expect(answers, [(listingId: saved.id, edit: false)]);
  });

  testWidgets('no connection: says so, and can be tried again', (tester) async {
    final answers = await open(tester, listings: _Offline());
    await tester.tap(find.text('Publish Listing'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Publish Listing'), findsOneWidget);
    expect(answers, isEmpty);
    await tester.tap(find.text('Edit Listing'));
    expect(answers, [(listingId: null, edit: true)]);
  });

  testWidgets('many vehicles wait behind "Show all"', (tester) async {
    await open(tester, part: _part(vehicles: 9), size: const Size(390, 1500));
    expect(find.textContaining('Toyota Corolla G'), findsNWidgets(6));
    await tester.tap(find.text('Show all (9)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Toyota Corolla G'), findsNWidgets(9));
    expect(find.text('Show all (9)'), findsNothing);
  });

  testWidgets('the photos: chosen below, opened full screen', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('preview-thumbnail-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Enlarge photo'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 4'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-380, 0));
    await tester.pumpAndSettle();
    expect(find.text('4 / 4'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Listing Preview'), findsOneWidget);
    // The page shows the one last seen.
    await tester.tap(find.byTooltip('Enlarge photo'));
    await tester.pumpAndSettle();
    expect(find.text('4 / 4'), findsOneWidget);
  });

  testWidgets('no packaging is said, not hidden', (tester) async {
    await open(tester, part: _part(packaging: null));
    expect(find.text('Not added (optional)'), findsOneWidget);
  });
}
