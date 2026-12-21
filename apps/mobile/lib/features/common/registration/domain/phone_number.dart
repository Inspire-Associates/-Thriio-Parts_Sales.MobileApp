import 'package:flutter/widgets.dart';

import '../../../../l10n/app_localizations.dart';
import '../../auth/domain/entities/workshop_registration.dart';
import '../presentation/widgets/address_fields.dart' show countryName;

/// Calling code and number rules of each supported country.
///
/// Lengths count the national number without the leading 0 that is
/// dialled inside the country ("06 12 34 56 78" is 9 digits in France).
extension PhoneCountryRules on SupportedCountry {
  /// "+33".
  String get dialCode => switch (this) {
    SupportedCountry.fr => '+33',
    SupportedCountry.be => '+32',
    SupportedCountry.lu => '+352',
    SupportedCountry.ch => '+41',
    SupportedCountry.mc => '+377',
  };

  /// Regional indicator emoji.
  String get flag => String.fromCharCodes(
    isoCode.codeUnits.map((unit) => 0x1F1E6 + unit - 0x41),
  );

  /// Allowed national number lengths.
  (int, int) get phoneDigits => switch (this) {
    SupportedCountry.fr => (9, 9),
    SupportedCountry.be => (8, 9),
    SupportedCountry.lu => (4, 11),
    SupportedCountry.ch => (9, 9),
    SupportedCountry.mc => (8, 9),
  };

  /// Placeholder of the number field, a mobile number.
  String get phoneExample => switch (this) {
    SupportedCountry.fr => '6 12 34 56 78',
    SupportedCountry.be => '470 12 34 56',
    SupportedCountry.lu => '621 123 456',
    SupportedCountry.ch => '79 123 45 67',
    SupportedCountry.mc => '6 12 34 56 78',
  };

  /// France, Belgium and Switzerland dial a 0 before the national number.
  bool get _hasTrunkZero =>
      this == SupportedCountry.fr ||
      this == SupportedCountry.be ||
      this == SupportedCountry.ch;
}

/// Phone number rules: the API stores "+33612345678" (E.164).
abstract final class PhoneRules {
  /// The national digits typed, without separators or the leading 0.
  /// A pasted "+33 6 12 ..." or "0033 6 12 ..." for [country] works too.
  static String nationalDigits(SupportedCountry country, String typed) {
    var digits = _withoutOwnCode(country, typed).replaceAll(RegExp(r'\D'), '');
    if (country._hasTrunkZero && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits;
  }

  /// "+33 (0)6 12" -> "(0)6 12" for France; other text is unchanged.
  static String _withoutOwnCode(SupportedCountry country, String typed) {
    final text = typed.trim();
    final compact = text.replaceAll(RegExp(r'[\s().-]'), '');
    final international = compact.startsWith('00')
        ? '+${compact.substring(2)}'
        : compact;
    if (!international.startsWith(country.dialCode)) return text;
    return international.substring(country.dialCode.length);
  }

  /// "612345678" -> "6 12 34 56 78", grouped like [phoneExample] when the
  /// length is the same; other numbers are left as they are.
  static String group(SupportedCountry country, String digits) {
    final groups = country.phoneExample.split(' ').map((g) => g.length);
    if (digits.length != groups.fold(0, (sum, g) => sum + g)) return digits;
    final parts = <String>[];
    var start = 0;
    for (final size in groups) {
      parts.add(digits.substring(start, start + size));
      start += size;
    }
    return parts.join(' ');
  }

  /// "+33612345678"; empty when nothing was typed.
  static String toE164(SupportedCountry country, String typed) {
    final digits = nationalDigits(country, typed);
    return digits.isEmpty ? '' : '${country.dialCode}$digits';
  }

  /// Splits a stored number into country and national part. A number
  /// without a known calling code keeps [fallback] and its digits.
  static (SupportedCountry, String) parse(
    String? stored, {
    SupportedCountry fallback = SupportedCountry.fr,
  }) {
    final text = (stored ?? '').replaceAll(RegExp(r'[\s().-]'), '');
    if (text.isEmpty) return (fallback, '');

    final international = text.startsWith('00')
        ? '+${text.substring(2)}'
        : text;
    if (international.startsWith('+')) {
      // Longest codes first: +352 and +377 before +33 / +32.
      final byLength = [...SupportedCountry.values]
        ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));
      for (final country in byLength) {
        if (international.startsWith(country.dialCode)) {
          return (
            country,
            nationalDigits(
              country,
              international.substring(country.dialCode.length),
            ),
          );
        }
      }
    }
    return (fallback, nationalDigits(fallback, text));
  }

  /// Required number, valid for [country].
  static String? validate(
    AppLocalizations l10n,
    SupportedCountry country,
    String? typed,
  ) {
    final text = typed?.trim() ?? '';
    if (text.isEmpty) return l10n.phoneRequired;

    final digits = nationalDigits(country, text);
    final (min, max) = country.phoneDigits;
    // Another country's code ("+49 ...") is not stripped, so it fails here.
    final onlyNumberCharacters = RegExp(r'^[\d\s().-]+$')
        .hasMatch(_withoutOwnCode(country, text));
    if (!onlyNumberCharacters ||
        digits.length < min ||
        digits.length > max ||
        digits.startsWith('0')) {
      return l10n.phoneInvalidCountry(
        countryName(l10n, country),
        country.dialCode,
        country.phoneExample,
      );
    }
    return null;
  }
}

/// The phone field's state: the calling code picked and the number typed.
///
/// Until the user picks a code, [followCountry] keeps it in step with the
/// address country of the form.
class PhoneNumberController {
  PhoneNumberController({
    String? initial,
    SupportedCountry fallback = SupportedCountry.fr,
  }) {
    final (country, national) = PhoneRules.parse(initial, fallback: fallback);
    this.country = ValueNotifier(country);
    number = TextEditingController(text: PhoneRules.group(country, national));
    _picked = (initial ?? '').trim().isNotEmpty;
  }

  late final ValueNotifier<SupportedCountry> country;
  late final TextEditingController number;
  bool _picked = false;

  /// "+33612345678"; empty when no number was typed.
  String get e164 => PhoneRules.toE164(country.value, number.text);

  /// The user chose a calling code: it no longer follows the address.
  void pick(SupportedCountry value) {
    _picked = true;
    country.value = value;
  }

  /// The address country changed: use its code, unless one was picked.
  void followCountry(SupportedCountry value) {
    if (!_picked) country.value = value;
  }

  String? validate(AppLocalizations l10n, String? typed) =>
      PhoneRules.validate(l10n, country.value, typed);

  void dispose() {
    country.dispose();
    number.dispose();
  }
}
