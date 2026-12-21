import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/workshop_registration.dart';
import '../../domain/phone_number.dart';
import 'address_fields.dart' show countryName;

/// The flag and calling code at the start of a phone field ("🇫🇷 +33 ▾").
/// Tapping it lists the supported countries; the current one is
/// highlighted.
///
/// Use it as the field's `prefixIcon`.
class PhoneCountryPrefix extends StatelessWidget {
  const PhoneCountryPrefix({
    super.key,
    required this.controller,
    this.enabled = true,
    this.highlight = AppColors.accent,
  });

  final PhoneNumberController controller;
  final bool enabled;

  /// Background of the selected country in the list.
  final Color highlight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ValueListenableBuilder<SupportedCountry>(
      valueListenable: controller.country,
      builder: (context, current, _) {
        return PopupMenuButton<SupportedCountry>(
          enabled: enabled,
          tooltip: l10n.phoneCountryCode,
          initialValue: current,
          position: PopupMenuPosition.under,
          color: AppColors.surface,
          menuPadding: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: controller.pick,
          itemBuilder: (context) => [
            for (final country in SupportedCountry.values)
              PopupMenuItem<SupportedCountry>(
                value: country,
                padding: EdgeInsets.zero,
                child: _CountryRow(
                  country: country,
                  name: countryName(l10n, country),
                  selected: country == current,
                  highlight: highlight,
                ),
              ),
          ],
          child: Semantics(
            button: true,
            label:
                '${l10n.phoneCountryCode}: '
                '${countryName(l10n, current)} ${current.dialCode}',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 12, end: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(current.flag, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 6),
                  Text(
                    current.dialCode,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textBody,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_drop_down_rounded,
                    color: AppColors.textSecondary,
                  ),
                  Container(width: 1, height: 24, color: AppColors.border),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({
    required this.country,
    required this.name,
    required this.selected,
    required this.highlight,
  });

  final SupportedCountry country;
  final String name;
  final bool selected;
  final Color highlight;

  @override
  Widget build(BuildContext context) {
    final textColor = selected ? AppColors.white : AppColors.textBody;
    return Container(
      constraints: const BoxConstraints(minWidth: 220, minHeight: 46),
      color: selected ? highlight : null,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        children: [
          Text(country.flag, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                color: textColor,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            country.dialCode,
            style: TextStyle(
              fontSize: 15,
              color: selected ? AppColors.white : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
