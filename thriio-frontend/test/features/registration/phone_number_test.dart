import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thriio/features/common/auth/domain/entities/workshop_registration.dart';
import 'package:thriio/features/common/registration/domain/phone_number.dart';
import 'package:thriio/features/common/registration/presentation/widgets/phone_country_prefix.dart';
import 'package:thriio/l10n/app_localizations.dart';
import 'package:thriio/l10n/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('Calling codes and flags', () {
    expect(SupportedCountry.fr.dialCode, '+33');
    expect(SupportedCountry.be.dialCode, '+32');
    expect(SupportedCountry.lu.dialCode, '+352');
    expect(SupportedCountry.ch.dialCode, '+41');
    expect(SupportedCountry.mc.dialCode, '+377');
    expect(SupportedCountry.fr.flag, '🇫🇷');
    expect(SupportedCountry.be.flag, '🇧🇪');
  });

  test('The leading 0 is dropped where it is dialled at home', () {
    expect(
      PhoneRules.toE164(SupportedCountry.fr, '06 12 34 56 78'),
      '+33612345678',
    );
    expect(
      PhoneRules.toE164(SupportedCountry.be, '0470.12.34.56'),
      '+32470123456',
    );
    expect(
      PhoneRules.toE164(SupportedCountry.ch, '079 123 45 67'),
      '+41791234567',
    );
    expect(
      PhoneRules.toE164(SupportedCountry.lu, '621 123 456'),
      '+352621123456',
    );
    expect(PhoneRules.toE164(SupportedCountry.fr, ''), '');
  });

  test('Number length is checked for the chosen country', () {
    String? check(SupportedCountry country, String typed) =>
        PhoneRules.validate(l10n, country, typed);

    expect(check(SupportedCountry.fr, ''), l10n.phoneRequired);
    expect(check(SupportedCountry.fr, '6 12 34 56 78'), isNull);
    expect(check(SupportedCountry.fr, '06 12 34 56 78'), isNull);
    expect(check(SupportedCountry.fr, '6 12 34 56'), isNotNull);
    expect(check(SupportedCountry.fr, '6 12 34 56 78 9'), isNotNull);
    expect(check(SupportedCountry.fr, '6 12 34 abc'), isNotNull);

    expect(check(SupportedCountry.be, '470 12 34 56'), isNull); // mobile
    expect(check(SupportedCountry.be, '2 123 45 67'), isNull); // Brussels
    expect(check(SupportedCountry.be, '12 34 56'), isNotNull);

    expect(check(SupportedCountry.ch, '79 123 45 67'), isNull);
    expect(check(SupportedCountry.ch, '79 123 45'), isNotNull);

    expect(check(SupportedCountry.mc, '6 12 34 56 78'), isNull);
    expect(check(SupportedCountry.mc, '98 12 34 56'), isNull);

    expect(check(SupportedCountry.lu, '621 123 456'), isNull);

    expect(
      check(SupportedCountry.fr, '123'),
      'Enter a valid number (France, +33), e.g. 6 12 34 56 78',
    );
  });

  test('Stored numbers are split back into code and number', () {
    expect(PhoneRules.parse('+33612345678'), (
      SupportedCountry.fr,
      '612345678',
    ));
    expect(PhoneRules.parse('+352621123456'), (
      SupportedCountry.lu,
      '621123456',
    ));
    expect(PhoneRules.parse('+377612345678'), (
      SupportedCountry.mc,
      '612345678',
    ));
    expect(PhoneRules.parse('0032 470 12 34 56'), (
      SupportedCountry.be,
      '470123456',
    ));
    // Older numbers saved without a code keep the fallback country.
    expect(PhoneRules.parse('06 12 34 56 78', fallback: SupportedCountry.fr), (
      SupportedCountry.fr,
      '612345678',
    ));
  });

  test('The code follows the address country until one is picked', () {
    final phone = PhoneNumberController();
    addTearDown(phone.dispose);

    phone.followCountry(SupportedCountry.be);
    expect(phone.country.value, SupportedCountry.be);

    phone.pick(SupportedCountry.ch);
    phone.followCountry(SupportedCountry.fr);
    expect(phone.country.value, SupportedCountry.ch);

    phone.number.text = '079 123 45 67';
    expect(phone.e164, '+41791234567');
  });

  testWidgets('The prefix lists the countries and picks one', (tester) async {
    final phone = PhoneNumberController();
    addTearDown(phone.dispose);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TextField(
            controller: phone.number,
            decoration: InputDecoration(
              prefixIcon: PhoneCountryPrefix(controller: phone),
            ),
          ),
        ),
      ),
    );

    expect(find.text('+33'), findsOneWidget);
    await tester.tap(find.text('+33'));
    await tester.pumpAndSettle();

    for (final name in [
      'France',
      'Belgium',
      'Luxembourg',
      'Switzerland',
      'Monaco',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    await tester.tap(find.text('Belgium'));
    await tester.pumpAndSettle();

    expect(phone.country.value, SupportedCountry.be);
    expect(find.text('+32'), findsOneWidget);
  });
}
