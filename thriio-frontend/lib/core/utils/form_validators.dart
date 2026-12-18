import '../../l10n/app_localizations.dart';

/// Field rules shared by the forms. They match the API's checks, so a form
/// that passes here is accepted by the server.
abstract final class FormRules {
  /// FR (and Monaco), BE, LU and CH VAT numbers, once [normalizeVat]d.
  static final RegExp vat = RegExp(
    r'^(FR[0-9A-Z]{2}\d{9}|BE[01]\d{9}|LU\d{8}|CHE\d{9}(MWST|TVA|IVA)?)$',
  );

  /// A house number: "12", "12B", "12 bis", "4-6", "117/3".
  static final RegExp streetNumber = RegExp(r'^\d{1,5}[A-Za-z0-9 /-]{0,12}$');

  /// "fr 44 732.829.320" -> "FR44732829320".
  static String normalizeVat(String value) =>
      value.replaceAll(RegExp(r'[\s.-]'), '').toUpperCase();

  /// Required VAT number of a supported country.
  static String? validateVat(AppLocalizations l10n, String? value) {
    final text = normalizeVat(value ?? '');
    if (text.isEmpty) return l10n.vatRequired;
    if (!vat.hasMatch(text)) return l10n.vatInvalid;
    return null;
  }

  static String? validateStreetNumber(AppLocalizations l10n, String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.fieldRequired;
    if (!streetNumber.hasMatch(text)) return l10n.streetNumberInvalid;
    return null;
  }
}

/// The password rules of the Create New Password screen.
class PasswordRules {
  const PasswordRules(this.password);

  final String password;

  bool get hasLength => password.length >= 8;
  bool get hasUpper => RegExp('[A-Z]').hasMatch(password);
  bool get hasLower => RegExp('[a-z]').hasMatch(password);
  bool get hasNumber => RegExp(r'\d').hasMatch(password);
  bool get hasSpecial => RegExp(r'[^A-Za-z\d\s]').hasMatch(password);

  /// How many of the 5 rules are met.
  int get score => [
    hasLength,
    hasUpper,
    hasLower,
    hasNumber,
    hasSpecial,
  ].where((met) => met).length;

  /// Every rule met (the server checks the same, max 128 characters).
  bool get isValid => score == 5 && password.length <= 128;
}
