import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/ai_analysis_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/ai_results_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/ocr_results_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/price_recommendation_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/photo_upload_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/vehicle_compatibility_screen.dart';
import 'package:thriio/features/seller/ai_scan/presentation/widgets/ai_top_bar.dart';
import 'package:thriio/features/seller/ai_scan/presentation/widgets/price_range_bar.dart';
import 'package:thriio/l10n/app_localizations.dart';

void main() {
  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(844, 390),
    Size(820, 1180),
  ]) {
    for (final language in ['en', 'fr']) {
      for (final (scale, page) in [
        for (final page in [
          'results',
          'results editing',
          'OCR',
          'OCR editing',
          'vehicles',
          'vehicles editing',
          'price',
          'price editing',
        ]) ...[(1.0, page), (1.6, page)],
      ]) {
        testWidgets('$page fits $size, $language, text x$scale', (
          tester,
        ) async {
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
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Builder(
                builder: (context) {
                  final result = SimulatedAiAnalysis.sampleIdentification(
                    AppLocalizations.of(context),
                  );
                  const logo = SizedBox(width: 114, height: 36);
                  const photos = [
                    PartPhoto(
                      id: '1',
                      angle: PhotoAngle.main,
                      demoAsset: 'headlight_main.png',
                    ),
                  ];
                  if (page.startsWith('price')) {
                    return PriceRecommendationScreen(
                      topBar: const AiTopBar(logo: logo),
                      request: AiResultsRequest(photos: photos, result: result),
                      onDone: (_) {},
                    );
                  }
                  if (page.startsWith('vehicles')) {
                    return VehicleCompatibilityScreen(
                      topBar: const AiTopBar(logo: logo),
                      request: AiResultsRequest(photos: photos, result: result),
                      onDone: (_) {},
                    );
                  }
                  if (page.startsWith('OCR')) {
                    return OcrResultsScreen(
                      logo: logo,
                      request: AiResultsRequest(photos: photos, result: result),
                      onUse: (_) {},
                    );
                  }
                  return AiResultsScreen(
                    logo: logo,
                    request: AiResultsRequest(photos: photos, result: result),
                    onUse: (_) {},
                  );
                },
              ),
            ),
          );
          if (page.endsWith('editing')) {
            await tester.tap(find.byIcon(Icons.edit_outlined));
            await tester.pumpAndSettle();
            if (page != 'vehicles editing') {
              expect(find.byType(TextFormField).hitTestable(), findsWidgets);
            }
          }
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

  testWidgets('dragging along the price range changes the price', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    int? used;
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => PriceRecommendationScreen(
            topBar: const AiTopBar(logo: SizedBox()),
            request: AiResultsRequest(
              photos: const [],
              result: SimulatedAiAnalysis.sampleIdentification(
                AppLocalizations.of(context),
              ),
            ),
            onDone: (request) => used = request.details.priceCents,
          ),
        ),
      ),
    );
    final bar = find.descendant(
      of: find.byType(PriceRangeBar),
      matching: find.byType(GestureDetector),
    );
    Finder shown(String price) =>
        find.descendant(of: bar, matching: find.text(price));
    // The price at [position], 0 to 1, along the bar.
    Offset at(double position) {
      final area = tester.getRect(bar);
      return Offset(
        area.left + 16 + (area.width - 32) * position,
        area.bottom - 16,
      );
    }

    expect(shown('€96'), findsOneWidget);
    expect(find.text('Use Suggested Price'), findsOneWidget);

    // Locked until the seller asks for a price of their own.
    await tester.dragFrom(at(19 / 33), const Offset(-150, 0));
    await tester.tapAt(at(0));
    await tester.pump();
    expect(shown('€96'), findsOneWidget);

    await tester.tap(find.text('Set My Own Price'));
    await tester.pumpAndSettle();
    expect(find.text('96.00').hitTestable(), findsWidgets);
    final finger = await tester.startGesture(at(19 / 33));
    await finger.moveTo(at(0.4));
    await finger.moveTo(at(10 / 33));
    await tester.pump();
    expect(shown('€87'), findsOneWidget);
    await finger.moveTo(at(0) - const Offset(200, 0));
    await tester.pump();
    expect(shown('€77'), findsOneWidget);
    await finger.moveTo(at(23 / 33));
    await finger.up();
    await tester.pump();
    expect(shown('€100'), findsOneWidget);
    expect(find.text('(Your price)'), findsOneWidget);
    await tester.tap(find.text('Use My Price'));
    expect(used, 10000);

    // The field and the marker follow each other.
    await tester.enterText(find.byType(TextFormField), '85.50');
    await tester.pump();
    expect(shown('€85.50'), findsOneWidget);
    await tester.tapAt(at(1));
    await tester.pump();
    expect(find.text('110.00'), findsOneWidget);

    // Cancel: the suggested price again, and locked.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(shown('€96'), findsOneWidget);
    await tester.tapAt(at(1));
    await tester.pump();
    expect(shown('€96'), findsOneWidget);
    await tester.tap(find.text('Use Suggested Price'));
    expect(used, 9600);
  });
}
