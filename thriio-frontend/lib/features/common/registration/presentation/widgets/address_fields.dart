import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/workshop_registration.dart';
import '../../../auth/presentation/widgets/auth_ui.dart';
import '../../data/postal_code_directory.dart';

/// Holds the text controllers and selected country for one address.
class AddressFormControllers {
  AddressFormControllers({this.country = SupportedCountry.fr});

  final line1 = TextEditingController();
  final line2 = TextEditingController();
  final postalCode = TextEditingController();
  final city = TextEditingController();
  SupportedCountry country;

  PostalAddress toAddress() {
    final extra = line2.text.trim();

    return PostalAddress(
      line1: line1.text.trim(),
      line2: extra.isEmpty ? null : extra,
      postalCode: postalCode.text.trim(),
      city: city.text.trim(),
      country: country,
    );
  }

  void dispose() {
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

/// Country, street, extra line, postal code and city.
///
/// The postal code is checked for format, then against [postalCodes] (the
/// CSV files) when that country has a file.
class AddressFields extends StatelessWidget {
  const AddressFields({
    super.key,
    required this.controllers,
    required this.onCountryChanged,
    this.postalCodes,
    this.enabled = true,
  });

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

        AuthTextField(
          icon: Icons.home_outlined,
          label: l10n.addressLine1Label,
          hint: l10n.addressLine1Hint,
          controller: controllers.line1,
          enabled: enabled,
          keyboardType: TextInputType.streetAddress,
          autofillHints: const [AutofillHints.streetAddressLine1],
          textCapitalization: TextCapitalization.words,
          validator: required,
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
        LayoutBuilder(
          builder: (context, constraints) {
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
                if (directory != null &&
                    directory.covers(country) &&
                    !directory.contains(country, text)) {
                  return l10n.postalCodeNotFound;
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

            final textScale = MediaQuery.textScalerOf(context).scale(1);

            if (constraints.maxWidth < 340 || textScale > 1.3) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  postal,
                  const SizedBox(height: AppSpacing.md),
                  city,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: postal),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(flex: 3, child: city),
              ],
            );
          },
        ),
      ],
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
