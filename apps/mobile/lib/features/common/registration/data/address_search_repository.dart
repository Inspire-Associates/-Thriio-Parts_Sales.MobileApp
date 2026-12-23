import 'package:dio/dio.dart';

import '../../auth/domain/entities/workshop_registration.dart';

/// One suggestion while typing an address.
class AddressSuggestion {
  const AddressSuggestion({
    required this.label,
    required this.streetNumber,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.country,
  });

  factory AddressSuggestion.fromJson(Map<String, dynamic> json) {
    final iso = json['country'] as String? ?? 'FR';
    return AddressSuggestion(
      label: json['label'] as String,
      streetNumber: (json['streetNumber'] as String?) ?? '',
      street: json['street'] as String,
      postalCode: json['postalCode'] as String,
      city: json['city'] as String,
      country: SupportedCountry.values.firstWhere(
        (country) => country.isoCode == iso,
        orElse: () => SupportedCountry.fr,
      ),
    );
  }

  /// "12 Rue de la Paix, 75002 Paris"
  final String label;

  /// Empty when the suggestion is a whole street.
  final String streetNumber;
  final String street;
  final String postalCode;
  final String city;
  final SupportedCountry country;
}

/// Address search-as-you-type, like a map app.
abstract interface class AddressSearchRepository {
  /// Up to 5 addresses in [country] matching [query], once it has 3
  /// characters. Shorter input gives none.
  Future<List<AddressSuggestion>> search(
    String query,
    SupportedCountry country,
  );
}

/// `GET /geo/addresses` on the Thriio API, which asks the national address
/// base (France) or OpenStreetMap (other countries).
class HttpAddressSearchRepository implements AddressSearchRepository {
  HttpAddressSearchRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<AddressSuggestion>> search(
    String query,
    SupportedCountry country,
  ) async {
    if (query.trim().isEmpty) return const [];

    final response = await _dio.get<List<dynamic>>(
      '/geo/addresses',
      queryParameters: {'q': query.trim(), 'country': country.isoCode},
    );
    return [
      for (final item in response.data ?? const [])
        AddressSuggestion.fromJson(item as Map<String, dynamic>),
    ];
  }
}

/// Offline stand-in and for tests: a few known addresses.
class FakeAddressSearchRepository implements AddressSearchRepository {
  FakeAddressSearchRepository({this.delay = Duration.zero});

  final Duration delay;

  static const List<AddressSuggestion> samples = [
    AddressSuggestion(
      label: '12 Rue de la Paix, 75002 Paris',
      streetNumber: '12',
      street: 'Rue de la Paix',
      postalCode: '75002',
      city: 'Paris',
      country: SupportedCountry.fr,
    ),
    AddressSuggestion(
      label: '5 Avenue Foch, 69006 Lyon',
      streetNumber: '5',
      street: 'Avenue Foch',
      postalCode: '69006',
      city: 'Lyon',
      country: SupportedCountry.fr,
    ),
    AddressSuggestion(
      label: '12 Rue de la République, 69002 Lyon',
      streetNumber: '12',
      street: 'Rue de la République',
      postalCode: '69002',
      city: 'Lyon',
      country: SupportedCountry.fr,
    ),
    AddressSuggestion(
      label: 'Rue Neuve, 1000 Bruxelles',
      streetNumber: '',
      street: 'Rue Neuve',
      postalCode: '1000',
      city: 'Bruxelles',
      country: SupportedCountry.be,
    ),
  ];

  @override
  Future<List<AddressSuggestion>> search(
    String query,
    SupportedCountry country,
  ) async {
    await Future<void>.delayed(delay);
    final words = query.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((word) => word.isEmpty);
    if (words.isEmpty) return const [];

    return [
      for (final sample in samples)
        if (sample.country == country &&
            words.every((word) => sample.label.toLowerCase().contains(word)))
          sample,
    ];
  }
}
