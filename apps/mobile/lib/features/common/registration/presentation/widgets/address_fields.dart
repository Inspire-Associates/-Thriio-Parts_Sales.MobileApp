import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/utils/form_validators.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/forms/field_pair.dart';
import '../../../auth/domain/entities/workshop_registration.dart';
import '../../../auth/presentation/widgets/auth_ui.dart';
import '../../data/address_search_repository.dart';
import '../../data/postal_code_directory.dart';
import 'address_autocomplete.dart';

/// Holds the text controllers and selected country for one address.
class AddressFormControllers {
  AddressFormControllers({this.country = SupportedCountry.fr});

  final streetNumber = TextEditingController();
  final line1 = TextEditingController();
  final line2 = TextEditingController();
  final postalCode = TextEditingController();
  final city = TextEditingController();
  SupportedCountry country;

  PostalAddress toAddress() {
    final extra = line2.text.trim();

    return PostalAddress(
      streetNumber: streetNumber.text.trim(),
      line1: line1.text.trim(),
      line2: extra.isEmpty ? null : extra,
      postalCode: postalCode.text.trim(),
      city: city.text.trim(),
      country: country,
    );
  }

  /// Fills the fields from [address] (e.g. a saved one).
  void fill(PostalAddress address) {
    var number = address.streetNumber;
    var street = address.line1;
    // Saved before the separate field: "12 Rue de la Paix" -> 12 + street.
    if (number.isEmpty) {
      final match = _leadingNumber.firstMatch(street);
      if (match != null) {
        number = match.group(1)!;
        street = match.group(2)!;
      }
    }
    streetNumber.text = number;
    line1.text = street;
    line2.text = address.line2 ?? '';
    postalCode.text = address.postalCode;
    city.text = address.city;
    country = address.country;
  }

  static final RegExp _leadingNumber = RegExp(
    r'^(\d{1,5}(?:\s?(?:bis|ter|quater|[A-Za-z]))?)[,\s]+(.+)$',
    caseSensitive: false,
  );

  /// A picked suggestion: the number only when it has one.
  void applySuggestion(AddressSuggestion suggestion) {
    if (suggestion.streetNumber.isNotEmpty) {
      streetNumber.text = suggestion.streetNumber;
    }
    line1.text = suggestion.street;
    postalCode.text = suggestion.postalCode;
    city.text = suggestion.city;
  }

  void dispose() {
    streetNumber.dispose();
    line1.dispose();
    line2.dispose();
    postalCode.dispose();
    city.dispose();
  }
}

String countryName(AppLocalizations l10n, SupportedCountry country) {
  return switch (country) {
    SupportedCountry.fr => l10n.countryFrance,
    SupportedCountry.be => l10n.countryBelgium,
    SupportedCountry.lu => l10n.countryLuxembourg,
    SupportedCountry.ch => l10n.countrySwitzerland,
    SupportedCountry.mc => l10n.countryMonaco,
  };
}

/// Country, street number, street (with suggestions while typing), extra
/// line, postal code and city.
///
/// The postal code is checked for format, then against [postalCodes] (the
/// CSV files) when that country has a file: it must exist, and belong to
/// the city typed.
class AddressFields extends StatelessWidget {
  const AddressFields({
    super.key,
    required this.controllers,
    required this.onCountryChanged,
    this.postalCodes,
    this.enabled = true,
    this.onSuggestionPicked,
  });

  /// Called after a suggestion filled the fields (e.g. to rebuild).
  final VoidCallback? onSuggestionPicked;
  final AddressFormControllers controllers;
  final ValueChanged<SupportedCountry> onCountryChanged;
  final PostalCodeDirectory? postalCodes;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    String? required(String? value) =>
        (value == null || value.trim().isEmpty) ? l10n.fieldRequired : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CountryField(
          value: controllers.country,
          enabled: enabled,
          onChanged: onCountryChanged,
        ),

        const SizedBox(height: AppSpacing.md),

