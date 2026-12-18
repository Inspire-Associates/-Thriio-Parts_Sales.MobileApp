import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:thriio/features/common/auth/domain/entities/workshop_registration.dart';
import 'package:thriio/features/common/registration/data/postal_code_directory.dart';

void main() {
  test('Reads the bundled France CSV', () {
    final csv = File('${PostalCodeDirectory.assetDirectory}/fr.csv')
        .readAsStringSync();
    final directory = PostalCodeDirectory.fromCsv({SupportedCountry.fr: csv});

    expect(directory.covers(SupportedCountry.fr), isTrue);
    expect(directory.covers(SupportedCountry.be), isFalse);

    // "95701 CEDEX 1" in the file matches the plain number.
    expect(directory.contains(SupportedCountry.fr, '95701'), isTrue);
    expect(
      directory.placesFor(SupportedCountry.fr, '95701'),
      contains('Roissy Charles-de-Gaulle'),
    );
    expect(directory.contains(SupportedCountry.fr, '99999'), isFalse);

    // The full list, not a sample.
    expect(directory.placesFor(SupportedCountry.fr, '69006'), contains('Lyon'));
    expect(directory.contains(SupportedCountry.fr, '13001'), isTrue);
  });

  test('Reads the bundled Belgium CSV, in French, Dutch and German', () {
    final csv = File('${PostalCodeDirectory.assetDirectory}/be.csv')
        .readAsStringSync();
    final directory = PostalCodeDirectory.fromCsv({SupportedCountry.be: csv});
    bool matches(String code, String city) =>
        directory.matchesCity(SupportedCountry.be, code, city);

    expect(directory.covers(SupportedCountry.be), isTrue);
    expect(directory.contains(SupportedCountry.be, '1000'), isTrue);
    expect(directory.contains(SupportedCountry.be, '9999'), isFalse);
    // Source fix: Zichem is 3271, not "9".
    expect(directory.contains(SupportedCountry.be, '9'), isFalse);
    expect(matches('3271', 'Zichem'), isTrue);

    expect(matches('4000', 'Liège'), isTrue);
    expect(matches('4000', 'Luik'), isTrue);
    expect(matches('4000', 'Lüttich'), isTrue);
    expect(matches('2000', 'Antwerpen'), isTrue);
    expect(matches('2000', 'Anvers'), isTrue);
    // A Brussels commune or "Bruxelles" itself.
    expect(matches('1050', 'Ixelles'), isTrue);
    expect(matches('1050', 'Bruxelles'), isTrue);
    expect(matches('1050', 'Brussel'), isTrue);

    expect(matches('4000', 'Namur'), isFalse);
    expect(matches('2000', 'Bruxelles'), isFalse);
  });

  PostalCodeDirectory bundled(SupportedCountry country) {
    final file = '${country.isoCode.toLowerCase()}.csv';
    final csv = File('${PostalCodeDirectory.assetDirectory}/$file')
        .readAsStringSync();
    return PostalCodeDirectory.fromCsv({country: csv});
  }

  test('Reads the bundled Luxembourg CSV', () {
    const lu = SupportedCountry.lu;
    final directory = bundled(lu);
    bool matches(String code, String city) =>
        directory.matchesCity(lu, code, city);

    expect(directory.covers(lu), isTrue);
    expect(directory.contains(lu, 'L-1111'), isTrue);
    expect(directory.contains(lu, '0000'), isFalse);
    expect(matches('1111', 'Luxembourg'), isTrue);
    expect(matches('1110', 'Findel'), isTrue);
    expect(matches('4010', 'Esch-sur-Alzette'), isTrue);
    expect(matches('4010', 'esch sur alzette'), isTrue);
    expect(matches('4010', 'Luxembourg'), isFalse);
  });

  test('Reads the bundled Switzerland CSV', () {
    const ch = SupportedCountry.ch;
    final directory = bundled(ch);
    bool matches(String code, String city) =>
        directory.matchesCity(ch, code, city);

    expect(directory.covers(ch), isTrue);
    expect(directory.contains(ch, '8001'), isTrue);
    // Liechtenstein codes are in the source but aren't Swiss.
    expect(directory.contains(ch, '9490'), isFalse);
    expect(matches('8001', 'Zürich'), isTrue);
    expect(matches('8001', 'Zurich'), isTrue);
    expect(matches('1201', 'Genève'), isTrue);
    // Without the canton suffix, and "St" abbreviations.
    expect(matches('1020', 'Renens'), isTrue);
    expect(matches('1020', 'Renens VD'), isTrue);
    expect(matches('2610', 'Saint-Imier'), isTrue);
    expect(matches('2610', 'St-Imier'), isTrue);
    expect(matches('9000', 'St. Gallen'), isTrue);
    expect(matches('8001', 'Genève'), isFalse);
  });

  test('Reads the bundled Monaco CSV', () {
    const mc = SupportedCountry.mc;
    final directory = bundled(mc);
    bool matches(String code, String city) =>
        directory.matchesCity(mc, code, city);

    expect(directory.covers(mc), isTrue);
    expect(directory.contains(mc, '98000'), isTrue);
    expect(directory.contains(mc, '98001'), isFalse);
    expect(matches('98000', 'Monaco'), isTrue);
    expect(matches('98000', 'Monte-Carlo'), isTrue);
    expect(matches('98000', 'Monte Carlo'), isTrue);
    expect(matches('98000', 'La Condamine'), isTrue);
    expect(matches('98000', 'Fontvieille'), isTrue);
    expect(matches('98000', 'Nice'), isFalse);
  });

  test('Handles quotes, tabs, no header and prefixes', () {
    final quoted = PostalCodeDirectory.parseCsv(
      'postal_code,place_name\n"1000","Bruxelles, Ville"\n',
    );
    expect(quoted['1000'], {'Bruxelles, Ville'});

    final geonames = PostalCodeDirectory.parseCsv(
      'LU\tL-1009\tLuxembourg\tDistrict de Luxembourg\n',
    );
    expect(geonames.keys, ['1009']);

    final directory = PostalCodeDirectory({SupportedCountry.lu: geonames});
    expect(directory.contains(SupportedCountry.lu, 'L-1009'), isTrue);
    expect(directory.contains(SupportedCountry.lu, '1009'), isTrue);
  });

  test('The postal code must belong to the city typed', () {
    final directory = PostalCodeDirectory.fromCsv({
      SupportedCountry.fr:
          'postal_code,place_name\n'
          '75002,Paris\n75002,Paris 02\n69006,Lyon 06\n'
          '42000,Saint-Étienne\n01000,Bourg-en-Bresse\n',
    });
    bool matches(String code, String city) =>
        directory.matchesCity(SupportedCountry.fr, code, city);

    expect(matches('75002', 'Paris'), isTrue);
    expect(matches('75002', 'paris 02'), isTrue);
    // A city name alone matches its districts.
    expect(matches('69006', 'Lyon'), isTrue);
    // Accents, hyphens, case and "St" don't matter.
    expect(matches('42000', 'saint etienne'), isTrue);
    expect(matches('42000', 'St-Etienne'), isTrue);
    expect(matches('01000', 'BOURG EN BRESSE'), isTrue);

    expect(matches('75002', 'Lyon'), isFalse);
    expect(matches('69006', 'Paris'), isFalse);
    // Unknown codes and countries without a list aren't judged here.
    expect(matches('99999', 'Paris'), isTrue);
    expect(
      directory.matchesCity(SupportedCountry.lu, '1009', 'Anywhere'),
      isTrue,
    );
  });
}
