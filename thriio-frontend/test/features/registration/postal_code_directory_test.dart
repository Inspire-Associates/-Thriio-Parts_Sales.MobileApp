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
}
