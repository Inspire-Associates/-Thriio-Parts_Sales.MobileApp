import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/workshop_registration.dart';
import '../../data/address_search_repository.dart';
import '../providers/postal_code_provider.dart';

/// Wraps a street field with search-as-you-type suggestions, like a map
/// app. Picking one fills the street with [onSelected] filling the rest
/// (number, postal code, city).
///
/// The house number typed in [streetNumber] is part of the search.
class AddressAutocomplete extends ConsumerStatefulWidget {
  const AddressAutocomplete({
    super.key,
    required this.controller,
    required this.country,
    required this.onSelected,
    required this.fieldBuilder,
    this.streetNumber,
    this.enabled = true,
  });

  /// The street field's text.
  final TextEditingController controller;
  final TextEditingController? streetNumber;
  final SupportedCountry country;
  final ValueChanged<AddressSuggestion> onSelected;
  final bool enabled;

  /// Builds the text field; it must use [focusNode].
  final Widget Function(BuildContext context, FocusNode focusNode) fieldBuilder;

  /// Wait after the last key before searching.
  static const Duration debounce = Duration(milliseconds: 300);

  /// The street must have this many characters before any search.
  static const int minLength = 3;

  @override
  ConsumerState<AddressAutocomplete> createState() =>
      _AddressAutocompleteState();
}

class _AddressAutocompleteState extends ConsumerState<AddressAutocomplete> {
  final FocusNode _focusNode = FocusNode();
  int _search = 0;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<Iterable<AddressSuggestion>> _options(TextEditingValue value) async {
    final street = value.text.trim();
    // Only the last search counts, so a shorter street drops older answers.
    final search = ++_search;
    // Suggestions start at 3 characters: fewer means no call at all.
    if (!widget.enabled || street.length < AddressAutocomplete.minLength) {
      return const [];
    }

    final number = widget.streetNumber?.text.trim() ?? '';
    final query = number.isEmpty ? street : '$number $street';

    await Future<void>.delayed(AddressAutocomplete.debounce);
    if (!mounted || search != _search) return const [];

    try {
      final results = await ref
          .read(addressSearchRepositoryProvider)
          .search(query, widget.country);
      if (!mounted || search != _search) return const [];
      return results;
    } catch (_) {
      // No suggestions offline: the fields can still be filled by hand.
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RawAutocomplete<AddressSuggestion>(
          textEditingController: widget.controller,
          focusNode: _focusNode,
          optionsBuilder: _options,
          displayStringForOption: (option) => option.street,
          onSelected: widget.onSelected,
          fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
              widget.fieldBuilder(context, focusNode),
          optionsViewBuilder: (context, onSelected, options) => _SuggestionList(
            width: constraints.maxWidth,
            options: options.toList(),
            onSelected: onSelected,
          ),
        );
      },
    );
  }
}

class _SuggestionList extends StatelessWidget {
  const _SuggestionList({
    required this.width,
    required this.options,
    required this.onSelected,
  });

  final double width;
  final List<AddressSuggestion> options;
  final ValueChanged<AddressSuggestion> onSelected;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Material(
        color: AppColors.surface,
        elevation: 6,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width, maxHeight: 280),
          child: ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: options.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final option = options[index];
              final highlighted =
                  AutocompleteHighlightedOption.of(context) == index;
              return ListTile(
                dense: true,
                selected: highlighted,
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  [
                    option.streetNumber,
                    option.street,
                  ].where((part) => part.isNotEmpty).join(' '),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textBody,
                  ),
                ),
                subtitle: Text('${option.postalCode} ${option.city}'),
                onTap: () => onSelected(option),
              );
            },
          ),
        ),
      ),
    );
  }
}
