import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thriio/features/seller/registration/presentation/widgets/seller_ui.dart';
import 'package:thriio/l10n/app_localizations.dart';

const _headers = [
  (
    'Garage Registration',
    'Register your garage / business and start selling on Thriio.',
    SellerAssets.garageHeader,
  ),
  (
    'Business Verification',
    'Verify your business to start selling securely on Thriio.',
    SellerAssets.verificationHeader,
  ),
  (
    'Verification Status',
    'Check your business verification progress and requirements.',
    SellerAssets.statusHeader,
  ),
];

/// The real heading font, so word widths match a phone (the default test
/// font draws every letter as a wide square).
Future<void> _loadFonts() async {
  final manrope = FontLoader('Manrope');
  for (final weight in [600, 700, 800]) {
    manrope.addFont(rootBundle.load('assets/fonts/manrope-$weight.ttf'));
  }
  await manrope.load();
}

void main() {
  setUpAll(_loadFonts);

  for (final width in [320.0, 360.0, 393.0, 430.0, 800.0]) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('Header text never under the picture: ${width}px, '
          'text x$textScale', (tester) async {
        tester.view.physicalSize = Size(width, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 1600),
                textScaler: TextScaler.linear(textScale),
              ),
              child: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      for (final (title, subtitle, image) in _headers)
                        SellerPageHeader(
                          icon: Icons.shield_outlined,
                          iconColor: SellerColors.purple,
                          title: title,
                          subtitle: subtitle,
                          image: image,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Layout overflow would have been reported as an exception.
        expect(tester.takeException(), isNull);

        final images = find.byType(Image).evaluate().toList();

        // Words wrap whole: "Verification" is never cut in two.
        for (final (title, _, _) in _headers) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(title),
          );
          var start = 0;
          for (final word in title.split(' ')) {
            final boxes = paragraph.getBoxesForSelection(
              TextSelection(
                baseOffset: start,
                extentOffset: start + word.length,
              ),
            );
            expect(
              boxes.map((TextBox box) => box.top).toSet(),
              hasLength(1),
              reason: '"$word" is split across lines at ${width}px',
            );
            start += word.length + 1;
          }
        }

        // The pictures are larger than the old 44%-wide, letterboxed ones.
        if (textScale == 1.0 && width >= 360) {
          for (final image in images) {
            final rect = tester.getRect(find.byWidget(image.widget));
            expect(rect.height, greaterThanOrEqualTo(80));
          }
        }

        for (final (title, subtitle, _) in _headers) {
          for (final text in [title, subtitle]) {
            final textRect = tester.getRect(find.text(text));
            expect(textRect.right, lessThanOrEqualTo(width - 12 + 0.5));
            for (final image in images) {
              final imageRect = tester.getRect(find.byWidget(image.widget));
              expect(
                textRect.overlaps(imageRect),
                isFalse,
                reason: '"$text" overlaps the picture at ${width}px',
              );
            }
          }
        }
      });
    }
  }
}
