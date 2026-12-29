import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/features/seller/registration/presentation/widgets/seller_ui.dart';
import 'package:thriio/l10n/app_localizations.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      for (final size in [44.0, 48.0]) {
        testWidgets('−, number and + share one line: ${platform.name}, '
            'text x$scale, $size px', (tester) async {
          final form = GlobalKey<FormState>();
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(platform: platform),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: Form(
                    key: form,
                    child: SellerQuantityRow(
                      controller: TextEditingController(text: '1'),
                      onStep: (_) {},
                      size: size,
                      style: const TextStyle(fontSize: 16),
                      decoration: sellerInputDecoration(icon: Icons.add),
                      buttonColor: Colors.white,
                      iconColor: Colors.black,
                      validator: (_) => 'Wrong',
                    ),
                  ),
                ),
              ),
            ),
          );

          Finder button(IconData icon) => find.descendant(
            of: find.widgetWithIcon(IconButton, icon),
            matching: find.byType(Material),
          );
          final minus = tester.getRect(button(Icons.remove_rounded).first);
          final plus = tester.getRect(button(Icons.add_rounded).first);
          final box = tester.getRect(find.byType(TextFormField));
          final number = tester.getRect(find.byType(EditableText));
          expect((minus.top, minus.bottom), (box.top, box.bottom));
          expect((plus.top, plus.bottom), (box.top, box.bottom));
          expect(number.center.dy, moreOrLessEquals(box.center.dy, epsilon: 1));

          // An error goes under the number; the buttons stay.
          form.currentState!.validate();
          await tester.pumpAndSettle();
          expect(find.text('Wrong'), findsOneWidget);
          expect(tester.getRect(button(Icons.remove_rounded).first), minus);
          expect(
            tester.getRect(find.byType(EditableText)).center.dy,
            moreOrLessEquals(minus.center.dy, epsilon: 1),
          );
        });
      }
    }
  }
}
