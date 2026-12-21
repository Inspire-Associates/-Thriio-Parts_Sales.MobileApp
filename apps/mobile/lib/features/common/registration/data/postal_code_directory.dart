import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../auth/domain/entities/workshop_registration.dart';

/// Known postal codes per country, read from CSV files in
/// [assetDirectory] (`fr.csv`, `be.csv`, `lu.csv`, `ch.csv`, `mc.csv`).
///
/// The files use the GeoNames postal-code layout: a header row with
/// `postal_code` and `place_name` columns (comma or tab separated). A file
/// without a header is read in GeoNames column order
/// (country, postal code, place name, ...).
///
/// A country without a file is not covered: its postal codes are only
/// checked for format.
class PostalCodeDirectory {
  const PostalCodeDirectory(this._codes);

  const PostalCodeDirectory.empty() : _codes = const {};

  /// Builds a directory from CSV text per country (used by tests too).
  factory PostalCodeDirectory.fromCsv(Map<SupportedCountry, String> files) {
    return PostalCodeDirectory({
      for (final entry in files.entries) entry.key: parseCsv(entry.value),
    });
  }

  static const String assetDirectory = 'assets/data/postal_codes';

  final Map<SupportedCountry, Map<String, Set<String>>> _codes;

  /// Loads every country file that exists in [bundle].
  static Future<PostalCodeDirectory> loadFromAssets(AssetBundle bundle) async {
    final codes = <SupportedCountry, Map<String, Set<String>>>{};

    for (final country in SupportedCountry.values) {
      final path = '$assetDirectory/${country.isoCode.toLowerCase()}.csv';

      try {
        // load + decode (not loadString) so big files skip the isolate hop.
        final data = await bundle.load(path);
        final text = utf8.decode(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        final parsed = parseCsv(text);
        if (parsed.isNotEmpty) codes[country] = parsed;
      } on FlutterError {
        // No file for this country: format check only.
      } on FormatException {
        // Not UTF-8: treat as missing.
      }
    }

    return PostalCodeDirectory(codes);
  }

  /// True when a CSV file was loaded for [country].
  bool covers(SupportedCountry country) => _codes.containsKey(country);

  /// True when [postalCode] is listed for [country].
  bool contains(SupportedCountry country, String postalCode) {
    final key = normalize(postalCode);
    return key != null && (_codes[country]?.containsKey(key) ?? false);
  }

  /// Place names for [postalCode], empty if unknown.
  Set<String> placesFor(SupportedCountry country, String postalCode) {
    final key = normalize(postalCode);
    if (key == null) return const {};
    return _codes[country]?[key] ?? const {};
  }

  /// True when [city] is one of the places of [postalCode]. Countries
  /// without a file, and unknown codes, are not checked here (see
  /// [covers] and [contains]).
  ///
  /// Case, accents, hyphens and "St" / "Ste" don't matter, and a city
  /// name alone matches its districts ("Paris" for "Paris 02").
  bool matchesCity(SupportedCountry country, String postalCode, String city) {
    final places = placesFor(country, postalCode);
    if (places.isEmpty) return true;

    final wanted = comparablePlace(city);
    if (wanted.isEmpty) return true;

    for (final place in places) {
      final known = comparablePlace(place);
      if (known == wanted) return true;
      // "Lyon 06" -> "Lyon"; "Marseille 01" -> "Marseille".
      final withoutDistrict = known.replaceFirst(RegExp(r' \d+( \w+)*$'), '');
      if (withoutDistrict == wanted) return true;
    }
    return false;
  }

  static const Map<String, String> _accents = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'á': 'a',
    'ã': 'a',
    'å': 'a',
    'ç': 'c',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'í': 'i',
    'ì': 'i',
    'ô': 'o',
    'ö': 'o',
    'ó': 'o',
    'ò': 'o',
    'õ': 'o',
    'û': 'u',
    'ü': 'u',
    'ù': 'u',
    'ú': 'u',
    'ÿ': 'y',
    'ñ': 'n',
    'œ': 'oe',
    'æ': 'ae',
    'ß': 'ss',
  };

  /// "Saint-Étienne CEDEX 2" -> "saint etienne".
  static String comparablePlace(String value) {
    final lower = value.toLowerCase();
    final plain = StringBuffer();
    for (final char in lower.split('')) {
      plain.write(_accents[char] ?? char);
    }
    var text = plain
        .toString()
        .replaceAll(RegExp(r"[-'’.,/()]"), ' ')
        .replaceAll(RegExp(r'\bcedex\b.*$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    text = text
        .replaceAll(RegExp(r'\bste\b'), 'sainte')
        .replaceAll(RegExp(r'\bst\b'), 'saint');
    return text;
  }

  /// Lookup key: the digits of the code, so `L-1009`, `94391 CEDEX` and
  /// `94391` all match their plain number.
  static String? normalize(String raw) {
    return RegExp(r'\d+').firstMatch(raw.toUpperCase())?.group(0);
  }

  /// Postal code -> place names.
  static Map<String, Set<String>> parseCsv(String content) {
    final lines = const LineSplitter()
        .convert(content.replaceFirst('﻿', ''))
        .where((line) => line.trim().isNotEmpty)
        .toList();

    if (lines.isEmpty) return {};

    final delimiter = lines.first.contains('\t') ? '\t' : ',';
    final header = _splitLine(
      lines.first,
      delimiter,
    ).map((cell) => cell.trim().toLowerCase()).toList();

    var postalIndex = header.indexOf('postal_code');
    var placeIndex = header.indexOf('place_name');
    var firstRow = 1;

    if (postalIndex < 0) {
      // No header: GeoNames order.
      postalIndex = 1;
      placeIndex = 2;
      firstRow = 0;
    }

    final codes = <String, Set<String>>{};

    for (final line in lines.skip(firstRow)) {
      final cells = _splitLine(line, delimiter);
      if (postalIndex >= cells.length) continue;

      final key = normalize(cells[postalIndex]);
      if (key == null) continue;

      final places = codes.putIfAbsent(key, () => <String>{});
      if (placeIndex >= 0 && placeIndex < cells.length) {
        final place = cells[placeIndex].trim();
        if (place.isNotEmpty) places.add(place);
      }
    }

    return codes;
  }

  /// Splits one CSV line, honouring double-quoted cells.
  static List<String> _splitLine(String line, String delimiter) {
    final cells = <String>[];
    final cell = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final char = line[i];

      if (char == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (char == delimiter && !inQuotes) {
        cells.add(cell.toString());
        cell.clear();
      } else {
        cell.write(char);
      }
    }

    cells.add(cell.toString());
    return cells;
  }
}
