/// Everything the Account screens show about the signed-in user.
class AccountDetails {
  const AccountDetails({
    required this.email,
    required this.fullName,
    this.phone,
    this.workshop,
  });

  factory AccountDetails.fromJson(Map<String, dynamic> json) {
    final workshop = json['workshop'];

    return AccountDetails(
      email: json['email'] as String,
      fullName: (json['fullName'] as String?) ?? '',
      phone: json['phone'] as String?,
      workshop: workshop is Map<String, dynamic>
          ? WorkshopDetails.fromJson(workshop)
          : null,
    );
  }

  final String email;
  final String fullName;
  final String? phone;

  /// Null for accounts that aren't workshops.
  final WorkshopDetails? workshop;
}

class WorkshopDetails {
  const WorkshopDetails({
    required this.name,
    required this.companyNumber,
    required this.country,
    required this.billingAddress,
    required this.deliveryAddress,
    this.vatNumber,
  });

  factory WorkshopDetails.fromJson(Map<String, dynamic> json) =>
      WorkshopDetails(
        name: json['workshopName'] as String,
        companyNumber: json['companyNumber'] as String,
        vatNumber: json['vatNumber'] as String?,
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

  /// ISO code, e.g. `FR`.
  final String country;
  final AddressDetails billingAddress;
  final AddressDetails deliveryAddress;
}

class AddressDetails {
  const AddressDetails({
    required this.line1,
    required this.postalCode,
    required this.city,
    required this.country,
    this.line2,
  });

  factory AddressDetails.fromJson(Map<String, dynamic> json) => AddressDetails(
    line1: json['line1'] as String,
    line2: json['line2'] as String?,
    postalCode: json['postalCode'] as String,
    city: json['city'] as String,
    country: json['country'] as String,
  );

  Map<String, Object?> toJson() => {
    'line1': line1,
    'line2': line2,
    'postalCode': postalCode,
    'city': city,
    'country': country,
  };

  final String line1;
  final String? line2;
  final String postalCode;
  final String city;

  /// ISO code, e.g. `FR`.
  final String country;
}

/// Changes to a workshop. Only the fields that are set are sent.
class WorkshopUpdate {
  const WorkshopUpdate({
    this.name,
    this.companyNumber,
    this.vatNumber,
    this.billingAddress,
    this.deliveryAddress,
  });

  final String? name;
  final String? companyNumber;

  /// An empty string removes the VAT number.
  final String? vatNumber;
  final AddressDetails? billingAddress;
  final AddressDetails? deliveryAddress;

  Map<String, Object?> toJson() => {
    'workshopName': ?name,
    'companyNumber': ?companyNumber,
    'vatNumber': ?vatNumber,
    'billingAddress': ?billingAddress?.toJson(),
    'deliveryAddress': ?deliveryAddress?.toJson(),
  };
}
