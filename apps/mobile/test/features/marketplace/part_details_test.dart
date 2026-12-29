import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/core/storage/device_store.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/cart/application/cart_controller.dart';
import 'package:thriio/features/marketplace/parts/application/known_parts_controller.dart';
import 'package:thriio/features/marketplace/parts/application/part_details_providers.dart';
import 'package:thriio/features/marketplace/parts/data/part_details_repository.dart';
import 'package:thriio/features/marketplace/parts/presentation/screens/part_details_screen.dart';
import 'package:thriio/l10n/app_localizations.dart';
import 'package:thriio/l10n/app_localizations_en.dart';
import 'package:thriio/shared/models/part_summary.dart';

/// `GET /listings/:id`, as the API answers it.
Map<String, dynamic> _apiPart() => {
  'id': 'l-1',
  'title': 'Alternateur Toyota Corolla 1.8 Hybride',
  'description': 'Testé sur banc, 150 A. Livré avec poulie.',
  'priceCents': 24900,
  'currency': 'EUR',
  'condition': 'USED',
  'oemNumber': '27060-0D120',
  'brand': 'Denso',
  'deliveryDaysMin': 2,
  'deliveryDaysMax': 4,
  'photos': <Object>[],
  'publishedAt': '2026-12-01T10:00:00.000Z',
  'category': {
    'slug': 'alternators',
    'nameEn': 'Alternators',
    'nameFr': 'Alternateurs',
  },
  'vehicles': [
    {
      'make': 'Toyota',
      'model': 'Corolla',
      'generation': 'XI',
      'yearFrom': 2013,
      'yearTo': 2019,
    },
    {
      'make': 'Toyota',
      'model': 'Corolla',
      'generation': 'XII',
      'yearFrom': 2019,
      'yearTo': null,
    },
    {'make': 'Toyota', 'model': 'C-HR', 'yearFrom': 2016, 'yearTo': 2023},
  ],
  'seller': {'businessName': 'Démo Pièces Lyon', 'country': 'FR'},
};

class _Stub implements PartDetailsRepository {
  _Stub(this.answer);

  final Future<PartDetails> Function() answer;
  int calls = 0;

  @override
  Future<PartDetails> fetch(String id) {
    calls++;
    return answer();
  }
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  PartDetailsRepository repository, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  const home = PartDetailsScreen(partId: 'l-1');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deviceStoreProvider.overrideWithValue(MemoryDeviceStore()),
        partDetailsRepositoryProvider.overrideWithValue(repository),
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

void main() {
  final l10n = AppLocalizationsEn();

  test('The API answer becomes a part page', () {
    final details = PartDetails.fromApi(_apiPart());
    expect(details.summary.name, 'Alternateur Toyota Corolla 1.8 Hybride');
    expect(details.summary.condition, PartCondition.used);
    expect(details.summary.oemNumber, '27060-0D120');
    expect(details.summary.sellerName, 'Démo Pièces Lyon');
    expect(details.summary.vehicle, 'Toyota Corolla, Toyota C-HR');
    expect(details.fitments[1].yearTo, isNull);
    expect(details.fitments.last.yearTo, 2023);
    expect(details.categoryNameFr, 'Alternateurs');
    expect(details.sellerCountry, 'FR');
    expect(details.publishedAt, DateTime.utc(2026, 12, 1, 10));
  });

  testWidgets('Shows the part, the vehicles it fits and copies the OEM', (
    tester,
  ) async {
    _phone(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final container = await _pump(
      tester,
      _Stub(() async => PartDetails.fromApi(_apiPart())),
    );

    expect(find.text('Alternateur Toyota Corolla 1.8 Hybride'), findsOneWidget);
    expect(find.text('Alternators'), findsOneWidget);
    expect(find.text('Denso'), findsOneWidget);
    expect(
      find.textContaining(l10n.resultsDeliveryRange(2, 4), findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Toyota Corolla XI'), findsOneWidget);
    expect(find.text('Toyota Corolla XII'), findsOneWidget);
    expect(find.text(l10n.partYearsFrom('2019')), findsOneWidget);
    expect(find.text(l10n.partYearsRange('2016', '2023')), findsOneWidget);
    // Remembered, so the cart can show it later.
    expect(container.read(knownPartsProvider)['l-1']?.oemNumber, '27060-0D120');

    await tester.ensureVisible(find.byTooltip(l10n.partCopyOem));
    await tester.tap(find.byTooltip(l10n.partCopyOem));
    await tester.pump();
    expect(copied, '27060-0D120');
    expect(find.text(l10n.partOemCopied), findsOneWidget);

    await tester.ensureVisible(find.text('Démo Pièces Lyon'));
    expect(
      find.text('Testé sur banc, 150 A. Livré avec poulie.'),
      findsOneWidget,
    );
  });

  testWidgets('Add to cart, then the bar offers the cart', (tester) async {
    _phone(tester);
    final container = await _pump(
      tester,
      _Stub(() async => PartDetails.fromApi(_apiPart())),
    );

    await tester.tap(find.text(l10n.partAddToCart));
    await tester.pump();
    expect(container.read(cartProvider), {'l-1': 1});
    expect(find.textContaining(l10n.partInCart), findsOneWidget);
  });

  testWidgets('A part no longer on sale says so', (tester) async {
    _phone(tester);
    await _pump(tester, _Stub(() async => throw const PartNotFound()));
    expect(find.text(l10n.partNotFoundTitle), findsOneWidget);
    expect(find.text(l10n.partAddToCart), findsNothing);
  });

  testWidgets('A network error offers to try again', (tester) async {
    _phone(tester);
    final repository = _Stub(() async => throw Exception('offline'));
    await _pump(tester, repository);
    expect(find.text(l10n.partLoadError), findsOneWidget);

    await tester.tap(find.text(l10n.searchRetry));
    await tester.pumpAndSettle();
    expect(repository.calls, 2);
  });

  testWidgets('No overflow at 320 px, French, large text', (tester) async {
    _phone(tester, const Size(320, 700));
    await _pump(
      tester,
      _Stub(() async => PartDetails.fromApi(_apiPart())),
      locale: const Locale('fr'),
      textScale: 1.5,
    );
    expect(find.text('Alternateurs'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
