import 'workshop_registration.dart';

/// Everything the Account screens show about the signed-in user.
class AccountDetails {
  const AccountDetails({
    required this.email,
    required this.fullName,
    this.phone,
    this.workshop,
    this.savedDeliveryAddress,
    this.savedBillingAddress,
    this.hasPassword = false,
    this.pendingChange,
    this.changeDecision,
  });

  factory AccountDetails.fromJson(Map<String, dynamic> json) {
    final workshop = json['workshop'];
    final pending = json['pendingProfileChange'];
    final decision = json['profileChangeDecision'];
    AddressDetails? address(String key) {
      final value = json[key];
      return value is Map<String, dynamic>
          ? AddressDetails.fromJson(value)
          : null;
    }

    return AccountDetails(
      email: json['email'] as String,
      fullName: (json['fullName'] as String?) ?? '',
      phone: json['phone'] as String?,
      workshop: workshop is Map<String, dynamic>
          ? WorkshopDetails.fromJson(workshop)
          : null,
      savedDeliveryAddress: address('deliveryAddress'),
      savedBillingAddress: address('billingAddress'),
      hasPassword: json['hasPassword'] == true,
      pendingChange: pending is Map<String, dynamic>
          ? (
              fullName: (pending['fullName'] as String?) ?? '',
              phone: pending['phone'] as String?,
            )
          : null,
      changeDecision: decision is Map<String, dynamic>
          ? ProfileChangeDecision.fromJson(decision)
          : null,
    );
  }

  final String email;
  final String fullName;
  final String? phone;

  /// A seller's name / phone change waiting for an admin. Null when none.
  final ({String fullName, String? phone})? pendingChange;

  /// The admin's answer to such a change, until the seller has read it.
  final ProfileChangeDecision? changeDecision;

  /// False until the user creates a password in Manage profile.
  final bool hasPassword;

  /// What the server sent; for workshops, the workshop's addresses.
  final AddressDetails? savedDeliveryAddress;
  final AddressDetails? savedBillingAddress;

  /// Where orders go: the workshop's, or the one saved at checkout. Null
  /// until a personal account has one.
  AddressDetails? get deliveryAddress =>
      workshop?.deliveryAddress ?? savedDeliveryAddress;

  AddressDetails? get billingAddress =>
      workshop?.billingAddress ?? savedBillingAddress ?? savedDeliveryAddress;

  /// Null for accounts that aren't workshops.
  final WorkshopDetails? workshop;
}

/// An admin approved or refused a seller's name / phone change.
class ProfileChangeDecision {
  const ProfileChangeDecision({
    required this.id,
    required this.approved,
    required this.nameChanged,
    required this.phoneChanged,
    required this.fullName,
    required this.phone,
    this.reason,
  });

  factory ProfileChangeDecision.fromJson(Map<String, dynamic> json) {
    final fields = (json['fields'] as List<dynamic>?) ?? const [];
    return ProfileChangeDecision(
      id: json['id'] as String,
      approved: json['status'] == 'APPROVED',
      nameChanged: fields.contains('name'),
      phoneChanged: fields.contains('phone'),
      fullName: (json['fullName'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      reason: json['reason'] as String?,
    );
  }

  final String id;
  final bool approved;
  final bool nameChanged;
  final bool phoneChanged;

  /// What the seller asked for; on the account once [approved].
  final String fullName;
  final String phone;

  /// Why it was refused.
  final String? reason;
}

class WorkshopDetails {
  const WorkshopDetails({
    required this.name,
    required this.companyNumber,
    required this.country,
    required this.billingAddress,
    required this.deliveryAddress,
    this.vatNumber,
    this.logoUrl,
    this.authorizedId,
  });

  factory WorkshopDetails.fromJson(Map<String, dynamic> json) =>
      WorkshopDetails(
        name: json['workshopName'] as String,
        companyNumber: json['companyNumber'] as String,
        vatNumber: json['vatNumber'] as String?,
        logoUrl: json['logoUrl'] as String?,
        authorizedId: json['authorizedId'] is Map<String, dynamic>
            ? AuthorizedIdDocument.fromJson(
                json['authorizedId'] as Map<String, dynamic>,
              )
            : null,
        country: json['country'] as String,
        billingAddress: AddressDetails.fromJson(
          json['billingAddress'] as Map<String, dynamic>,
        ),
        deliveryAddress: AddressDetails.fromJson(
          json['deliveryAddress'] as Map<String, dynamic>,
        ),
      );

  final String name;
  final String companyNumber;
  final String? vatNumber;
  final String? logoUrl;

  /// The authorized person's ID. Null only for workshops registered before
  /// it was required: they are asked to upload it.
  final AuthorizedIdDocument? authorizedId;

  /// ISO code, e.g. `FR`.
  final String country;
  final AddressDetails billingAddress;
  final AddressDetails deliveryAddress;
}

class AddressDetails {
  const AddressDetails({
    this.streetNumber = '',
    required this.line1,
    required this.postalCode,
    required this.city,
    required this.country,
    this.line2,
  });

  factory AddressDetails.fromPostal(PostalAddress address) => AddressDetails(
    streetNumber: address.streetNumber,
    line1: address.line1,
    line2: address.line2,
    postalCode: address.postalCode,
    city: address.city,
    country: address.country.isoCode,
  );

  factory AddressDetails.fromJson(Map<String, dynamic> json) => AddressDetails(
    // Addresses saved before the separate field have none.
    streetNumber: (json['streetNumber'] as String?) ?? '',
    line1: json['line1'] as String,
    line2: json['line2'] as String?,
    postalCode: json['postalCode'] as String,
    city: json['city'] as String,
    country: json['country'] as String,
  );

  Map<String, Object?> toJson() => {
    'streetNumber': streetNumber,
    'line1': line1,
    'line2': line2,
    'postalCode': postalCode,
    'city': city,
    'country': country,
  };

  /// House number; empty on addresses saved before it was asked.
  final String streetNumber;

  /// The street, without the house number.
  final String line1;
  final String? line2;
  final String postalCode;
  final String city;

  /// ISO code, e.g. `FR`.
  final String country;

  /// "12 Rue de la République"
  String get street => streetNumber.isEmpty ? line1 : '$streetNumber $line1';

  /// "12 Rue de la République, 69002 Lyon"
  String get singleLine => [
    street,
    if (line2 != null && line2!.isNotEmpty) line2!,
    '$postalCode $city',
  ].join(', ');

  /// For the address form; unknown countries fall back to France.
  PostalAddress toPostal() => PostalAddress(
    streetNumber: streetNumber,
    line1: line1,
    line2: line2,
    postalCode: postalCode,
    city: city,
    country: SupportedCountry.values.firstWhere(
      (c) => c.isoCode == country,
      orElse: () => SupportedCountry.fr,
    ),
  );
}

/// Changes to a workshop. Only the fields that are set are sent. The SIRET
/// / company number and VAT number are fixed at registration.
class WorkshopUpdate {
  const WorkshopUpdate({this.name, this.billingAddress, this.deliveryAddress});

  final String? name;
  final AddressDetails? billingAddress;
  final AddressDetails? deliveryAddress;

  Map<String, Object?> toJson() => {
    'workshopName': ?name,
    'billingAddress': ?billingAddress?.toJson(),
    'deliveryAddress': ?deliveryAddress?.toJson(),
  };
}
