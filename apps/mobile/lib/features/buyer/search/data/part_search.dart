import '../../../../l10n/app_localizations.dart';

/// What the buyer typed in the one search box: words, a sentence or a part
/// number. The server works out which (see the API's query-parser.ts); the
/// phone only uses [looksLikeOemNumber] for hints.
class PartSearchQuery {
  const PartSearchQuery(this.text);

  final String text;

  /// Same search: same text ignoring case and outer spaces.
  bool sameAs(PartSearchQuery other) =>
      text.trim().toLowerCase() == other.text.trim().toLowerCase();

  /// "27060-0D120", "77 01 208 265": letters and digits only, 6 to 20 of
  /// them, at least 3 digits. Same rule as the server's.
  bool get looksLikeOemNumber {
    final words = text.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || words.any((w) => !RegExp(r'\d').hasMatch(w))) {
      return false;
    }
    final key = text.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    final digits = key.replaceAll(RegExp(r'\D'), '').length;
    return key.length >= 6 && key.length <= 20 && digits >= 3;
  }

  Map<String, Object?> toJson() => {'text': text};

  /// Also reads searches saved with the old search modes.
  static PartSearchQuery? fromJson(Object? json) {
    if (json is! Map) return null;
    final text = json['text'];
    if (text is! String || text.trim().isEmpty) return null;
    return PartSearchQuery(text);
  }

  @override
  bool operator ==(Object other) =>
      other is PartSearchQuery && other.text == text;

  @override
  int get hashCode => text.hashCode;
}

/// A part family recognised in a recent search, for its picture and the
/// "Parts • Alternator" line. Only a display hint, worked out on the phone.
enum RecentSearchKind {
  alternator('assets/images/onboarding/alternator.png', [
    'alternator',
    'alternateur',
  ]),
  oilFilter('assets/images/search_parts/oil_filter.png', [
    'oil filter',
    'filtre à huile',
    'filtre a huile',
  ]),
  lighting('assets/images/search_parts/headlight.png', [
    'headlight',
    'headlamp',
    'phare',
    'optique',
  ]),
  ignition('assets/images/search_parts/spark_plug.png', [
    'spark plug',
    'bougie',
  ]);

  const RecentSearchKind(this.image, this.words);

  final String image;
  final List<String> words;

  static RecentSearchKind? of(String text) {
    final lower = text.toLowerCase();
    for (final kind in values) {
      if (kind.words.any(lower.contains)) return kind;
    }
    return null;
  }

  String label(AppLocalizations l10n) => switch (this) {
    alternator => l10n.searchKindAlternator,
    oilFilter => l10n.searchKindOilFilter,
    lighting => l10n.searchKindLighting,
    ignition => l10n.searchKindIgnition,
  };
}
