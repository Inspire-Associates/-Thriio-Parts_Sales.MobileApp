import 'package:intl/intl.dart';

/// Formats prices for the selected language.
///
/// English: €12.90   French: 12,90 €
class PriceFormatter {
  PriceFormatter._();

  static String format({
    required int priceInCents,
    required String languageCode,
    String currencySymbol = '€',
  }) {
    final formatter = NumberFormat.currency(
      locale: languageCode == 'fr' ? 'fr_FR' : 'en_IE',
      symbol: currencySymbol,
      decimalDigits: 2,
    );

    return formatter.format(priceInCents / 100);
  }
}
