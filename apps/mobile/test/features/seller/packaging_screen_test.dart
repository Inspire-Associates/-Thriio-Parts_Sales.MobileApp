import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/features/seller/ai_scan/domain/part_packaging.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/ai_analysis_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/ai_results_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/packaging_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/photo_upload_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/widgets/ai_results_widgets.dart';
import 'package:thriio/features/seller/ai_scan/presentation/widgets/ai_top_bar.dart';
import 'package:thriio/l10n/app_localizations.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 1100),
    String language = 'en',
    double textScale = 1,
    PartPackaging packaging = const PartPackaging(),
    ValueChanged<PartPackaging>? onContinue,
    VoidCallback? onCart,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            final request = AiResultsRequest(
              photos: const [
                PartPhoto(
                  id: '1',
                  angle: PhotoAngle.main,
                  demoAsset: 'headlight_main.png',
                ),
              ],
              result: SimulatedAiAnalysis.sampleIdentification(
                AppLocalizations.of(context),
              ),
            );
            return PackagingScreen(
              topBar: AiTopBar(
                logo: const SizedBox(width: 114, height: 36),
                cartCount: 3,
                onNotifications: () {},
                onCart: onCart ?? () {},
              ),
              request: request.withDetails(
                request.details.copyWith(packaging: packaging),
              ),
              onContinue: (request) =>
                  onContinue?.call(request.details.packaging),
              onSaveForLater: (_) {},
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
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
          await open(tester, size: size, language: language, textScale: scale);
          // With errors showing as well.
          for (var i = 0; i < 4; i++) {
            await tester.enterText(find.byType(TextFormField).at(i), '0');
          }
          await tester.pump();
          await tester.tap(find.byIcon(Icons.check_rounded).last);
          await tester.pumpAndSettle();
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -900),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('the sizes and weight are required to continue', (tester) async {
    PartPackaging? done;
    await open(tester, onContinue: (packaging) => done = packaging);
    expect(
      find.text('Package Dimensions', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Package Weight', findRichText: true), findsOneWidget);
    // Packing and notes stay optional.
    expect(find.textContaining('Optional', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Continue to Price'));
    await tester.pumpAndSettle();
    expect(find.text('Required to sell this part'), findsNWidgets(4));
    expect(done, isNull);
  });

  testWidgets('what is filled in goes on', (tester) async {
    PartPackaging? done;
    await open(tester, onContinue: (packaging) => done = packaging);

    final fields = find.byType(TextFormField);
    for (final (i, text) in ['56', '28,5', '25', '4.8'].indexed) {
      await tester.enterText(fields.at(i), text);
    }
    await tester.ensureVisible(find.text('Fragile Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fragile Item'));
    await tester.enterText(find.byType(TextField).last, 'Handle with care.');
    await tester.pump();
    expect(find.text('17 / 200'), findsOneWidget);
    await tester.tap(find.text('Continue to Price'));
    await tester.pumpAndSettle();

    expect(find.text('28.5 cm'), findsOneWidget);
    expect(find.text('4.80 kg'), findsOneWidget);
    expect(done?.lengthCm, 56);
    expect(done?.widthCm, 28.5);
    expect(done?.weightKg, 4.8);
    expect(done?.options, {PackingOption.standard, PackingOption.fragile});
    expect(done?.notes, 'Handle with care.');
  });

  testWidgets('the packing boxes are equal, their ticks clear of the border', (
    tester,
  ) async {
    await open(
      tester,
      size: const Size(390, 1400),
      packaging: PartPackaging(options: PackingOption.values.toSet()),
    );
    final heights = <double>{};
    for (final title in [
      'Standard Packing',
      'Fragile Item',
      'Water Protection',
    ]) {
      final box = find.ancestor(
        of: find.text(title),
        matching: find.byType(Stack),
      );
      final tile = tester.getRect(box.first);
      final tick = tester.getRect(
        find.descendant(of: box.first, matching: find.byType(CircleAvatar)),
      );
      heights.add(tile.height);
      expect(tick.top - tile.top, greaterThanOrEqualTo(5));
      expect(tile.right - tick.right, greaterThanOrEqualTo(5));
      expect(tick.bottom, lessThan(tester.getRect(find.text(title)).top));
    }
    expect(heights, hasLength(1));
  });

  testWidgets('the weight is as wide as its card, from the left', (
    tester,
  ) async {
    await open(tester);
    final card = tester.getRect(
      find
          .ancestor(of: find.text('Weight'), matching: find.byType(AiCard))
          .first,
    );
    final field = tester.getRect(find.byType(TextFormField).at(3));
    final label = tester.getRect(find.text('Weight'));
    expect(label.left - card.left, lessThan(50));
    expect(card.right - field.right, lessThan(20));
    expect(tester.getRect(find.text('0 kg')).left - label.right, lessThan(20));
  });

  testWidgets('a size no parcel has is refused', (tester) async {
    PartPackaging? done;
    await open(tester, onContinue: (packaging) => done = packaging);
    final fields = find.byType(TextFormField);
    for (final (i, text) in ['5600', '28', '25', '4800'].indexed) {
      await tester.enterText(fields.at(i), text);
    }
    await tester.tap(find.text('Continue to Price'));
    await tester.pumpAndSettle();
    expect(find.text('Too large'), findsNWidgets(2));
    expect(done, isNull);
  });

  test('goes to the API in mm and grams, and back', () {
    const packaging = PartPackaging(
      lengthCm: 56,
      widthCm: 28.55,
      weightKg: 4.8,
      options: {PackingOption.water, PackingOption.standard},
      notes: 'Handle with care.',
    );
    final json = packaging.toJson();
    expect(json, {
      'packageLengthMm': 560,
      'packageWidthMm': 286,
      'packageHeightMm': null,
      'packageWeightG': 4800,
      'packingOptions': ['STANDARD', 'WATER_PROTECTION'],
      'handlingNotes': 'Handle with care.',
    });
    final back = PartPackaging.fromJson(json);
    expect(back.toJson(), json);
    expect(back.heightCm, isNull);
    expect(back.weightKg, 4.8);
  });

  testWidgets('zero is not a size', (tester) async {
    PartPackaging? done;
    await open(tester, onContinue: (packaging) => done = packaging);
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.tap(find.text('Continue to Price'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a number above 0'), findsOneWidget);
    expect(done, isNull);

    // Emptied again, it is no error.
    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.pumpAndSettle();
    expect(find.text('Enter a number above 0'), findsNothing);
    await tester.tap(find.text('Continue to Price'));
    expect(done?.lengthCm, isNull);
  });

  testWidgets('inches convert, and back without drifting', (tester) async {
    PartPackaging? done;
    await open(
      tester,
      packaging: const PartPackaging(
        lengthCm: 56,
        widthCm: 28,
        heightCm: 25,
        weightKg: 4.8,
      ),
      onContinue: (packaging) => done = packaging,
    );
    expect(find.text('56.0 cm'), findsOneWidget);
    await tester.tap(find.text('inch'));
    await tester.pumpAndSettle();
    expect(find.text('22.0 inch'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(1), '10');
    await tester.tap(find.text('cm'));
    await tester.pumpAndSettle();
    expect(find.text('56.0 cm'), findsOneWidget);

    await tester.tap(find.text('Continue to Price'));
    await tester.pumpAndSettle();
    expect(done?.lengthCm, 56);
    expect(done?.widthCm, closeTo(25.4, 0.001));
  });

  testWidgets('the cart works', (tester) async {
    var opened = 0;
    await open(tester, onCart: () => opened++);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    expect(opened, 1);
  });
}
