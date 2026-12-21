import 'package:flutter_test/flutter_test.dart';

import 'package:thriio/core/utils/form_validators.dart';
import 'package:thriio/l10n/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('VAT numbers are required and checked per country', () {
    String? vat(String value) => FormRules.validateVat(l10n, value);

    expect(vat(''), l10n.vatRequired);
    expect(vat('FR123'), l10n.vatInvalid);
    expect(vat('DE123456789'), l10n.vatInvalid);

    expect(vat('FR44732829320'), isNull);
    expect(vat('fr 44 732.829.320'), isNull);
    expect(vat('BE0123456789'), isNull);
    expect(vat('LU12345678'), isNull);
    expect(vat('CHE-123.456.789 TVA'), isNull);
    expect(FormRules.normalizeVat('fr 44 732.829-320'), 'FR44732829320');
  });

  test('Street numbers: digits first, with an optional suffix', () {
    String? number(String value) => FormRules.validateStreetNumber(l10n, value);

    expect(number(''), l10n.fieldRequired);
    expect(number('bis'), l10n.streetNumberInvalid);
    for (final ok in ['12', '12B', '12 bis', '4-6', '117/3']) {
      expect(number(ok), isNull, reason: ok);
    }
  });

  test('Password rules match the Create New Password checklist', () {
    expect(const PasswordRules('weak').score, 1); // lowercase only
    expect(const PasswordRules('weak').isValid, isFalse);
    expect(const PasswordRules('Garage2026').isValid, isFalse); // no special
    expect(const PasswordRules('Garage#2026').isValid, isTrue);
    expect(const PasswordRules('G#1a').hasLength, isFalse);
  });
}