        // Street number first, then the street
        Builder(
          builder: (context) {
            final number = AuthTextField(
              icon: Icons.tag_rounded,
              label: l10n.streetNumberLabel,
              hint: l10n.streetNumberHint,
              controller: controllers.streetNumber,
              enabled: enabled,
              keyboardType: TextInputType.streetAddress,
              textCapitalization: TextCapitalization.characters,
              validator: (value) => FormRules.validateStreetNumber(l10n, value),
            );

            final street = AddressAutocomplete(
              controller: controllers.line1,
              streetNumber: controllers.streetNumber,
              country: controllers.country,
              enabled: enabled,
              onSelected: (suggestion) {
                controllers.applySuggestion(suggestion);
                onSuggestionPicked?.call();
              },
              fieldBuilder: (context, focusNode) => AuthTextField(
                icon: Icons.home_outlined,
                label: l10n.addressLine1Label,
                hint: l10n.addressLine1Hint,
                controller: controllers.line1,
                focusNode: focusNode,
                enabled: enabled,
                keyboardType: TextInputType.streetAddress,
                autofillHints: const [AutofillHints.streetAddressLine1],
                textCapitalization: TextCapitalization.words,
                validator: required,
              ),
            );

            return _pair(
              left: number,
              right: street,
              leftFlex: 2,
              rightFlex: 5,
              // The street field is built by the autocomplete.
              rightLabel: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AuthFieldLabel(
                  icon: Icons.home_outlined,
                  text: l10n.addressLine1Label,
                ),
              ),
            );
          },
        ),

        const SizedBox(height: AppSpacing.md),

        AuthTextField(
          icon: Icons.apartment_rounded,
          label: l10n.addressLine2Label,
          hint: l10n.addressLine2Hint,
          controller: controllers.line2,
          enabled: enabled,
          autofillHints: const [AutofillHints.streetAddressLine2],
          textCapitalization: TextCapitalization.words,
        ),

        const SizedBox(height: AppSpacing.md),

        // Postal code + city side by side, stacked on narrow screens
        Builder(
          builder: (context) {
            final postal = AuthTextField(
              icon: Icons.markunread_mailbox_outlined,
              label: l10n.postalCodeLabel,
              hint: l10n.postalCodeHint,
              controller: controllers.postalCode,
              enabled: enabled,
              keyboardType: TextInputType.text,
              autofillHints: const [AutofillHints.postalCode],
              textCapitalization: TextCapitalization.characters,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return l10n.fieldRequired;
                final country = controllers.country;
                if (!country.isValidPostalCode(text)) {
                  return l10n.postalCodeInvalid;
                }
                final directory = postalCodes;
                if (directory != null && directory.covers(country)) {
                  if (!directory.contains(country, text)) {
                    return l10n.postalCodeNotFound;
                  }
                  if (!directory.matchesCity(
                    country,
                    text,
                    controllers.city.text,
                  )) {
                    return l10n.postalCodeCityMismatch;
                  }
                }
                return null;
              },
            );

            final city = AuthTextField(
              icon: Icons.location_city_rounded,
              label: l10n.cityLabel,
              hint: l10n.cityHint,
              controller: controllers.city,
              enabled: enabled,
              autofillHints: const [AutofillHints.addressCity],
              textCapitalization: TextCapitalization.words,
              validator: required,
            );

            return _pair(left: postal, right: city, leftFlex: 2, rightFlex: 3);
          },
        ),
      ],
    );
  }

  /// Side by side with the input boxes on one line; stacked on narrow
  /// screens or with large text.
  static Widget _pair({
    required Widget left,
    required Widget right,
    required int leftFlex,
    required int rightFlex,
    Widget? rightLabel,
  }) {
    return FieldPair(
      left: left,
      right: right,
      rightLabel: rightLabel,
      leftFlex: leftFlex,
      rightFlex: rightFlex,
      spacing: AppSpacing.sm + 4,
      stackedSpacing: AppSpacing.md,
      minRowWidth: 340,
      maxTextScale: 1.3,
    );
  }
}

/// "Country / Region" label + dropdown.
class CountryField extends StatelessWidget {
  const CountryField({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final SupportedCountry value;
  final ValueChanged<SupportedCountry> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthFieldLabel(icon: Icons.public_rounded, text: l10n.countryLabel),
        const SizedBox(height: AppSpacing.sm),
        // alignedDropdown drops Flutter's extra 16/24px menu margin, so the
        // open menu lines up exactly with the input field.
        ButtonTheme.fromButtonThemeData(
          data: ButtonTheme.of(context).copyWith(alignedDropdown: true),
          child: DropdownButtonFormField<SupportedCountry>(
            // Key on the value so an outside change re-seeds the field.
            key: ValueKey(value),
            initialValue: value,
            isExpanded: true,
            // The menu takes the button's width. Moving the side padding from
            // the decoration onto the button makes the button (and so the
            // menu) as wide as the input field.
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: authInputDecoration('').copyWith(
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
            borderRadius: BorderRadius.circular(14),
            dropdownColor: AppColors.surface,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primary,
            ),
            items: [
              for (final country in SupportedCountry.values)
                DropdownMenuItem(
                  value: country,
                  child: Text(
                    countryName(l10n, country),
                    style: const TextStyle(color: AppColors.textBody),
                  ),
                ),
            ],
            onChanged: enabled
                ? (selected) {
                    if (selected != null) onChanged(selected);
                  }
                : null,
          ),
        ),
      ],
    );
  }
}
